import http from 'node:http';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');

// Load .env without external dependencies
function loadEnv() {
  const envPath = path.join(rootDir, '.env');
  if (!fs.existsSync(envPath)) return;
  const content = fs.readFileSync(envPath, 'utf8');
  for (const rawLine of content.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;
    const eqIdx = line.indexOf('=');
    if (eqIdx === -1) continue;
    const key = line.slice(0, eqIdx).trim();
    let value = line.slice(eqIdx + 1).trim();
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }
    if (!(key in process.env)) {
      process.env[key] = value;
    }
  }
}

loadEnv();

// Keep PostgreSQL DATE columns (OID 1082) as raw 'YYYY-MM-DD' strings to prevent UTC timezone shifts
pg.types.setTypeParser(1082, (val) => val);

function normalizeDateInput(value) {
  if (!value) return null;
  const str = String(value).trim();
  if (!str) return null;
  // Already YYYY-MM-DD (also handles ISO timestamps cleanly)
  const isoMatch = str.match(/^(\d{4}-\d{2}-\d{2})/);
  if (isoMatch) return isoMatch[1];
  // Handle DD-MM-YYYY
  const dmyMatch = str.match(/^(\d{2})-(\d{2})-(\d{4})$/);
  if (dmyMatch) return `${dmyMatch[3]}-${dmyMatch[2]}-${dmyMatch[1]}`;
  return null;
}

const PORT = Number(process.env.API_PORT || 4000);
const GOOGLE_CLIENT_ID = process.env.VITE_GOOGLE_CLIENT_ID || '';
const ADMIN_EMAIL = (process.env.ADMIN_EMAIL || 'admin@example.com').trim().toLowerCase();
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || 'AdminPassword123!';
const SESSION_DAYS = 7;

const connectionString = process.env.DATABASE_URL || '';
const useSsl =
  Boolean(connectionString) &&
  !/localhost|127\.0\.0\.1/i.test(connectionString);

const pool = connectionString
  ? new pg.Pool({
      connectionString,
      ssl: useSsl ? { rejectUnauthorized: false } : false,
    })
  : new pg.Pool({
      host: process.env.PGHOST || 'localhost',
      port: Number(process.env.PGPORT || 5432),
      database: process.env.PGDATABASE || 'ai_college_finder',
      user: process.env.PGUSER || 'postgres',
      password: process.env.PGPASSWORD || '',
    });

// Password hashing helpers (salted scrypt)
function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

function verifyPassword(password, stored) {
  if (!stored || !stored.includes(':')) return false;
  const [salt, keyHex] = stored.split(':');
  const derived = crypto.scryptSync(password, salt, 64);
  const storedBuf = Buffer.from(keyHex, 'hex');
  if (derived.length !== storedBuf.length) return false;
  return crypto.timingSafeEqual(derived, storedBuf);
}

function hashToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

async function createSession(userId) {
  const token = crypto.randomBytes(32).toString('hex');
  const tokenHash = hashToken(token);
  const expiresAt = new Date(Date.now() + SESSION_DAYS * 24 * 60 * 60 * 1000);
  await pool.query(
    `INSERT INTO sessions (user_id, token_hash, expires_at) VALUES ($1, $2, $3)`,
    [userId, tokenHash, expiresAt.toISOString()]
  );
  return { token, expires_at: expiresAt.toISOString() };
}

async function getAuthUser(req) {
  const authHeader = req.headers['authorization'] || '';
  if (!authHeader.startsWith('Bearer ')) return null;
  const token = authHeader.slice(7).trim();
  if (!token) return null;
  const tokenHash = hashToken(token);

  const { rows } = await pool.query(
    `SELECT u.id, u.email, u.role, u.provider, s.id AS session_id
     FROM sessions s
     JOIN users u ON u.id = s.user_id
     WHERE s.token_hash = $1 AND s.expires_at > NOW()`,
    [tokenHash]
  );
  if (rows.length === 0) return null;
  return { ...rows[0], tokenHash };
}

function sendJson(res, status, data) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  });
  res.end(JSON.stringify(data));
}

function readJsonBody(req, maxBytes = 5 * 1024 * 1024) {
  if (req.body && typeof req.body === 'object' && !Buffer.isBuffer(req.body)) {
    return Promise.resolve(req.body);
  }
  if (typeof req.body === 'string') {
    try {
      return Promise.resolve(req.body ? JSON.parse(req.body) : {});
    } catch {
      return Promise.reject(new Error('Invalid JSON body'));
    }
  }
  return new Promise((resolve, reject) => {
    let total = 0;
    const chunks = [];
    req.on('data', (chunk) => {
      total += chunk.length;
      if (total > maxBytes) {
        reject(new Error('Request body too large'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      if (chunks.length === 0) return resolve({});
      try {
        resolve(JSON.parse(Buffer.concat(chunks).toString('utf8')));
      } catch {
        reject(new Error('Invalid JSON body'));
      }
    });
    req.on('error', reject);
  });
}

function isValidUuid(str) {
  return typeof str === 'string' && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(str);
}

async function ensureStudentProfile(userId, email, displayName) {
  const firstName = (displayName || email.split('@')[0] || 'Student').trim().split(/\s+/)[0];
  const lastName =
    displayName && displayName.trim().includes(' ')
      ? displayName.trim().split(/\s+/).slice(1).join(' ')
      : 'Student';

  await pool.query(
    `INSERT INTO student_profiles (user_id, email, first_name, last_name, city, state, current_education, preferred_course)
     VALUES ($1, $2, $3, $4, 'Chennai', 'Tamil Nadu', '12th Standard', 'B.E. Computer Science')
     ON CONFLICT (user_id) DO NOTHING`,
    [userId, email, firstName, lastName]
  );

  const { rows } = await pool.query(`SELECT * FROM student_profiles WHERE user_id = $1`, [userId]);
  return rows[0] || null;
}

async function seedAdminUser() {
  const existing = await pool.query(`SELECT id, role FROM users WHERE email = $1`, [ADMIN_EMAIL]);
  let adminUserId;
  if (existing.rows.length === 0) {
    const hash = hashPassword(ADMIN_PASSWORD);
    const inserted = await pool.query(
      `INSERT INTO users (email, password_hash, provider, role)
       VALUES ($1, $2, 'email', 'admin')
       RETURNING id`,
      [ADMIN_EMAIL, hash]
    );
    adminUserId = inserted.rows[0].id;
  } else {
    adminUserId = existing.rows[0].id;
    if (existing.rows[0].role !== 'admin') {
      await pool.query(`UPDATE users SET role = 'admin', updated_at = NOW() WHERE id = $1`, [adminUserId]);
    }
  }

  await pool.query(
    `INSERT INTO admin_profiles (user_id, full_name, role, is_active)
     VALUES ($1, 'Administrator', 'admin', TRUE)
     ON CONFLICT (user_id) DO NOTHING`,
    [adminUserId]
  );
}

async function handleRequest(req, res) {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
    });
    res.end();
    return;
  }

  const parsedUrl = new URL(req.url || '/', `http://localhost:${PORT}`);
  const pathname = parsedUrl.pathname.replace(/\/+$/, '') || '/';
  const method = req.method || 'GET';

  try {
    // Health check
    if (method === 'GET' && pathname === '/api/health') {
      const dbRes = await pool.query(`SELECT current_database() AS db, (SELECT count(*)::int FROM colleges) AS colleges`);
      return sendJson(res, 200, { ok: true, database: dbRes.rows[0].db, colleges: dbRes.rows[0].colleges });
    }

    // ==================== AUTH ====================
    if (method === 'POST' && pathname === '/api/auth/signup') {
      const body = await readJsonBody(req);
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');

      if (!email || !email.includes('@')) {
        return sendJson(res, 400, { error: 'Please enter a valid email address.' });
      }
      if (password.length < 6) {
        return sendJson(res, 400, { error: 'Password must be at least 6 characters.' });
      }

      const existing = await pool.query(`SELECT id FROM users WHERE email = $1`, [email]);
      if (existing.rows.length > 0) {
        return sendJson(res, 409, { error: 'An account with this email already exists. Please sign in.' });
      }

      const passwordHash = hashPassword(password);
      const { rows } = await pool.query(
        `INSERT INTO users (email, password_hash, provider, role)
         VALUES ($1, $2, 'email', 'student')
         RETURNING id, email, role, provider`,
        [email, passwordHash]
      );
      const user = rows[0];
      const profile = await ensureStudentProfile(user.id, user.email, body.name);
      const session = await createSession(user.id);

      return sendJson(res, 201, { user, profile, session });
    }

    if (method === 'POST' && pathname === '/api/auth/login') {
      const body = await readJsonBody(req);
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');

      if (!email || !password) {
        return sendJson(res, 400, { error: 'Email and password are required.' });
      }

      const { rows } = await pool.query(
        `SELECT id, email, password_hash, role, provider FROM users WHERE email = $1`,
        [email]
      );
      if (rows.length === 0) {
        return sendJson(res, 401, { error: 'Invalid email or password.' });
      }

      const userRow = rows[0];
      if (!userRow.password_hash) {
        return sendJson(res, 401, { error: 'This account uses Google Sign-In. Please sign in with Google.' });
      }
      if (!verifyPassword(password, userRow.password_hash)) {
        return sendJson(res, 401, { error: 'Invalid email or password.' });
      }

      const user = { id: userRow.id, email: userRow.email, role: userRow.role, provider: userRow.provider };
      const profile = user.role === 'student' ? await ensureStudentProfile(user.id, user.email) : null;
      const session = await createSession(user.id);

      return sendJson(res, 200, { user, profile, session });
    }

    if (method === 'POST' && pathname === '/api/auth/google') {
      const body = await readJsonBody(req);
      const idToken = String(body.token || '');
      if (!idToken) {
        return sendJson(res, 400, { error: 'Missing Google ID token.' });
      }

      // Verify ID token with Google
      let tokenInfo;
      try {
        const gRes = await fetch(`https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`);
        if (!gRes.ok) {
          return sendJson(res, 401, { error: 'Invalid Google sign-in token. Please try again.' });
        }
        tokenInfo = await gRes.json();
      } catch (err) {
        console.error('Google token verification request failed:', err.message);
        return sendJson(res, 502, { error: 'Could not verify Google token right now.' });
      }

      if (GOOGLE_CLIENT_ID && tokenInfo.aud !== GOOGLE_CLIENT_ID) {
        return sendJson(res, 401, { error: 'Google token audience does not match this app.' });
      }
      if (!tokenInfo.email || tokenInfo.email_verified !== 'true') {
        return sendJson(res, 401, { error: 'Google account email is not verified.' });
      }

      const email = String(tokenInfo.email).trim().toLowerCase();
      const googleSub = String(tokenInfo.sub || '');
      const fullName = String(tokenInfo.name || '').trim();
      const picture = tokenInfo.picture ? String(tokenInfo.picture) : null;

      let user;
      const existing = await pool.query(
        `SELECT id, email, role, provider FROM users WHERE google_sub = $1 OR email = $2 LIMIT 1`,
        [googleSub, email]
      );

      if (existing.rows.length > 0) {
        user = existing.rows[0];
        if (googleSub) {
          await pool.query(
            `UPDATE users SET google_sub = COALESCE(google_sub, $1), updated_at = NOW() WHERE id = $2`,
            [googleSub, user.id]
          );
        }
      } else {
        const inserted = await pool.query(
          `INSERT INTO users (email, google_sub, provider, role)
           VALUES ($1, $2, 'google', 'student')
           RETURNING id, email, role, provider`,
          [email, googleSub || null]
        );
        user = inserted.rows[0];
      }

      const profile = await ensureStudentProfile(user.id, user.email, fullName);
      if (picture && profile && !profile.profile_image_url) {
        await pool.query(
          `UPDATE student_profiles SET profile_image_url = $1 WHERE id = $2`,
          [picture, profile.id]
        );
        profile.profile_image_url = picture;
      }

      const session = await createSession(user.id);
      return sendJson(res, 200, { user, profile, session });
    }

    if (method === 'POST' && pathname === '/api/auth/logout') {
      const auth = await getAuthUser(req);
      if (auth) {
        await pool.query(`DELETE FROM sessions WHERE token_hash = $1`, [auth.tokenHash]);
      }
      return sendJson(res, 200, { ok: true });
    }

    if (method === 'GET' && pathname === '/api/auth/me') {
      const auth = await getAuthUser(req);
      if (!auth) {
        return sendJson(res, 200, { user: null, profile: null });
      }
      const user = { id: auth.id, email: auth.email, role: auth.role, provider: auth.provider };
      let profile = null;
      if (auth.role === 'student') {
        const { rows } = await pool.query(`SELECT * FROM student_profiles WHERE user_id = $1`, [auth.id]);
        profile = rows[0] || null;
      } else if (auth.role === 'admin') {
        const { rows } = await pool.query(`SELECT * FROM admin_profiles WHERE user_id = $1`, [auth.id]);
        profile = rows[0] || null;
      }
      return sendJson(res, 200, { user, profile });
    }

    // ==================== COLLEGES ====================
    if (method === 'GET' && pathname === '/api/colleges') {
      const { rows } = await pool.query(`
        SELECT c.*,
               l.latitude,
               l.longitude,
               l.landmark,
               l.map_url
        FROM colleges c
        LEFT JOIN college_locations l ON l.college_id = c.id
        WHERE c.is_active = TRUE
        ORDER BY c.college_name ASC
      `);
      const data = rows.map((r) => ({
        id: r.id,
        college_code: r.college_code,
        college_name: r.college_name,
        college_type: r.college_type,
        established_year: r.established_year,
        accreditation: r.accreditation,
        affiliation: r.affiliation,
        website_url: r.website_url,
        phone: r.phone,
        email: r.email,
        address: r.address,
        city: r.city,
        district: r.district,
        image_url: r.image_url,
        college_locations: r.latitude !== null
          ? { latitude: r.latitude, longitude: r.longitude, landmark: r.landmark, map_url: r.map_url }
          : null,
      }));
      return sendJson(res, 200, { data });
    }

    if (method === 'POST' && pathname === '/api/colleges') {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const body = await readJsonBody(req);
      const id = isValidUuid(body.id) ? body.id : crypto.randomUUID();
      const name = String(body.name || '').trim();
      if (!name) return sendJson(res, 400, { error: 'College name is required.' });

      const location = String(body.location || body.address || '');
      const city = String(body.city || location.split(',')[0] || '').trim();
      const district = String(body.district || location.split(',')[0] || '').trim();

      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        await client.query(
          `INSERT INTO colleges (id, college_code, college_name, college_type, address, city, district, established_year, accreditation, affiliation, website_url, phone, email, image_url, is_active)
           VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,TRUE)`,
          [
            id,
            body.college_code || id,
            name,
            body.type || 'Other',
            body.address || location,
            city,
            district,
            body.established_year || null,
            body.accreditation || null,
            body.affiliation || null,
            body.website_url || null,
            body.phone || null,
            body.email || null,
            body.imageUrl || null,
          ]
        );
        await client.query(
          `INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
           VALUES ($1,$2,$3,$4,$5,TRUE)`,
          [id, Number(body.lat) || 0, Number(body.lng) || 0, location, body.mapsUrl || '']
        );
        await client.query('COMMIT');
        return sendJson(res, 201, { id });
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    }

    if (method === 'PUT' && pathname.startsWith('/api/colleges/')) {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const id = pathname.slice('/api/colleges/'.length);
      if (!isValidUuid(id)) return sendJson(res, 400, { error: 'Invalid college ID.' });

      const body = await readJsonBody(req);
      const location = String(body.location || body.address || '');
      const city = String(body.city || location.split(',')[0] || '').trim();
      const district = String(body.district || location.split(',')[0] || '').trim();

      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        await client.query(
          `UPDATE colleges SET
             college_name = $2,
             college_type = $3,
             address = $4,
             city = $5,
             district = $6,
             established_year = $7,
             accreditation = $8,
             affiliation = $9,
             website_url = $10,
             phone = $11,
             email = $12,
             image_url = $13
           WHERE id = $1`,
          [
            id,
            body.name,
            body.type || 'Other',
            body.address || location,
            city,
            district,
            body.established_year || null,
            body.accreditation || null,
            body.affiliation || null,
            body.website_url || null,
            body.phone || null,
            body.email || null,
            body.imageUrl || null,
          ]
        );
        await client.query(
          `INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
           VALUES ($1,$2,$3,$4,$5,TRUE)
           ON CONFLICT (college_id) DO UPDATE SET
             latitude = EXCLUDED.latitude,
             longitude = EXCLUDED.longitude,
             landmark = EXCLUDED.landmark,
             map_url = EXCLUDED.map_url`,
          [id, Number(body.lat) || 0, Number(body.lng) || 0, location, body.mapsUrl || '']
        );
        await client.query('COMMIT');
        return sendJson(res, 200, { ok: true });
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    }

    if (method === 'DELETE' && pathname.startsWith('/api/colleges/')) {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const id = pathname.slice('/api/colleges/'.length);
      if (!isValidUuid(id)) return sendJson(res, 400, { error: 'Invalid college ID.' });
      await pool.query(`DELETE FROM colleges WHERE id = $1`, [id]);
      return sendJson(res, 200, { ok: true });
    }

    if (method === 'POST' && pathname === '/api/colleges/reset') {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const body = await readJsonBody(req, 20 * 1024 * 1024);
      const list = Array.isArray(body.colleges) ? body.colleges : [];
      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        await client.query(`TRUNCATE TABLE colleges CASCADE`);
        for (const c of list) {
          const id = isValidUuid(c.id) ? c.id : crypto.randomUUID();
          const location = String(c.location || c.address || '');
          const city = String(c.city || location.split(',')[0] || '').trim();
          const district = String(c.district || location.split(',')[0] || '').trim();
          await client.query(
            `INSERT INTO colleges (id, college_code, college_name, college_type, address, city, district, established_year, accreditation, affiliation, website_url, phone, email, image_url, is_active)
             VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,TRUE)
             ON CONFLICT (college_code) DO NOTHING`,
            [
              id,
              c.id || id,
              c.name || '',
              c.type || 'Other',
              c.address || location,
              city,
              district,
              c.established_year || null,
              c.accreditation || null,
              c.affiliation || null,
              c.website_url || null,
              c.phone || null,
              c.email || null,
              c.imageUrl || null,
            ]
          );
          await client.query(
            `INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
             VALUES ($1,$2,$3,$4,$5,TRUE)
             ON CONFLICT (college_id) DO NOTHING`,
            [id, Number(c.lat) || 0, Number(c.lng) || 0, location, c.mapsUrl || '']
          );
        }
        await client.query('COMMIT');
        return sendJson(res, 200, { ok: true, count: list.length });
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    }

    // ==================== STUDENT PROFILE ====================
    if (method === 'GET' && pathname === '/api/profile') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      if (profile && profile.date_of_birth) {
        profile.date_of_birth = normalizeDateInput(profile.date_of_birth);
      }
      const eduRes = await pool.query(`SELECT * FROM student_education WHERE student_id = $1 LIMIT 1`, [profile.id]);
      const prefRes = await pool.query(`SELECT * FROM student_preferences WHERE student_id = $1 LIMIT 1`, [profile.id]);
      return sendJson(res, 200, {
        profile,
        education: eduRes.rows[0] || null,
        preferences: prefRes.rows[0] || null,
      });
    }

    if (method === 'PUT' && pathname === '/api/profile') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const body = await readJsonBody(req);
      const normalizedDob = normalizeDateInput(body.date_of_birth);

      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        const profileRes = await client.query(
          `INSERT INTO student_profiles (
             user_id, email, first_name, last_name, phone, date_of_birth, gender,
             city, district, state, pincode, bio, current_education, education_level,
             profile_image_url, preferred_course
           ) VALUES ($1,$2,$3,$4,$5,$6::date,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
           ON CONFLICT (user_id) DO UPDATE SET
             first_name = EXCLUDED.first_name,
             last_name = EXCLUDED.last_name,
             phone = EXCLUDED.phone,
             date_of_birth = EXCLUDED.date_of_birth,
             gender = EXCLUDED.gender,
             city = EXCLUDED.city,
             district = EXCLUDED.district,
             state = EXCLUDED.state,
             pincode = EXCLUDED.pincode,
             bio = EXCLUDED.bio,
             current_education = EXCLUDED.current_education,
             education_level = EXCLUDED.education_level,
             profile_image_url = EXCLUDED.profile_image_url,
             preferred_course = EXCLUDED.preferred_course,
             updated_at = NOW()
           RETURNING *`,
          [
            auth.id,
            auth.email,
            body.first_name || 'Student',
            body.last_name || '',
            body.phone || null,
            normalizedDob,
            body.gender || null,
            body.city || null,
            body.district || null,
            body.state || 'Tamil Nadu',
            body.pincode || null,
            body.bio || null,
            body.current_education || null,
            body.education_level || null,
            body.profile_image_url || null,
            body.preferred_course || null,
          ]
        );
        const savedProfile = profileRes.rows[0];
        if (savedProfile && savedProfile.date_of_birth) {
          savedProfile.date_of_birth = normalizeDateInput(savedProfile.date_of_birth);
        }

        await client.query(
          `INSERT INTO student_preferences (student_id, preferred_course, preferred_city, max_annual_fee)
           VALUES ($1,$2,$3,$4)
           ON CONFLICT (student_id) DO UPDATE SET
             preferred_course = EXCLUDED.preferred_course,
             preferred_city = EXCLUDED.preferred_city,
             max_annual_fee = EXCLUDED.max_annual_fee,
             updated_at = NOW()`,
          [
            savedProfile.id,
            body.preferred_course || null,
            body.preferred_city || null,
            body.max_annual_fee ? Number(body.max_annual_fee) : null,
          ]
        );

        await client.query(`DELETE FROM student_education WHERE student_id = $1`, [savedProfile.id]);
        await client.query(
          `INSERT INTO student_education (student_id, percentage, education_level, course_name)
           VALUES ($1,$2,$3,$4)`,
          [
            savedProfile.id,
            body.percentage ? Number(body.percentage) : null,
            body.education_level || null,
            body.current_education || null,
          ]
        );

        await client.query('COMMIT');
        return sendJson(res, 200, { profile: savedProfile });
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    }

    // ==================== STUDENTS (ADMIN) ====================
    if (method === 'GET' && pathname === '/api/students') {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const { rows } = await pool.query(`SELECT * FROM student_profiles ORDER BY created_at DESC`);
      return sendJson(res, 200, { data: rows });
    }

    if (method === 'DELETE' && pathname.startsWith('/api/students/')) {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const id = pathname.slice('/api/students/'.length);
      if (!isValidUuid(id)) return sendJson(res, 400, { error: 'Invalid student ID.' });
      await pool.query(`DELETE FROM student_profiles WHERE id = $1`, [id]);
      return sendJson(res, 200, { ok: true });
    }

    // ==================== FAVORITES ====================
    if (method === 'GET' && pathname === '/api/favorites') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      const { rows } = await pool.query(
        `SELECT college_id FROM favorite_colleges WHERE student_id = $1 ORDER BY created_at DESC`,
        [profile.id]
      );
      return sendJson(res, 200, { data: rows.map((r) => r.college_id) });
    }

    if (method === 'POST' && pathname === '/api/favorites') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const body = await readJsonBody(req);
      if (!isValidUuid(body.college_id)) return sendJson(res, 400, { error: 'Invalid college ID.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      await pool.query(
        `INSERT INTO favorite_colleges (student_id, college_id) VALUES ($1, $2) ON CONFLICT DO NOTHING`,
        [profile.id, body.college_id]
      );
      return sendJson(res, 201, { ok: true });
    }

    if (method === 'DELETE' && pathname.startsWith('/api/favorites/')) {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const collegeId = pathname.slice('/api/favorites/'.length);
      if (!isValidUuid(collegeId)) return sendJson(res, 400, { error: 'Invalid college ID.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      await pool.query(
        `DELETE FROM favorite_colleges WHERE student_id = $1 AND college_id = $2`,
        [profile.id, collegeId]
      );
      return sendJson(res, 200, { ok: true });
    }

    // ==================== SEARCH HISTORY ====================
    if (method === 'GET' && pathname === '/api/search-history') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      const { rows } = await pool.query(
        `SELECT search_query FROM search_history WHERE student_id = $1 ORDER BY created_at DESC LIMIT 50`,
        [profile.id]
      );
      return sendJson(res, 200, { data: rows.map((r) => r.search_query).filter(Boolean) });
    }

    if (method === 'POST' && pathname === '/api/search-history') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const body = await readJsonBody(req);
      const query = String(body.search_query || '').trim();
      if (!query) return sendJson(res, 400, { error: 'search_query is required.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      await pool.query(
        `INSERT INTO search_history (student_id, search_query) VALUES ($1, $2)`,
        [profile.id, query]
      );
      return sendJson(res, 201, { ok: true });
    }

    if (method === 'DELETE' && pathname === '/api/search-history') {
      const auth = await getAuthUser(req);
      if (!auth) return sendJson(res, 401, { error: 'Authentication required.' });
      const profile = await ensureStudentProfile(auth.id, auth.email);
      await pool.query(`DELETE FROM search_history WHERE student_id = $1`, [profile.id]);
      return sendJson(res, 200, { ok: true });
    }

    // ==================== DEVELOPER PROFILE ====================
    if (method === 'GET' && pathname === '/api/developer') {
      const { rows } = await pool.query(`SELECT * FROM developer_profiles ORDER BY id ASC LIMIT 1`);
      return sendJson(res, 200, { data: rows[0] || null });
    }

    if (method === 'PUT' && pathname === '/api/developer') {
      const auth = await getAuthUser(req);
      if (!auth || auth.role !== 'admin') {
        return sendJson(res, 403, { error: 'Admin access required.' });
      }
      const body = await readJsonBody(req);
      const { rows } = await pool.query(
        `INSERT INTO developer_profiles (id, name, bio, whatsapp_number, github_url, linkedin_url, photo_url, updated_at)
         VALUES ('00000000-0000-0000-0000-000000000001', $1, $2, $3, $4, $5, $6, NOW())
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name,
           bio = EXCLUDED.bio,
           whatsapp_number = EXCLUDED.whatsapp_number,
           github_url = EXCLUDED.github_url,
           linkedin_url = EXCLUDED.linkedin_url,
           photo_url = EXCLUDED.photo_url,
           updated_at = NOW()
         RETURNING *`,
        [
          body.name || 'Bala Subbramanian',
          body.bio || '',
          body.whatsapp_number || null,
          body.github_url || null,
          body.linkedin_url || null,
          body.photo_url || null,
        ]
      );
      return sendJson(res, 200, { data: rows[0] });
    }

    return sendJson(res, 404, { error: `Route not found: ${method} ${pathname}` });
  } catch (err) {
    console.error(`[API ERROR] ${method} ${pathname}:`, err.message);
    if (err.code === '22P02') {
      return sendJson(res, 400, { error: 'Invalid input format.' });
    }
    return sendJson(res, 500, { error: 'Internal server error.' });
  }
}

let initPromise = null;
function ensureInitialized() {
  if (!initPromise) {
    initPromise = seedAdminUser().catch((err) => {
      initPromise = null;
      throw err;
    });
  }
  return initPromise;
}

export async function handler(req, res) {
  await ensureInitialized();
  return handleRequest(req, res);
}

async function start() {
  try {
    const res = await pool.query('SELECT current_database() AS db');
    console.log(`Connected to PostgreSQL database: ${res.rows[0].db}`);
    await ensureInitialized();
    console.log(`Admin account ready: ${ADMIN_EMAIL}`);
  } catch (err) {
    console.error('Failed to connect to PostgreSQL:', err.message);
    process.exit(1);
  }

  const server = http.createServer(handleRequest);
  server.listen(PORT, '127.0.0.1', () => {
    console.log(`PostgreSQL API server running at http://127.0.0.1:${PORT}`);
  });
}

const isDirectRun =
  process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isDirectRun) {
  start();
}
