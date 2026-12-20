import { useEffect, useState } from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import Home from './pages/Home';
import About from './pages/About';
import Colleges from './pages/Colleges';
import CollegeDetail from './pages/CollegeDetail';
import Courses from './pages/Courses';
import Login from './pages/Login';
import ForgotPassword from './pages/ForgotPassword';
import Verify from './pages/Verify';
import Dashboard from './pages/Dashboard';
import Profile from './pages/Profile';
import Favorites from './pages/Favorites';
import Compare from './pages/Compare';
import Recommendations from './pages/Recommendations';
import Chat from './pages/Chat';
import SearchHistory from './pages/SearchHistory';
import Settings from './pages/Settings';
import Admin from './pages/Admin';
import AdminLogin from './pages/AdminLogin';
import NotFound from './pages/NotFound';
import StudentChatBot from './components/StudentChatBot';
import DeveloperProfile from './pages/DeveloperProfile';
import AdminDeveloper from './pages/AdminDeveloper';
import PrivacyPolicy from './pages/PrivacyPolicy';
import TermsOfService from './pages/TermsOfService';
import { useCollegeStore } from './lib/store';
import ForbiddenPage from './components/ForbiddenPage';
import { supabase } from './lib/supabase';
import { Link } from 'react-router-dom';
import { Code2 } from 'lucide-react';

// Protected Route wrapper for student routes
function StudentRoute({ children }: { children: React.ReactNode }) {
  const [loading, setLoading] = useState(true);
  const [authorized, setAuthorized] = useState(false);

  useEffect(() => {
    async function checkAuth() {
      if (!import.meta.env.VITE_SUPABASE_URL) {
        const session = localStorage.getItem('mock_user_session');
        if (session) {
          const parsed = JSON.parse(session);
          setAuthorized(parsed.role === 'student');
        } else {
          setAuthorized(false);
        }
        setLoading(false);
        return;
      }

      const { data: { session } } = await supabase.auth.getSession();
      if (session?.user) {
        setAuthorized(true);
      } else {
        const localSession = localStorage.getItem('mock_user_session');
        if (localSession) {
          const parsed = JSON.parse(localSession);
          setAuthorized(parsed.role === 'student');
        } else {
          setAuthorized(false);
        }
      }
      setLoading(false);
    }
    checkAuth();
  }, []);

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-background">
        <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-primary"></div>
      </div>
    );
  }

  if (!authorized) return <Navigate to="/login" replace />;
  return <>{children}</>;
}

// Protected Route wrapper for admin routes
function AdminRoute({ children }: { children: React.ReactNode }) {
  const [loading, setLoading] = useState(true);
  const [authorized, setAuthorized] = useState(false);

  useEffect(() => {
    async function checkAuth() {
      if (!import.meta.env.VITE_SUPABASE_URL) {
        const session = localStorage.getItem('mock_user_session');
        if (session) {
          const parsed = JSON.parse(session);
          setAuthorized(parsed.role === 'admin');
        } else {
          setAuthorized(false);
        }
        setLoading(false);
        return;
      }

      const { data: { session } } = await supabase.auth.getSession();
      if (session?.user) {
        // Query the admin profile to verify the admin role
        const { data: adminProfile } = await supabase
          .from('admin_profiles')
          .select('role')
          .eq('user_id', session.user.id)
          .single();

        setAuthorized(adminProfile?.role === 'admin');
      } else {
        const localSession = localStorage.getItem('mock_user_session');
        if (localSession) {
          const parsed = JSON.parse(localSession);
          setAuthorized(parsed.role === 'admin');
        } else {
          setAuthorized(false);
        }
      }
      setLoading(false);
    }
    checkAuth();
  }, []);

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-background">
        <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-primary"></div>
      </div>
    );
  }

  if (!authorized) return <ForbiddenPage />;
  return <>{children}</>;
}

function App() {
  const theme = useCollegeStore(state => state.theme);

  useEffect(() => {
    if (theme === 'light') {
      document.documentElement.classList.add('light');
    } else {
      document.documentElement.classList.remove('light');
    }
  }, [theme]);

  return (
    <div className="min-h-screen bg-background text-foreground selection:bg-primary/30">
      <Routes>
        {/* Public Routes */}
        <Route path="/" element={<Home />} />
        <Route path="/about" element={<About />} />
        <Route path="/colleges" element={<Colleges />} />
        <Route path="/colleges/:id" element={<CollegeDetail />} />
        <Route path="/courses" element={<Courses />} />
        <Route path="/login" element={<Login />} />
        <Route path="/signup" element={<Login />} />
        <Route path="/forgot-password" element={<ForgotPassword />} />
        <Route path="/verify" element={<Verify />} />
        <Route path="/admin-login" element={<AdminLogin />} />
        <Route path="/developer" element={<DeveloperProfile />} />
        <Route path="/privacy" element={<PrivacyPolicy />} />
        <Route path="/privacy-policy" element={<PrivacyPolicy />} />
        <Route path="/terms" element={<TermsOfService />} />
        <Route path="/terms-of-service" element={<TermsOfService />} />

        {/* Student Protected Routes */}
        <Route path="/dashboard" element={<StudentRoute><Dashboard /></StudentRoute>} />
        <Route path="/profile" element={<StudentRoute><Profile /></StudentRoute>} />
        <Route path="/profile/edit" element={<StudentRoute><Profile /></StudentRoute>} />
        <Route path="/favorites" element={<StudentRoute><Favorites /></StudentRoute>} />
        <Route path="/compare" element={<StudentRoute><Compare /></StudentRoute>} />
        <Route path="/recommendations" element={<StudentRoute><Recommendations /></StudentRoute>} />
        <Route path="/chat" element={<StudentRoute><Chat /></StudentRoute>} />
        <Route path="/search-history" element={<StudentRoute><SearchHistory /></StudentRoute>} />
        <Route path="/settings" element={<StudentRoute><Settings /></StudentRoute>} />

        {/* Admin Protected Routes */}
        <Route path="/admin/login" element={<AdminLogin />} />
        <Route path="/admin" element={
          <AdminRoute>
            <Admin />
          </AdminRoute>
        } />
        <Route path="/admin/students" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/students/:id" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/colleges" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/colleges/new" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/colleges/:id/edit" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/courses" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/locations" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/activity-logs" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/settings" element={<AdminRoute><Admin /></AdminRoute>} />
        <Route path="/admin/developer" element={
          <AdminRoute>
            <AdminDeveloper />
          </AdminRoute>
        } />

        {/* 404 Route */}
        <Route path="*" element={<NotFound />} />
      </Routes>
      <StudentChatBot />

      {/* Global Developer Profile Link */}
      <Link 
        to="/developer"
        className="fixed bottom-4 left-4 z-[9999] flex items-center gap-2 px-3 py-1.5 rounded-full bg-black/40 backdrop-blur-md border border-white/10 text-xs font-semibold text-gray-400 hover:text-white hover:bg-white/10 transition-all hover:scale-105 active:scale-95 shadow-lg"
      >
        <Code2 size={14} className="text-purple-400" />
        Developer Profile
      </Link>
    </div>
  );
}

export default App;
