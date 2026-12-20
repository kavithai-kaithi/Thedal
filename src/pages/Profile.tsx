import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { api } from '../lib/api';
import { ArrowLeft, User, Mail, BookOpen, GraduationCap, Save, CheckCircle2, Sparkles, Sun, Moon } from 'lucide-react';
import { useCollegeStore } from '../lib/store';

const ENGINEERING_COURSES = [
  'B.E. Computer Science and Engineering',
  'B.Tech Information Technology',
  'B.Tech Artificial Intelligence and Data Science',
  'B.E. Artificial Intelligence and Machine Learning',
  'B.E. Cyber Security',
  'B.E. Electronics and Communication Engineering',
  'B.E. Electrical and Electronics Engineering',
  'B.E. Mechanical Engineering',
  'B.E. Civil Engineering',
  'B.E. Mechatronics Engineering',
  'B.E. Robotics and Automation',
  'B.E. Aerospace Engineering',
  'B.E. Automobile Engineering',
  'B.E. Biomedical Engineering',
  'B.Tech Biotechnology',
  'B.Tech Chemical Engineering',
  'B.Tech Food Technology',
  'B.Tech Textile Technology',
  'B.Arch Architecture',
];

const ARTS_SCIENCE_COURSES = [
  'B.Sc. Computer Science',
  'BCA (Bachelor of Computer Applications)',
  'B.Sc. Information Technology',
  'B.Sc. Data Science',
  'B.Sc. Artificial Intelligence',
  'B.Sc. Mathematics',
  'B.Sc. Physics',
  'B.Sc. Chemistry',
  'B.Sc. Biotechnology',
  'B.Sc. Microbiology',
  'B.Sc. Psychology',
  'B.Sc. Visual Communication',
  'B.Com (General)',
  'B.Com (Computer Applications)',
  'B.Com (Accounting & Finance)',
  'B.Com (Professional Accounting)',
  'BBA (Bachelor of Business Administration)',
  'B.A. English Literature',
  'B.A. Tamil Literature',
  'B.A. Economics',
  'B.A. History',
  'B.A. Political Science',
  'B.A. Journalism & Mass Communication',
  'B.A. Sociology',
];

const EDUCATION_OPTIONS = [
  '10th Standard (SSLC)',
  '12th Standard (HSC)',
  'Diploma',
  'Undergraduate (UG)',
  'Postgraduate (PG)',
  'ITI / Vocational',
  'Other',
];

const PRESET_EDUCATION_OPTIONS = EDUCATION_OPTIONS.filter((opt) => opt !== 'Other');

function normalizeDateForInput(value: any): string {
  if (!value) return '';
  const str = String(value).trim();
  const iso = str.match(/^(\d{4}-\d{2}-\d{2})/);
  if (iso) return iso[1];
  const dmy = str.match(/^(\d{2})-(\d{2})-(\d{4})$/);
  if (dmy) return `${dmy[3]}-${dmy[2]}-${dmy[1]}`;
  return '';
}

function normalizeEducationOption(value: any): string {
  if (!value) return '12th Standard (HSC)';
  const str = String(value).trim();
  const lower = str.toLowerCase();
  if (lower.includes('diplom')) return 'Diploma';
  if (lower === '12th standard' || lower.includes('12th')) return '12th Standard (HSC)';
  if (lower === '10th standard' || lower.includes('10th')) return '10th Standard (SSLC)';
  return str;
}

export default function Profile() {
  const navigate = useNavigate();
  const { theme, toggleTheme } = useCollegeStore();
  const [loading, setLoading] = useState(false);
  const [saveSuccess, setSaveSuccess] = useState(false);
  const [saveError, setSaveError] = useState<string | null>(null);
  const [email, setEmail] = useState('');

  // Personal Info
  const [firstName, setFirstName] = useState('');
  const [lastName, setLastName] = useState('');
  const [phone, setPhone] = useState('');
  const [dob, setDob] = useState('');
  const [gender, setGender] = useState('Male');
  const [city, setCity] = useState('');
  const [district, setDistrict] = useState('');
  const [state, setState] = useState('Tamil Nadu');
  const [pincode, setPincode] = useState('');
  const [bio, setBio] = useState('');
  const [avatar, setAvatar] = useState('');

  // Education
  const [currentEducation, setCurrentEducation] = useState('12th Standard (HSC)');
  const [customEducation, setCustomEducation] = useState('');
  const [percentage, setPercentage] = useState('');

  // Preferences
  const [preferredCourse, setPreferredCourse] = useState('B.E. Computer Science and Engineering');
  const [preferredCity, setPreferredCity] = useState('Chennai');
  const [maxFee, setMaxFee] = useState('150000');

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        const img = new Image();
        img.onload = () => {
          const canvas = document.createElement('canvas');
          const MAX_WIDTH = 400;
          const MAX_HEIGHT = 400;
          let width = img.width;
          let height = img.height;

          if (width > height) {
            if (width > MAX_WIDTH) {
              height *= MAX_WIDTH / width;
              width = MAX_WIDTH;
            }
          } else {
            if (height > MAX_HEIGHT) {
              width *= MAX_HEIGHT / height;
              height = MAX_HEIGHT;
            }
          }
          
          canvas.width = width;
          canvas.height = height;
          const ctx = canvas.getContext('2d');
          ctx?.drawImage(img, 0, 0, width, height);
          
          // Compress significantly to fit standard db/network payload limits
          const compressedBase64 = canvas.toDataURL('image/jpeg', 0.7);
          setAvatar(compressedBase64);
        };
        img.src = reader.result as string;
      };
      reader.readAsDataURL(file);
    }
  };

  useEffect(() => {
    // Load session user info
    const loadSessionUser = async () => {
      // Check localStorage mock session first
      const mockUser = localStorage.getItem('mock_user_session');
      if (mockUser) {
        const parsed = JSON.parse(mockUser);
        setEmail(parsed.email || '');
        if (parsed.firstName) setFirstName(parsed.firstName);
        if (parsed.lastName) setLastName(parsed.lastName);
        if (parsed.phone) setPhone(parsed.phone);
        if (parsed.dob) setDob(normalizeDateForInput(parsed.dob));
        if (parsed.gender) setGender(parsed.gender);
        if (parsed.city) setCity(parsed.city);
        if (parsed.district) setDistrict(parsed.district);
        if (parsed.state) setState(parsed.state);
        if (parsed.pincode) setPincode(parsed.pincode);
        if (parsed.bio) setBio(parsed.bio);
        if (parsed.avatar) setAvatar(parsed.avatar);
        if (parsed.currentEducation) {
          const normalized = normalizeEducationOption(parsed.currentEducation);
          if (PRESET_EDUCATION_OPTIONS.includes(normalized)) {
            setCurrentEducation(normalized);
            setCustomEducation('');
          } else {
            setCurrentEducation('Other');
            setCustomEducation(normalized === 'Other' ? '' : normalized);
          }
        }
        if (parsed.percentage) setPercentage(parsed.percentage);
        if (parsed.preferredCourse) setPreferredCourse(parsed.preferredCourse);
        if (parsed.preferredCity) setPreferredCity(parsed.preferredCity);
        if (parsed.maxFee) setMaxFee(parsed.maxFee);
      }

      try {
        const { user } = await api.getMe();
        if (user) {
          setEmail(user.email || '');
          const { profile, education, preferences } = await api.getProfile();
          if (profile) {
            setFirstName(profile.first_name || '');
            setLastName(profile.last_name || '');
            setPhone(profile.phone || '');
            setDob(normalizeDateForInput(profile.date_of_birth));
            setGender(profile.gender || 'Male');
            setCity(profile.city || '');
            setDistrict(profile.district || '');
            setState(profile.state || 'Tamil Nadu');
            setPincode(profile.pincode || '');
            setBio(profile.bio || '');
            const normalizedEdu = normalizeEducationOption(profile.current_education);
            if (PRESET_EDUCATION_OPTIONS.includes(normalizedEdu)) {
              setCurrentEducation(normalizedEdu);
              setCustomEducation('');
            } else {
              setCurrentEducation('Other');
              setCustomEducation(normalizedEdu === 'Other' ? '' : normalizedEdu);
            }
            if (profile.profile_image_url) setAvatar(profile.profile_image_url);

            if (education?.percentage) setPercentage(education.percentage.toString());
            if (preferences?.preferred_course) setPreferredCourse(preferences.preferred_course);
            if (preferences?.preferred_city) setPreferredCity(preferences.preferred_city);
            if (preferences?.max_annual_fee) setMaxFee(preferences.max_annual_fee.toString());
          }
        }
      } catch (err) {
        console.warn('Could not load profile details:', err);
      }
    };
    loadSessionUser();
  }, []);

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setSaveSuccess(false);
    setSaveError(null);

    const normalizedDob = normalizeDateForInput(dob);
    const resolvedEducation =
      currentEducation === 'Other' ? customEducation.trim() || 'Other' : currentEducation;

    // Save to localStorage session cache
    const mockUser = localStorage.getItem('mock_user_session') || '{}';
    const parsed = JSON.parse(mockUser);
    const updated = {
      ...parsed,
      firstName,
      lastName,
      phone,
      dob: normalizedDob,
      gender,
      city,
      district,
      state,
      pincode,
      bio,
      currentEducation: resolvedEducation,
      educationLevel: resolvedEducation,
      percentage,
      preferredCourse,
      preferredCity,
      maxFee,
      avatar,
    };
    localStorage.setItem('mock_user_session', JSON.stringify(updated));

    // Save profile to server
    try {
      const { profile: savedProfile } = await api.saveProfile({
        first_name: firstName,
        last_name: lastName,
        phone,
        date_of_birth: normalizedDob || null,
        gender,
        city,
        district,
        state,
        pincode,
        bio,
        current_education: resolvedEducation,
        education_level: resolvedEducation,
        profile_image_url: avatar,
        preferred_course: preferredCourse,
        preferred_city: preferredCity,
        max_annual_fee: maxFee ? parseFloat(maxFee) : null,
        percentage: percentage ? parseFloat(percentage) : null,
      });
      if (savedProfile?.date_of_birth) {
        const cleanDob = normalizeDateForInput(savedProfile.date_of_birth);
        setDob(cleanDob);
        localStorage.setItem('mock_user_session', JSON.stringify({ ...updated, dob: cleanDob }));
      }
      setSaveSuccess(true);
      setTimeout(() => setSaveSuccess(false), 3000);
    } catch (err: any) {
      console.warn('Profile save failed:', err);
      setSaveError(err?.message || 'Could not save profile right now. Please try again.');
    } finally {
      setLoading(false);
    }
  };



  return (
    <div className="min-h-screen relative overflow-hidden bg-background text-foreground py-12 px-4">
      {/* Background blobs */}
      <div className="absolute inset-0 z-0">
        <div className="absolute top-10 left-10 w-96 h-96 bg-purple-600 rounded-full mix-blend-multiply filter blur-3xl opacity-15 animate-blob" />
        <div className="absolute bottom-10 right-10 w-96 h-96 bg-blue-600 rounded-full mix-blend-multiply filter blur-3xl opacity-15 animate-blob animation-delay-2000" />
      </div>

      <div className="max-w-4xl mx-auto z-10 relative">
        {/* Navigation & Header */}
        <div className="flex items-center justify-between mb-8">
          <div className="flex items-center gap-3">
            <button 
              onClick={() => navigate('/dashboard')}
              className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 text-muted-foreground hover:text-white hover:bg-white/10 transition-colors text-sm font-medium"
            >
              <ArrowLeft size={16} />
              <span>Dashboard</span>
            </button>
            <button
              onClick={toggleTheme}
              className="p-2.5 rounded-xl border border-white/10 hover:bg-white/5 text-foreground transition-all active:scale-95 flex items-center justify-center"
              title={`Switch to ${theme === 'dark' ? 'Light' : 'Dark'} Mode`}
            >
              {theme === 'dark' ? <Sun size={16} className="text-amber-400" /> : <Moon size={16} className="text-indigo-600" />}
            </button>
          </div>
          <div className="flex items-center gap-3">
            <div className="flex items-center gap-2 text-purple-400 font-semibold bg-purple-500/10 border border-purple-500/20 px-3 py-1 rounded-full text-xs">
              <Sparkles size={14} /> Student Profile Center
            </div>
          </div>
        </div>

        {/* Profile Card */}
        <div className="glass rounded-3xl p-6 md:p-8 shadow-2xl relative border border-white/10">
          <div className="absolute top-0 left-0 w-full h-1.5 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500" />

          {/* Hero Header */}
          <div className="flex flex-col md:flex-row items-center gap-6 pb-8 border-b border-white/5 mb-8">
            <div className="relative group">
              <div className="absolute -inset-0.5 bg-gradient-to-r from-blue-500 to-pink-500 rounded-full blur opacity-75 group-hover:opacity-100 transition duration-1000 group-hover:duration-200"></div>
              {avatar ? (
                <img 
                  src={avatar} 
                  alt="Avatar" 
                  className="relative w-28 h-28 rounded-full object-cover border-4 border-background bg-background"
                />
              ) : (
                <div className="relative w-28 h-28 rounded-full border-4 border-background bg-background flex items-center justify-center text-muted-foreground">
                  <User size={40} />
                </div>
              )}
            </div>
            <div className="text-center md:text-left flex-1">
              <h2 className="text-3xl font-extrabold text-white mb-1.5 glow-text">
                {firstName ? `${firstName} ${lastName}` : 'Student Profile'}
              </h2>
              <p className="text-muted-foreground text-sm flex items-center justify-center md:justify-start gap-2 mb-4">
                <Mail size={14} /> {email || 'student@example.com'}
              </p>
              
              <div className="flex flex-wrap justify-center md:justify-start gap-2 items-center">
                <label className="cursor-pointer px-3 py-1.5 rounded-lg bg-white/5 border border-white/10 text-xs font-semibold text-gray-300 hover:text-white hover:bg-white/10 transition-all">
                  Upload Original Pic
                  <input
                    type="file"
                    accept="image/*"
                    onChange={handleFileChange}
                    className="hidden"
                  />
                </label>
              </div>
            </div>
          </div>

          {/* Form */}
          <form onSubmit={handleSave} className="space-y-8">
            {/* Personal Details */}
            <div>
              <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                <User size={18} className="text-blue-400" /> Personal Information
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">First Name</label>
                  <input 
                    type="text" 
                    value={firstName} 
                    onChange={e => setFirstName(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="Bala" 
                    required 
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Last Name</label>
                  <input 
                    type="text" 
                    value={lastName} 
                    onChange={e => setLastName(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="Subbramanian" 
                    required 
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Phone Number</label>
                  <input 
                    type="tel" 
                    value={phone} 
                    onChange={e => setPhone(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="9999999999" 
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Date of Birth</label>
                  <input 
                    type="date" 
                    value={dob} 
                    onChange={e => setDob(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Gender</label>
                  <select 
                    value={gender} 
                    onChange={e => setGender(e.target.value)}
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white text-sm transition-all"
                  >
                    <option value="Male" className="bg-slate-900">Male</option>
                    <option value="Female" className="bg-slate-900">Female</option>
                    <option value="Other" className="bg-slate-900">Other</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">City</label>
                  <input 
                    type="text" 
                    value={city} 
                    onChange={e => setCity(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="Chennai" 
                  />
                </div>
              </div>
            </div>

            {/* Academic Information */}
            <div>
              <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                <BookOpen size={18} className="text-purple-400" /> Academic Qualifications
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Current Education</label>
                  <select
                    value={currentEducation}
                    onChange={e => setCurrentEducation(e.target.value)}
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white text-sm transition-all"
                  >
                    {EDUCATION_OPTIONS.map((opt) => (
                      <option key={opt} value={opt} className="bg-slate-900">{opt}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Percentage / CGPA</label>
                  <input 
                    type="text" 
                    value={percentage} 
                    onChange={e => setPercentage(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="92%" 
                  />
                </div>
                {currentEducation === 'Other' && (
                  <div className="md:col-span-2">
                    <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Enter Your Education Information</label>
                    <input
                      type="text"
                      value={customEducation}
                      onChange={e => setCustomEducation(e.target.value)}
                      className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                      placeholder="e.g., B.Ed, Polytechnic Lateral Entry, Vocational Certificate..."
                      required
                    />
                  </div>
                )}
              </div>
            </div>

            {/* Career & College Preferences */}
            <div>
              <h3 className="text-lg font-bold text-white mb-4 flex items-center gap-2">
                <GraduationCap size={18} className="text-pink-400" /> College Preferences
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Preferred Course</label>
                  <select
                    value={preferredCourse}
                    onChange={e => setPreferredCourse(e.target.value)}
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white text-sm transition-all"
                  >
                    <option value="" className="bg-slate-900">Select a Course</option>
                    {preferredCourse &&
                      !ENGINEERING_COURSES.includes(preferredCourse) &&
                      !ARTS_SCIENCE_COURSES.includes(preferredCourse) && (
                        <option value={preferredCourse} className="bg-slate-900">
                          {preferredCourse}
                        </option>
                      )}
                    <optgroup label="Engineering" className="bg-slate-900 text-blue-300 font-semibold">
                      {ENGINEERING_COURSES.map((course) => (
                        <option key={course} value={course} className="bg-slate-900 text-white font-normal">
                          {course}
                        </option>
                      ))}
                    </optgroup>
                    <optgroup label="Arts & Science" className="bg-slate-900 text-purple-300 font-semibold">
                      {ARTS_SCIENCE_COURSES.map((course) => (
                        <option key={course} value={course} className="bg-slate-900 text-white font-normal">
                          {course}
                        </option>
                      ))}
                    </optgroup>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Preferred Location</label>
                  <input 
                    type="text" 
                    value={preferredCity} 
                    onChange={e => setPreferredCity(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="Coimbatore" 
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2">Max Annual Budget (INR)</label>
                  <input 
                    type="number" 
                    value={maxFee} 
                    onChange={e => setMaxFee(e.target.value)} 
                    className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all"
                    placeholder="150000" 
                  />
                </div>
              </div>
            </div>

            {/* Profile Bio */}
            <div>
              <label className="block text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-2 font-bold text-white">About Me</label>
              <textarea 
                value={bio} 
                onChange={e => setBio(e.target.value)} 
                rows={4}
                className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 text-sm transition-all resize-none"
                placeholder="A brief overview of your academic interests, career goals, or sports qualifications..."
              />
            </div>

            {/* Notification and Save Button */}
            <div className="flex flex-col sm:flex-row items-center justify-between gap-4 pt-4">
              <div>
                {saveSuccess && (
                  <div className="flex items-center gap-2 text-green-400 bg-green-500/10 border border-green-500/20 px-4 py-2.5 rounded-xl text-sm font-semibold animate-bounce">
                    <CheckCircle2 size={18} />
                    <span>Profile saved successfully!</span>
                  </div>
                )}
                {saveError && (
                  <div className="flex items-center gap-2 text-red-400 bg-red-500/10 border border-red-500/20 px-4 py-2.5 rounded-xl text-sm font-semibold">
                    <span>{saveError}</span>
                  </div>
                )}
              </div>

              <button
                type="submit"
                disabled={loading}
                className="w-full sm:w-auto px-8 py-4 rounded-xl font-semibold flex items-center justify-center gap-2 glowing-btn text-white text-sm"
              >
                {loading ? 'Saving...' : 'Save Profile Details'}
                <Save size={18} />
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
}
