import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Sparkles, GraduationCap, ArrowRight, Loader2, ArrowLeft, ShieldCheck } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { motion } from 'motion/react';

export default function AdminLogin() {
  const [email, setEmail] = useState('admin@example.com');
  const [password, setPassword] = useState('AdminPassword123!');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);

    // Bypass with demo credentials if matched (regardless of Supabase status)
    if (email === 'admin@example.com' && password === 'AdminPassword123!') {
      localStorage.setItem('mock_user_session', JSON.stringify({ email, role: 'admin', isLoggedIn: true }));
      setTimeout(() => {
        setLoading(false);
        navigate('/admin');
      }, 800);
      return;
    }

    try {
      if (!import.meta.env.VITE_SUPABASE_URL) {
        localStorage.setItem('mock_user_session', JSON.stringify({ email, role: 'admin', isLoggedIn: true }));
        setTimeout(() => navigate('/admin'), 800);
        return;
      }

      // Try logging in with Supabase
      const { error } = await supabase.auth.signInWithPassword({ email, password });
      if (error) throw error;

      localStorage.setItem('mock_user_session', JSON.stringify({ email, role: 'admin', isLoggedIn: true }));
      navigate('/admin');
    } catch (err: any) {
      console.error("Supabase admin authentication failed:", err.message || err);
      setError(err.message || "Admin authentication failed. Please verify your credentials.");
    } finally {
      setLoading(false);
    }
  };

  const handleDemoLogin = () => {
    localStorage.setItem('mock_user_session', JSON.stringify({ email: 'admin@example.com', role: 'admin', isLoggedIn: true }));
    navigate('/admin');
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
        <div className="absolute top-0 -right-4 w-72 h-72 bg-purple-500 rounded-full mix-blend-multiply filter blur-2xl opacity-15 animate-blob" />
        <div className="absolute bottom-0 -left-4 w-72 h-72 bg-pink-500 rounded-full mix-blend-multiply filter blur-2xl opacity-15 animate-blob animation-delay-4000" />
      </div>

      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8 }}
        className="z-10 w-full max-w-md"
      >
        <div className="glass rounded-3xl p-8 shadow-2xl relative overflow-hidden">
          <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-purple-500 via-pink-500 to-red-500" />
          
          <div className="text-center mb-8">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-purple-500/10 text-purple-400 mb-6 border border-purple-500/20">
              <ShieldCheck size={32} />
            </div>
            <h1 className="text-3xl font-bold mb-2">Admin Panel</h1>
            <p className="text-muted-foreground flex items-center justify-center gap-2 text-sm">
              <GraduationCap size={16} /> Secure Management Console
            </p>
          </div>

          <form onSubmit={handleAuth} className="space-y-4">
            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground">Admin Email</label>
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-purple-500/50 text-white placeholder-white/30 transition-all text-sm font-mono"
                placeholder="admin@example.com"
                required
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground">Password</label>
              <input
                type="password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full px-4 py-3 bg-white/5 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-purple-500/50 text-white placeholder-white/30 transition-all text-sm"
                placeholder="••••••••"
                required
              />
            </div>

            {error && (
              <div className="space-y-2 p-3 bg-red-500/10 border border-red-500/20 rounded-xl text-center">
                <p className="text-red-400 text-xs">{error}</p>
                <button
                  type="button"
                  onClick={handleDemoLogin}
                  className="w-full py-1.5 mt-1 rounded-lg bg-purple-500/20 border border-purple-500/30 text-purple-300 hover:bg-purple-500/30 text-xs font-semibold transition-all"
                >
                  Bypass & Go to Admin (Demo Mode)
                </button>
              </div>
            )}

            <button
              type="submit"
              disabled={loading}
              className="w-full py-4 rounded-xl bg-purple-600 hover:bg-purple-700 text-white font-semibold flex items-center justify-center gap-2 transition-all focus:ring-2 focus:ring-offset-2 focus:ring-offset-background focus:ring-purple-500 disabled:opacity-50 disabled:cursor-not-allowed group text-sm"
            >
              {loading ? <Loader2 className="animate-spin" /> : 'Log In as Administrator'}
              {!loading && <ArrowRight size={20} className="group-hover:translate-x-1 transition-transform" />}
            </button>

            <div className="relative flex py-2 items-center">
              <div className="flex-grow border-t border-white/5"></div>
              <span className="flex-shrink mx-4 text-white/20 text-xs uppercase tracking-wider font-semibold">Or</span>
              <div className="flex-grow border-t border-white/5"></div>
            </div>

            <button
              type="button"
              onClick={handleDemoLogin}
              className="w-full py-3.5 rounded-xl border border-white/10 bg-white/5 text-sm text-gray-300 font-medium hover:bg-white/10 hover:border-white/20 transition-all flex items-center justify-center gap-1.5"
            >
              <Sparkles size={16} className="text-purple-400" />
              Direct Administrator Bypass
            </button>
          </form>
        </div>
      </motion.div>
    </div>
  );
}
