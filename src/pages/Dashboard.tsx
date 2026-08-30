import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { LogOut, Search, GraduationCap, Loader2, User, Sun, Moon, Star, History, Sparkles, X } from 'lucide-react';
import { motion } from 'motion/react';
import { supabase } from '../lib/supabase';
import Map from '../components/Map';
import CollegeSidebar from '../components/CollegeSidebar';
import { useCollegeStore } from '../lib/store';
import type { College } from '../lib/store';

export default function Dashboard() {
  const { loadColleges, addCollege, theme, toggleTheme } = useCollegeStore();
  const [selectedCollege, setSelectedCollege] = useState<College | null>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchLoading, setSearchLoading] = useState(false);
  const navigate = useNavigate();

  const [showWelcome, setShowWelcome] = useState(false);
  const [welcomeName, setWelcomeName] = useState('');
  const [activeMapTab, setActiveMapTab] = useState<'Engineering' | 'Arts & Science'>('Engineering');

  useEffect(() => {
    async function loadWelcomeUser() {
      // Check if we have already shown the welcome banner in this session
      const hasShown = sessionStorage.getItem('has_shown_welcome');
      if (hasShown === 'true') return;

      let name = 'Student';

      // 1. Check local mock session first
      const mockSessionStr = localStorage.getItem('mock_user_session');
      if (mockSessionStr) {
        try {
          const mockSession = JSON.parse(mockSessionStr);
          if (mockSession.email) {
            const parts = mockSession.email.split('@')[0];
            name = parts.charAt(0).toUpperCase() + parts.slice(1);
          }
        } catch (e) {}
      }

      // 2. Query Supabase session
      if (import.meta.env.VITE_SUPABASE_URL) {
        try {
          const { data: { user } } = await supabase.auth.getUser();
          if (user) {
            if (user.user_metadata?.full_name) {
              name = user.user_metadata.full_name;
            } else if (user.user_metadata?.name) {
              name = user.user_metadata.name;
            } else {
              // Retrieve profile from student_profiles
              const { data: profile } = await supabase
                .from('student_profiles')
                .select('first_name, last_name')
                .eq('user_id', user.id)
                .single();
              if (profile && profile.first_name) {
                name = `${profile.first_name} ${profile.last_name || ''}`.trim();
              } else if (user.email) {
                const parts = user.email.split('@')[0];
                name = parts.charAt(0).toUpperCase() + parts.slice(1);
              }
            }
          }
        } catch (e) {
          console.warn("Error fetching user for welcome popup:", e);
        }
      }

      setWelcomeName(name);
      setShowWelcome(true);
      sessionStorage.setItem('has_shown_welcome', 'true');

      // Auto-dismiss after 4 seconds
      const timer = setTimeout(() => {
        setShowWelcome(false);
      }, 4000);

      return () => clearTimeout(timer);
    }

    loadWelcomeUser();
  }, []);

  // Load colleges from Supabase when the dashboard mounts
  useEffect(() => {
    loadColleges();
  }, [loadColleges]);

  const handleLogout = async () => {
    if (import.meta.env.VITE_SUPABASE_URL) {
      await supabase.auth.signOut();
    }
    navigate('/');
  };

  const getCollegeType = (query: string): string => {
    const q = query.toLowerCase();
    if (q.includes('arts') || q.includes('science') || q.includes('kalai') || q.includes('ariviyal')) return 'Arts & Science';
    if (q.includes('tech') || q.includes('eng') || q.includes('iit') || q.includes('nit') || q.includes('inst')) return 'Engineering';
    if (q.includes('med') || q.includes('aiims') || q.includes('dent') || q.includes('health') || q.includes('pharm')) return 'Medical';
    if (q.includes('manag') || q.includes('iim') || q.includes('busin') || q.includes('mba')) return 'Management';
    if (q.includes('design') || q.includes('nid') || q.includes('nift')) return 'Design';
    return 'Other';
  };

  const geocodeWithNominatim = async (query: string): Promise<Omit<College, 'id'> | null> => {
    try {
      const url = `https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(query + ', India')}&format=json&limit=1`;
      const response = await fetch(url, {
        headers: { 
          'Accept': 'application/json', 
          'Accept-Language': 'en-US,en;q=0.9',
          'User-Agent': 'ThedalCollegeFinder/1.0 (contact: support@thedal.edu)'
        }
      });
      if (!response.ok) return null;
      const data = await response.json();
      if (data && data[0]) {
        return {
          name: query.replace(/\b\w/g, c => c.toUpperCase()),
          location: data[0].display_name || 'India',
          lat: parseFloat(data[0].lat),
          lng: parseFloat(data[0].lon),
          type: getCollegeType(query)
        };
      }
    } catch (err) {
      console.warn('Nominatim geocoding failed:', err);
    }
    return null;
  };

  const recordSearch = async (q: string) => {
    const saved = localStorage.getItem('thedal_search_history') || '[]';
    let historyList = JSON.parse(saved) as string[];
    historyList = Array.from(new Set([q, ...historyList])).slice(0, 10);
    localStorage.setItem('thedal_search_history', JSON.stringify(historyList));

    if (import.meta.env.VITE_SUPABASE_URL) {
      try {
        const { data: { user } } = await supabase.auth.getUser();
        if (user) {
          const { data: profile } = await supabase
            .from('student_profiles')
            .select('id')
            .eq('user_id', user.id)
            .single();

          if (profile) {
            await supabase.from('search_history').insert({
              student_id: profile.id,
              search_query: q
            });
          }
        }
      } catch (err) {
        console.warn("Failed to sync search query to Supabase:", err);
      }
    }
  };

  const performSearch = async (query: string) => {
    if (!query.trim()) return;
    setSearchLoading(true);
    const q = query.toLowerCase().trim();
    recordSearch(query.trim());

    try {
      const liveColleges = useCollegeStore.getState().colleges;
      const match = liveColleges.find(c =>
        c.name.toLowerCase().includes(q) ||
        c.location.toLowerCase().includes(q)
      );

      if (match) {
        setSelectedCollege(match);
        if (match.type === 'Engineering' || match.type === 'Arts & Science') {
          setActiveMapTab(match.type);
        }
        setSearchLoading(false);
        return;
      }

      const geocoded = await geocodeWithNominatim(query.trim());
      if (geocoded) {
        await addCollege(geocoded);
        const updatedColleges = useCollegeStore.getState().colleges;
        const added = updatedColleges.find(c =>
          c.name.toLowerCase() === geocoded.name.toLowerCase()
        );
        if (added) {
          setSelectedCollege(added);
          if (added.type === 'Engineering' || added.type === 'Arts & Science') {
            setActiveMapTab(added.type);
          }
          setSearchLoading(false);
          return;
        }
      }

      alert(`"${query}" was not found. Please try the full college name or a city/district name.`);
      setSearchLoading(false);
    } catch (err) {
      console.error('Search error:', err);
      alert('An error occurred while searching. Please try again.');
      setSearchLoading(false);
    }
  };

  const handleSearch = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!searchQuery.trim()) return;
    await performSearch(searchQuery);
    setSearchQuery('');
  };

  const searchTrigger = useCollegeStore(state => state.searchTrigger);
  useEffect(() => {
    if (searchTrigger) {
      setSearchQuery(searchTrigger.query);
      performSearch(searchTrigger.query);
    }
  }, [searchTrigger]);

  // Use live store for the Map component via a selector
  const colleges = useCollegeStore(state => state.colleges);

  const [logoGlow, setLogoGlow] = useState(false);
  const handleLogoClick = () => {
    setLogoGlow(true);
    setTimeout(() => setLogoGlow(false), 1500);
  };

  return (
    <div className="h-screen w-full relative flex flex-col overflow-hidden bg-background">
      {/* Attractive Glowing Welcome Popup */}
      {showWelcome && (
        <motion.div
          initial={{ opacity: 0, y: -50, scale: 0.9 }}
          animate={{ opacity: 1, y: 0, scale: 1 }}
          exit={{ opacity: 0, y: -20, scale: 0.95 }}
          className="fixed top-24 left-1/2 -translate-x-1/2 z-[9999] w-full max-w-sm px-4 pointer-events-auto"
        >
          <div className="relative overflow-hidden rounded-2xl border border-primary/30 bg-slate-950/85 backdrop-blur-xl p-5 shadow-[0_0_30px_rgba(59,130,246,0.3)] flex items-center gap-4">
            {/* Top decorative gradient line */}
            <div className="absolute top-0 left-0 w-full h-[3px] bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400" />
            
            {/* Icon Container */}
            <div className="p-2.5 bg-primary/20 text-primary rounded-xl flex-shrink-0 animate-pulse">
              <Sparkles size={20} className="text-purple-400" />
            </div>

            {/* Content */}
            <div className="flex-1">
              <h4 className="text-[10px] font-bold uppercase tracking-wider text-purple-400">System Notification</h4>
              <p className="text-sm font-bold text-white mt-1">Welcome back, <span className="text-transparent bg-clip-text bg-gradient-to-r from-blue-400 to-purple-400">{welcomeName}</span>! 👋</p>
              <p className="text-[10px] text-gray-400 mt-0.5">Let's continue searching your colleges.</p>
            </div>

            {/* Close Button */}
            <button 
              onClick={() => setShowWelcome(false)}
              className="p-1 text-gray-400 hover:text-white rounded-lg hover:bg-white/5 transition-colors"
            >
              <X size={16} />
            </button>
          </div>
        </motion.div>
      )}

      {/* Top Navigation Bar */}
      <nav className="absolute top-0 left-0 w-full z-10 glass px-6 py-4 flex items-center justify-between border-b border-white/10 shadow-lg">
        <div 
          onClick={handleLogoClick}
          className={`flex items-center gap-3 cursor-pointer select-none transition-all duration-300 ${
            logoGlow ? 'scale-105 filter drop-shadow-[0_0_20px_rgba(168,85,247,0.8)]' : ''
          }`}
        >
          <div className="p-2 bg-primary/20 rounded-lg text-primary">
            <GraduationCap size={24} />
          </div>
          <h1 className="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 to-purple-400">
            Thedal
          </h1>
        </div>

        {/* Search Bar */}
        <form onSubmit={handleSearch} className="hidden md:flex flex-1 max-w-md mx-8 relative">
          <Search size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground" />
          <input
            type="text"
            placeholder="Search college name or district (e.g. Mepco, Ramco, Kalasalingam, Madurai)..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            disabled={searchLoading}
            className="w-full bg-black/40 border border-white/10 rounded-full py-2.5 pl-12 pr-10 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/40 transition-all disabled:opacity-50"
          />
          {searchLoading && (
            <Loader2 className="absolute right-4 top-1/2 -translate-y-1/2 text-primary animate-spin" size={18} />
          )}
        </form>

        <div className="flex items-center gap-3">
          <button
            onClick={toggleTheme}
            className="p-2 rounded-lg hover:bg-white/5 text-muted-foreground hover:text-white transition-colors flex items-center justify-center"
            title={`Switch to ${theme === 'dark' ? 'Light' : 'Dark'} Mode`}
          >
            {theme === 'dark' ? <Sun size={18} className="text-amber-400" /> : <Moon size={18} className="text-indigo-600" />}
          </button>
          <button
            onClick={() => navigate('/favorites')}
            className="flex items-center gap-2 px-3 py-2 rounded-lg hover:bg-white/5 text-muted-foreground hover:text-white transition-colors text-sm font-medium"
            title="View Bookmarked Colleges"
          >
            <Star size={18} className="text-yellow-400 fill-yellow-400" />
            <span className="hidden md:inline">Bookmarks</span>
          </button>
          <button
            onClick={() => navigate('/search-history')}
            className="flex items-center gap-2 px-3 py-2 rounded-lg hover:bg-white/5 text-muted-foreground hover:text-white transition-colors text-sm font-medium"
            title="View Search History"
          >
            <History size={18} className="text-blue-400" />
            <span className="hidden md:inline">History</span>
          </button>
          <button
            onClick={() => navigate('/profile')}
            className="flex items-center gap-2 px-3 py-2 rounded-lg hover:bg-white/5 text-muted-foreground hover:text-white transition-colors text-sm font-medium"
          >
            <User size={18} />
            <span className="hidden sm:inline">My Profile</span>
          </button>
          <button
            onClick={handleLogout}
            className="flex items-center gap-2 px-3 py-2 rounded-lg hover:bg-white/5 text-muted-foreground hover:text-red-400 transition-colors text-sm font-medium"
          >
            <LogOut size={18} />
            <span className="hidden sm:inline">Sign Out</span>
          </button>
        </div>
      </nav>

      {/* Main Content Area */}
      <div className="flex-1 w-full h-full relative">
        {/* Mobile Search */}
        <div className="absolute top-20 left-4 right-4 z-[5] md:hidden">
          <form onSubmit={handleSearch} className="relative">
            <Search size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground" />
            <input
              type="text"
              placeholder="Search college or location..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              disabled={searchLoading}
              className="w-full bg-black/85 border border-white/15 rounded-full py-3 pl-12 pr-10 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/40 transition-all shadow-xl"
            />
            {searchLoading && (
              <Loader2 className="absolute right-4 top-1/2 -translate-y-1/2 text-primary animate-spin" size={18} />
            )}
          </form>
        </div>

        {/* Map Type Switcher Tabs */}
        <div className="absolute top-36 md:top-24 left-1/2 -translate-x-1/2 z-[5] flex items-center gap-1 bg-slate-950/80 backdrop-blur-xl p-1 border border-white/10 rounded-2xl shadow-[0_10px_30px_rgba(0,0,0,0.5)]">
          <button
            type="button"
            onClick={() => setActiveMapTab('Engineering')}
            className={`flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-semibold transition-all ${
              activeMapTab === 'Engineering'
                ? 'bg-gradient-to-r from-blue-600 to-indigo-600 text-white shadow-lg shadow-indigo-500/20'
                : 'text-gray-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <GraduationCap size={14} />
            <span>Engineering Map</span>
          </button>
          <button
            type="button"
            onClick={() => setActiveMapTab('Arts & Science')}
            className={`flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-semibold transition-all ${
              activeMapTab === 'Arts & Science'
                ? 'bg-gradient-to-r from-purple-600 to-pink-600 text-white shadow-lg shadow-purple-500/20'
                : 'text-gray-400 hover:text-white hover:bg-white/5'
            }`}
          >
            <Sparkles size={14} />
            <span>Arts & Science Map</span>
          </button>
        </div>

        {/* Map */}
        <Map
          selectedCollegeId={selectedCollege?.id}
          typeFilter={activeMapTab}
          onCollegeSelect={(college) => {
            setSelectedCollege(college);
            recordSearch(college.name);
          }}
        />

        {/* Sidebar */}
        <CollegeSidebar
          college={selectedCollege}
          onClose={() => setSelectedCollege(null)}
        />
      </div>

      {/* College count badge */}
      {colleges.length > 0 && (
        <div className="absolute bottom-4 left-4 z-10 glass px-3 py-1.5 rounded-full text-xs text-white/60 border border-white/10">
          {colleges.filter(c => c.type === activeMapTab).length} {activeMapTab} colleges loaded
        </div>
      )}
    </div>
  );
}
