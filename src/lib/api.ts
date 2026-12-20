const SESSION_TOKEN_KEY = 'thedal_pg_session_token';

export interface AuthUser {
  id: string;
  email: string;
  role: 'student' | 'admin';
  provider: string;
}

export interface AuthResponse {
  user: AuthUser;
  profile: any;
  session: {
    token: string;
    expires_at: string;
  };
}

export function getSessionToken(): string | null {
  return localStorage.getItem(SESSION_TOKEN_KEY);
}

export function setSessionToken(token: string | null) {
  if (token) {
    localStorage.setItem(SESSION_TOKEN_KEY, token);
  } else {
    localStorage.removeItem(SESSION_TOKEN_KEY);
  }
}

async function request<T = any>(path: string, options: RequestInit = {}): Promise<T> {
  const token = getSessionToken();
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...((options.headers as Record<string, string>) || {}),
  };
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  const res = await fetch(path, {
    ...options,
    headers,
  });

  const payload = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(payload?.error || `Request failed (${res.status})`);
  }
  return payload as T;
}

export const api = {
  // Auth
  async signup(email: string, password: string, name?: string): Promise<AuthResponse> {
    const res = await request<AuthResponse>('/api/auth/signup', {
      method: 'POST',
      body: JSON.stringify({ email, password, name }),
    });
    setSessionToken(res.session.token);
    return res;
  },

  async login(email: string, password: string): Promise<AuthResponse> {
    const res = await request<AuthResponse>('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({ email, password }),
    });
    setSessionToken(res.session.token);
    return res;
  },

  async loginWithGoogle(token: string): Promise<AuthResponse> {
    const res = await request<AuthResponse>('/api/auth/google', {
      method: 'POST',
      body: JSON.stringify({ token }),
    });
    setSessionToken(res.session.token);
    return res;
  },

  async logout(): Promise<void> {
    try {
      await request('/api/auth/logout', { method: 'POST' });
    } catch {
      // Ignore network errors on logout
    } finally {
      setSessionToken(null);
    }
  },

  async getMe(): Promise<{ user: AuthUser | null; profile: any }> {
    if (!getSessionToken()) return { user: null, profile: null };
    try {
      return await request('/api/auth/me');
    } catch {
      setSessionToken(null);
      return { user: null, profile: null };
    }
  },

  // Colleges
  async getColleges(): Promise<any[]> {
    const res = await request<{ data: any[] }>('/api/colleges');
    return res.data || [];
  },

  async createCollege(college: any): Promise<{ id: string }> {
    return request('/api/colleges', {
      method: 'POST',
      body: JSON.stringify(college),
    });
  },

  async updateCollege(id: string, college: any): Promise<void> {
    await request(`/api/colleges/${id}`, {
      method: 'PUT',
      body: JSON.stringify(college),
    });
  },

  async deleteCollege(id: string): Promise<void> {
    await request(`/api/colleges/${id}`, { method: 'DELETE' });
  },

  async resetColleges(colleges: any[]): Promise<void> {
    await request('/api/colleges/reset', {
      method: 'POST',
      body: JSON.stringify({ colleges }),
    });
  },

  // Student Profile
  async getProfile(): Promise<{ profile: any; education: any; preferences: any }> {
    return request('/api/profile');
  },

  async saveProfile(data: any): Promise<{ profile: any }> {
    return request('/api/profile', {
      method: 'PUT',
      body: JSON.stringify(data),
    });
  },

  // Admin: Students
  async getStudents(): Promise<any[]> {
    const res = await request<{ data: any[] }>('/api/students');
    return res.data || [];
  },

  async deleteStudent(id: string): Promise<void> {
    await request(`/api/students/${id}`, { method: 'DELETE' });
  },

  // Favorites
  async getFavorites(): Promise<string[]> {
    const res = await request<{ data: string[] }>('/api/favorites');
    return res.data || [];
  },

  async addFavorite(collegeId: string): Promise<void> {
    await request('/api/favorites', {
      method: 'POST',
      body: JSON.stringify({ college_id: collegeId }),
    });
  },

  async removeFavorite(collegeId: string): Promise<void> {
    await request(`/api/favorites/${collegeId}`, { method: 'DELETE' });
  },

  // Search History
  async getSearchHistory(): Promise<string[]> {
    const res = await request<{ data: string[] }>('/api/search-history');
    return res.data || [];
  },

  async addSearchHistory(searchQuery: string): Promise<void> {
    await request('/api/search-history', {
      method: 'POST',
      body: JSON.stringify({ search_query: searchQuery }),
    });
  },

  async clearSearchHistory(): Promise<void> {
    await request('/api/search-history', { method: 'DELETE' });
  },

  // Developer Profile
  async getDeveloperProfile(): Promise<any> {
    const res = await request<{ data: any }>('/api/developer');
    return res.data || null;
  },

  async updateDeveloperProfile(data: any): Promise<any> {
    const res = await request<{ data: any }>('/api/developer', {
      method: 'PUT',
      body: JSON.stringify(data),
    });
    return res.data;
  },
};
