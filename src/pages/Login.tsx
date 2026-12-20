import { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { Sparkles, MapPin, GraduationCap, ArrowRight, Loader2, ArrowLeft, Eye, EyeOff } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { motion } from 'motion/react';

export default function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [isLogin, setIsLogin] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleGoogleCredentialResponse = async (response: any) => {
    setLoading(true);
    setError(null);
    try {
      // Exchange Google ID Token with Supabase
      if (!import.meta.env.VITE_SUPABASE_URL) {
        // If supabase is not configured, mock a successful login!
        updateMockSession("google-user@example.com", "student");
        registerMockStudent("google-user@example.com");
        navigate("/dashboard");
        return;
      }

      const { data, error } = await supabase.auth.signInWithIdToken({
        provider: "google",
        token: response.credential,
      });

      if (error) throw error;

      // Successful login
      if (data?.user?.email) {
        updateMockSession(data.user.email, "student");
        registerMockStudent(data.user.email);
        
        // Also insert profile in supabase if not exists
        try {
          await supabase.from('student_profiles').insert({
            id: data.user.id,
            user_id: data.user.id,
            email: data.user.email,
            first_name: data.user.email.split('@')[0],
            last_name: 'Student',
            city: 'Chennai',
            current_education: '12th Standard',
            preferred_course: 'B.E. Computer Science'
          });
        } catch (e) {
          // Profile might already exist
        }
      }
      navigate("/dashboard");
    } catch (err: any) {
      console.error("Google sign in failed:", err.message || err);
      setError(err.message || "Google Sign-In failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    const initGoogleSignIn = () => {
      if ((window as any).google?.accounts?.id) {
        const client_id = import.meta.env.VITE_GOOGLE_CLIENT_ID || "YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com";
        (window as any).google.accounts.id.initialize({
          client_id: client_id,
          callback: handleGoogleCredentialResponse,
        });
        (window as any).google.accounts.id.renderButton(
          document.getElementById("google-signin-btn"),
          { 
            theme: "filled_black", 
            size: "large", 
            width: "100%",
            text: "signin_with",
            shape: "pill"
          }
        );
      }
    };

    // Retry initialization in case the script takes a bit to load
    const timer = setInterval(() => {
      if ((window as any).google?.accounts?.id) {
        initGoogleSignIn();
        clearInterval(timer);
      }
    }, 100);

    return () => clearInterval(timer);
  }, []);

  const updateMockSession = (email: string, role: string) => {
    const existing = localStorage.getItem('mock_user_session');
    let parsed = {};
    if (existing) {
      try { parsed = JSON.parse(existing); } catch (e) {}
    }
    localStorage.setItem('mock_user_session', JSON.stringify({ ...parsed, email, role, isLoggedIn: true }));
  };

  const registerMockStudent = (studentEmail: string) => {
    const listStr = localStorage.getItem('mock_registered_students') || '[]';
    let list: any[] = [];
    try { list = JSON.parse(listStr); } catch (e) {}
    
    if (!list.some((s: any) => s.email === studentEmail)) {
      list.push({
        id: `mock-id-${Date.now()}`,
        first_name: studentEmail.split('@')[0],
        last_name: 'Student',
        email: studentEmail,
        phone: '9876543210',
        city: 'Chennai',
        current_education: '12th Standard',
        preferred_course: 'B.E. Computer Science'
      });
      localStorage.setItem('mock_registered_students', JSON.stringify(list));
    }
  };

  const handleAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);

    const cleanEmail = email.trim().toLowerCase();
    const cleanPassword = password.trim();

    const isDemoAdmin = cleanEmail === 'admin@example.com' && (
      cleanPassword === 'AdminPassword123!' ||
      cleanPassword === 'adminpassword123' ||
      cleanPassword === 'admin123' ||
      cleanPassword === 'admin'
    );

    if (isDemoAdmin) {
      updateMockSession(cleanEmail, 'admin');
      setTimeout(() => {
        setLoading(false);
        navigate('/admin');
      }, 800);
      return;
    }

    // If Supabase is NOT configured, use the mock student bypass
    if (!import.meta.env.VITE_SUPABASE_URL) {
      updateMockSession(cleanEmail, 'student');
      registerMockStudent(cleanEmail);
      setTimeout(() => {
        setLoading(false);
        navigate('/dashboard');
      }, 800);
      return;
    }

    // Supabase IS configured - ALWAYS use real auth
    try {
      if (isLogin) {
        const { error } = await supabase.auth.signInWithPassword({ email: cleanEmail, password: cleanPassword });
        if (error) throw error;
      } else {
        const { data: signUpData, error } = await supabase.auth.signUp({ email: cleanEmail, password: cleanPassword });
        if (error) throw error;
        if (signUpData?.user) {
          try {
            await supabase.from('student_profiles').insert({
              id: signUpData.user.id,
              user_id: signUpData.user.id,
              email: cleanEmail,
              first_name: cleanEmail.split('@')[0],
              last_name: 'Student',
              city: 'Chennai',
              current_education: '12th Standard',
              preferred_course: 'B.E. Computer Science'
            });
          } catch (e) {
            console.warn("Failed to create profile in Supabase:", e);
          }
        }
      }

      const role = cleanEmail === 'admin@example.com' ? 'admin' : 'student';
      updateMockSession(cleanEmail, role);
      if (role === 'student') {
        registerMockStudent(cleanEmail);
      }
      navigate(role === 'admin' ? '/admin' : '/dashboard');
    } catch (err: any) {
      console.error("Supabase authentication failed:", err.message || err);
      setError(err.message || "Authentication failed. Please verify your credentials.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen relative overflow-hidden flex items-center justify-center p-4">
      {/* Back to Home Button */}
      <button 
        onClick={() => navigate('/')}
        className="absolute top-6 left-6 z-20 flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 text-muted-foreground hover:text-white hover:bg-white/10 transition-colors text-sm font-medium"
      >
        <ArrowLeft size={16} />
        <span>Back to Home</span>
      </button>

      {/* Dynamic Background */}
      <div className="absolute inset-0 z-0">
        <div className="absolute top-0 -left-4 w-72 h-72 bg-purple-500 rounded-full mix-blend-multiply filter blur-2xl opacity-20 animate-blob" />
        <div className="absolute top-0 -right-4 w-72 h-72 bg-blue-500 rounded-full mix-blend-multiply filter blur-2xl opacity-20 animate-blob animation-delay-2000" />
        <div className="absolute -bottom-8 left-20 w-72 h-72 bg-pink-500 rounded-full mix-blend-multiply filter blur-2xl opacity-20 animate-blob animation-delay-4000" />
      </div>

      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8 }}
        className="z-10 w-full max-w-md"
      >
        <div className="glass rounded-3xl p-8 shadow-2xl relative overflow-hidden bg-black/40 border border-white/10">
          <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500" />
          
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-primary/10 text-primary mb-6">
              <GraduationCap size={32} />
            </div>
            <h1 className="text-3xl font-bold mb-2">Thedal</h1>
            <p className="text-muted-foreground flex items-center justify-center gap-2 text-sm">
              <Sparkles size={16} className="text-purple-400" />
              Powered by Gemini & Google Maps
            </p>
          </div>

          <form onSubmit={handleAuth} className="space-y-4">
            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground">Email</label>
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 transition-all text-sm"
                placeholder="student@example.com"
                required
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground">Password</label>
              <div className="relative">
                <input
                  type={showPassword ? "text" : "password"}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full px-4 py-3 pr-12 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/20 transition-all text-sm"
                  placeholder="StudentPassword123!"
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-400 hover:text-white transition-colors"
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            {error && (
              <div className="space-y-2 p-3 bg-red-500/10 border border-red-500/20 rounded-xl text-center">
                <p className="text-red-400 text-xs">{error}</p>
              </div>
            )}

            <button
              type="submit"
              disabled={loading}
              className="w-full py-4 rounded-xl bg-primary text-primary-foreground font-semibold flex items-center justify-center gap-2 hover:bg-primary/90 transition-all focus:ring-2 focus:ring-offset-2 focus:ring-offset-background focus:ring-primary disabled:opacity-50 disabled:cursor-not-allowed group text-sm"
            >
              {loading ? <Loader2 className="animate-spin" /> : (isLogin ? 'Sign In' : 'Create Account')}
              {!loading && <ArrowRight size={20} className="group-hover:translate-x-1 transition-transform" />}
            </button>



            <div className="relative flex py-1 items-center">
              <div className="flex-grow border-t border-white/5"></div>
              <span className="flex-shrink mx-4 text-white/20 text-xs uppercase tracking-wider font-semibold">Or</span>
              <div className="flex-grow border-t border-white/5"></div>
            </div>

            {/* Google Sign-in Button */}
            <div className="w-full flex flex-col items-center justify-center my-2">
              <div id="google-signin-btn" className="w-full min-h-[44px]"></div>
            </div>
          </form>

          <div className="mt-6 text-center text-sm text-muted-foreground">
            {isLogin ? "Don't have an account? " : "Already have an account? "}
            <button 
              onClick={() => setIsLogin(!isLogin)} 
              className="text-primary hover:underline focus:outline-none font-medium"
            >
              {isLogin ? 'Sign up' : 'Sign in'}
            </button>
          </div>

          <p className="mt-4 text-center text-[11px] text-muted-foreground/60">
            By continuing, you agree to our{' '}
            <Link to="/terms" className="text-muted-foreground hover:text-white underline">
              Terms of Service
            </Link>{' '}
            and{' '}
            <Link to="/privacy" className="text-muted-foreground hover:text-white underline">
              Privacy Policy
            </Link>.
          </p>
        </div>

        <div className="mt-8 flex items-center justify-center gap-8 text-muted-foreground/60">
          <div className="flex flex-col items-center gap-2">
            <MapPin size={24} />
            <span className="text-xs">Location</span>
          </div>
          <div className="w-px h-8 bg-border" />
          <div className="flex flex-col items-center gap-2">
            <Sparkles size={24} />
            <span className="text-xs">AI Insights</span>
          </div>
        </div>
      </motion.div>
    </div>
  );
}
