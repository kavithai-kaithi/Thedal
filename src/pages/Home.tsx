import { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { motion } from 'motion/react';
import { GraduationCap, Sparkles, MapPin, ArrowRight, LogIn, ShieldAlert, Sun, Moon, Search } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import { supabase } from '../lib/supabase';

export default function Home() {
  const navigate = useNavigate();
  const [logoGlow, setLogoGlow] = useState(false);
  const handleLogoClick = () => {
    setLogoGlow(true);
    setTimeout(() => setLogoGlow(false), 1500);
  };

  const { theme, toggleTheme } = useCollegeStore();
  const [searchTerm, setSearchTerm] = useState('');
  const [demoCollege, setDemoCollege] = useState(0);
  const [activeTestimonial, setActiveTestimonial] = useState(0);
  const [userCoords, setUserCoords] = useState<{ lat: number; lng: number } | null>(null);
  const [nearestColleges, setNearestColleges] = useState<any[]>([]);

  // Function to calculate distance between two coordinates in km (Haversine formula)
  const getDistance = (lat1: number, lon1: number, lat2: number, lon2: number) => {
    const R = 6371; // Earth's radius in km
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a = 
      Math.sin(dLat/2) * Math.sin(dLat/2) +
      Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * 
      Math.sin(dLon/2) * Math.sin(dLon/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    return R * c;
  };

  // Check login session and navigate appropriately
  const handleExplore = async () => {
    let isLoggedIn = false;
    
    const localSession = localStorage.getItem('mock_user_session');
    if (localSession) {
      try {
        const parsed = JSON.parse(localSession);
        if (parsed.isLoggedIn) isLoggedIn = true;
      } catch(e) {}
    }
    
    if (import.meta.env.VITE_SUPABASE_URL) {
      const { data: { session } } = await supabase.auth.getSession();
      if (session?.user) isLoggedIn = true;
    }

    if (isLoggedIn) {
      navigate('/dashboard');
    } else {
      navigate('/login');
    }
  };

  useEffect(() => {
    const colleges = useCollegeStore.getState().colleges;
    
    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition(
        (position) => {
          const coords = {
            lat: position.coords.latitude,
            lng: position.coords.longitude
          };
          setUserCoords(coords);
          
          // Sort colleges by distance
          const sorted = [...colleges].sort((a, b) => {
            const distA = getDistance(coords.lat, coords.lng, a.lat, a.lng);
            const distB = getDistance(coords.lat, coords.lng, b.lat, b.lng);
            return distA - distB;
          });
          // Show top 3 nearest colleges
          setNearestColleges(sorted.slice(0, 3));
          setDemoCollege(0);
        },
        (error) => {
          console.warn("Geolocation permission denied or error:", error);
          // Fallback to top 3 standard colleges
          setNearestColleges(colleges.slice(0, 3));
          setDemoCollege(0);
        }
      );
    } else {
      // Fallback
      setNearestColleges(colleges.slice(0, 3));
      setDemoCollege(0);
    }
  }, []);

  const handleHeroSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchTerm.trim()) {
      useCollegeStore.getState().triggerSearch(searchTerm.trim());
      handleExplore();
    }
  };

  const testimonials = [
    {
      quote: "Thedal simplified my entire college selection process. Visualizing campuses on the map helped me choose a college with great connectivity, and the AI summaries were spot on!",
      author: "Aditya Kumar",
      role: "B.Tech Aspirant, Chennai",
      avatar: "https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=100&q=80"
    },
    {
      quote: "As a parent, I wanted a clear picture of placements and infrastructure. The instant Gemini analysis gave us comprehensive insights in seconds without scrolling long forums.",
      author: "Ramanathan S.",
      role: "Parent of Engineering Student",
      avatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=100&q=80"
    },
    {
      quote: "Entering coordinates and institution parameters was effortless via the admin center. Instantly saw changes update on the public live maps page.",
      author: "Dr. K. Raghavan",
      role: "Institution Administrator",
      avatar: "https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=100&q=80"
    }
  ];

  return (
    <div className="min-h-screen relative overflow-hidden bg-background text-foreground flex flex-col justify-between">
      {/* Dynamic Background Blobs */}
      <div className="absolute inset-0 z-0 pointer-events-none">
        <div className="absolute top-10 left-10 w-96 h-96 bg-purple-600 rounded-full mix-blend-multiply filter blur-3xl opacity-15 animate-blob animate-delay-1000" />
        <div className="absolute top-20 right-20 w-96 h-96 bg-blue-600 rounded-full mix-blend-multiply filter blur-3xl opacity-15 animate-blob animate-delay-2000" />
        <div className="absolute bottom-20 left-1/3 w-96 h-96 bg-pink-600 rounded-full mix-blend-multiply filter blur-3xl opacity-15 animate-blob animate-delay-4000" />
      </div>

      {/* Header Navigation */}
      <header className="z-10 w-full px-6 py-5 flex items-center justify-between border-b border-white/5 bg-black/20 backdrop-blur-md sticky top-0">
        <div 
          onClick={handleLogoClick}
          className={`flex items-center gap-3 cursor-pointer select-none transition-all duration-300 ${
            logoGlow ? 'scale-105 filter drop-shadow-[0_0_20px_rgba(168,85,247,0.8)]' : ''
          }`}
        >
          <div className="p-2 bg-primary/20 rounded-lg text-primary">
            <GraduationCap size={26} />
          </div>
          <span className="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400">
            Thedal
          </span>
        </div>

        {/* Center Quick Navigation Links */}
        <nav className="hidden md:flex items-center gap-8 text-sm font-semibold text-gray-400">
          <a href="#features" className="hover:text-white transition-colors duration-200">Features</a>
          <Link to="/colleges" className="hover:text-white transition-colors duration-200">Colleges</Link>
          <Link to="/about" className="hover:text-white transition-colors duration-200">About</Link>
        </nav>

        <div className="flex items-center gap-4">
          <button
            onClick={toggleTheme}
            className="p-2.5 rounded-xl border border-white/10 hover:bg-white/5 text-foreground transition-all active:scale-95 flex items-center justify-center"
            title={`Switch to ${theme === 'dark' ? 'Light' : 'Dark'} Mode`}
          >
            {theme === 'dark' ? <Sun size={18} className="text-amber-400" /> : <Moon size={18} className="text-indigo-600" />}
          </button>
          <button 
            onClick={() => navigate('/login')}
            className="px-4 py-2 text-sm font-semibold rounded-xl border border-white/10 hover:bg-white/5 transition-all hidden sm:block"
          >
            Login / Sign Up
          </button>
          <button 
            onClick={handleExplore}
            className="px-5 py-2 text-sm font-semibold rounded-xl bg-primary text-primary-foreground hover:bg-primary/90 transition-all hover:scale-[1.02] shadow-lg shadow-primary/20"
          >
            Explore Dashboard
          </button>
        </div>
      </header>

      {/* Hero Section */}
      <main className="z-10 flex-1 flex flex-col justify-center items-center px-6 py-12 md:py-20 text-center max-w-5xl mx-auto w-full">
        <motion.div
          initial={{ opacity: 0, y: 30 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8 }}
          className="space-y-6 relative w-full"
        >
          {/* Ambient background glow specifically behind the hero text */}
          <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[90%] md:w-3/4 h-[80%] bg-gradient-to-r from-blue-500/10 via-purple-500/10 to-pink-500/10 rounded-full blur-[90px] -z-10 pointer-events-none" />

          <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-purple-500/10 border border-purple-500/20 text-purple-400 text-xs font-semibold mb-2">
            <Sparkles size={14} /> Powered by Gemini 1.5 & Google Maps API
          </div>

          <h1 className="text-5xl md:text-7xl lg:text-8xl font-extrabold leading-[1.05] tracking-tight text-white max-w-4xl mx-auto">
            Explore Colleges with <br />
            <span className="bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-500 font-black tracking-wide filter drop-shadow-[0_0_25px_rgba(168,85,247,0.35)]">
              THEDAL
            </span>
          </h1>

          <p className="text-base md:text-lg text-muted-foreground max-w-2xl mx-auto font-light leading-relaxed">
            An advanced platform designed for students to explore, search, and navigate top-tier educational institutions across India. Visualize locations on interactive maps and receive instant AI-generated performance reports.
          </p>

          {/* Quick-Search Bar directly in Hero */}
          <form onSubmit={handleHeroSearch} className="relative max-w-xl w-full mx-auto pt-4 group">
            <div className="absolute -inset-0.5 bg-gradient-to-r from-blue-500 to-purple-600 rounded-2xl blur opacity-25 group-hover:opacity-40 transition duration-300" />
            <div className="relative flex items-center bg-black/60 backdrop-blur-xl border border-white/10 rounded-2xl p-2 pl-4">
              <Search size={18} className="text-gray-400 mr-2 flex-shrink-0" />
              <input
                type="text"
                placeholder="Search college name, city, or course (e.g. Mepco, PSG, Chennai)..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full bg-transparent text-white placeholder-gray-400 focus:outline-none text-sm pr-2"
              />
              <button
                type="submit"
                className="ml-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white font-semibold text-xs transition-all hover:scale-[1.02] active:scale-95 flex items-center gap-1 shadow-lg shadow-purple-500/20"
              >
                <span>Search</span>
                <ArrowRight size={14} />
              </button>
            </div>
          </form>

          {/* Action Buttons */}
          <div className="pt-6 flex flex-col sm:flex-row items-center justify-center gap-4">
            <button
              onClick={handleExplore}
              className="w-full sm:w-auto px-8 py-4 rounded-xl text-white font-bold flex items-center justify-center gap-2 transition-all hover:scale-[1.03] active:scale-95 group text-sm relative overflow-hidden bg-gradient-to-r from-cyan-500 via-blue-500 to-indigo-600 shadow-[0_0_20px_rgba(6,182,212,0.3)] hover:shadow-[0_0_35px_rgba(6,182,212,0.6)] duration-300"
            >
              Start Exploring
              <ArrowRight size={20} className="group-hover:translate-x-1 transition-transform" />
            </button>
            <button
              onClick={() => navigate('/login')}
              className="w-full sm:w-auto px-8 py-4 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 hover:border-white/20 transition-all font-semibold flex items-center justify-center gap-2 text-sm text-gray-300"
            >
              <LogIn size={20} />
              Login Portal
            </button>
          </div>
        </motion.div>

        {/* Interactive Preview / Live Demo Widget */}
        <motion.div
          initial={{ opacity: 0, y: 40 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.1 }}
          className="w-full max-w-4xl mt-16 md:mt-24 glass rounded-3xl border border-white/10 overflow-hidden shadow-2xl relative text-left bg-slate-900/40 backdrop-blur-xl"
        >
          {/* Window Header */}
          <div className="bg-slate-950/40 px-6 py-4 border-b border-white/5 flex items-center justify-between">
            <div className="flex items-center gap-2">
              <span className="w-3 h-3 rounded-full bg-red-500/80" />
              <span className="w-3 h-3 rounded-full bg-yellow-500/80" />
              <span className="w-3 h-3 rounded-full bg-green-500/80" />
              <span className="text-xs font-mono text-gray-400 ml-4 hidden sm:inline">Thedal Interactive Sandbox</span>
            </div>
            <div className="flex bg-white/5 px-3 py-1.5 rounded-xl border border-white/5 text-xs text-primary font-bold">
              Interactive Map Finder
            </div>
          </div>

          {/* Sandbox Canvas */}
          <div className="p-6 md:p-8 min-h-[360px] flex flex-col md:flex-row gap-6 items-stretch">
            {/* Left Sidebar Mock */}
            <div className="w-full md:w-80 flex flex-col justify-between space-y-4">
              <div className="space-y-3">
                <div className="flex items-center justify-between">
                  <h4 className="text-[11px] font-bold uppercase text-gray-500 tracking-wider">Nearby Institutions</h4>
                  {userCoords && <span className="text-[9px] bg-green-500/20 text-green-400 px-2 py-0.5 rounded-full font-bold">Location Loaded</span>}
                </div>
                {nearestColleges.length > 0 ? (
                  nearestColleges.map((c, idx) => {
                    const distanceStr = userCoords
                      ? `${getDistance(userCoords.lat, userCoords.lng, c.lat, c.lng).toFixed(1)} km away`
                      : c.type;
                    return (
                      <div 
                        key={c.id || idx}
                        onClick={() => {
                          setDemoCollege(idx);
                          handleExplore();
                        }}
                        className={`p-3.5 rounded-xl border transition-all cursor-pointer flex items-center justify-between ${
                          demoCollege === idx 
                            ? 'bg-white/10 border-primary/50 shadow-lg scale-[1.01]' 
                            : 'bg-white/5 border-white/5 hover:bg-white/8 hover:border-white/10'
                        }`}
                      >
                        <div className="space-y-0.5 max-w-[70%]">
                          <h5 className="text-xs font-bold text-white truncate">{c.name}</h5>
                          <p className="text-[10px] text-gray-400 truncate">{c.location}</p>
                        </div>
                        <span className="text-[9px] font-bold px-2 py-1 rounded-md bg-white/5 text-blue-400 border border-white/10 shrink-0">
                          {distanceStr}
                        </span>
                      </div>
                    );
                  })
                ) : (
                  <div className="text-xs text-gray-500 italic py-4 text-center">Finding institutions near you...</div>
                )}
              </div>
              <div className="p-4 rounded-xl bg-primary/5 border border-primary/15 text-[11px] text-gray-400 leading-relaxed">
                📍 Map displays colleges sorted by geographical proximity to your device's current location. Click any list item or pin to log in.
              </div>
            </div>

            {/* Right Map Canvas Mock */}
            <div className="flex-1 min-h-[250px] bg-slate-900/70 border border-white/5 rounded-2xl overflow-hidden relative flex items-center justify-center">
              <div className="absolute inset-0 bg-[linear-gradient(to_right,#80808012_1px,transparent_1px),linear-gradient(to_bottom,#80808012_1px,transparent_1px)] bg-[size:24px_24px] [mask-image:radial-gradient(ellipse_60%_50%_at_50%_50%,#000_70%,transparent_100%)]" />
              
              {nearestColleges.map((c, idx) => {
                const positions = [
                  { top: "35%", left: "30%" },
                  { top: "60%", left: "62%" },
                  { top: "25%", left: "75%" }
                ];
                const pos = positions[idx] || { top: "50%", left: "50%" };
                return (
                  <div 
                    key={c.id || idx}
                    onClick={() => {
                      setDemoCollege(idx);
                      handleExplore();
                    }}
                    className="absolute cursor-pointer group"
                    style={{ top: pos.top, left: pos.left }}
                  >
                    <div className="relative flex flex-col items-center">
                      <div className={`w-8 h-8 rounded-full flex items-center justify-center transition-all relative ${demoCollege === idx ? 'scale-115' : 'scale-90 opacity-60 hover:opacity-90'}`}>
                        <span className={`absolute inset-0 rounded-full bg-purple-500/30 animate-ping duration-1000 ${demoCollege === idx ? 'opacity-100' : 'opacity-0'}`} />
                        <div className={`w-5 h-5 rounded-full border-2 border-white flex items-center justify-center shadow-lg transition-colors ${demoCollege === idx ? 'bg-primary' : 'bg-slate-700'}`}>
                          <MapPin size={10} className="text-white" />
                        </div>
                      </div>
                      <div className={`mt-1 bg-slate-950/90 border border-white/10 px-2 py-0.5 rounded-md text-[9px] text-white whitespace-nowrap shadow-xl transition-all ${demoCollege === idx ? 'scale-100 opacity-100' : 'scale-95 opacity-0 pointer-events-none'}`}>
                        {c.name.split(' ').slice(0, 2).join(' ')}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        </motion.div>

        {/* Feature Cards Grid Section */}
        <div id="features" className="scroll-mt-24 w-full mt-24 md:mt-32">
          <h2 className="text-2xl md:text-3xl font-extrabold text-white text-center mb-12">
            Packed with Modern Features for Intelligent Exploration
          </h2>

          <motion.div
            initial={{ opacity: 0, y: 40 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ duration: 0.8 }}
            className="grid grid-cols-1 md:grid-cols-3 gap-8 text-left"
          >
            {/* Card 1 */}
            <div className="glass rounded-3xl border border-white/10 relative overflow-hidden group flex flex-col transition-all duration-300 hover:border-purple-500/40 hover:-translate-y-2 bg-slate-900/20 backdrop-blur-xl">
              <div className="h-44 w-full overflow-hidden relative">
                <div className="absolute inset-0 bg-gradient-to-t from-slate-950/90 via-slate-950/20 to-transparent z-10" />
                <img 
                  src="https://images.unsplash.com/photo-1524661135-423995f22d0b?auto=format&fit=crop&w=600&q=80" 
                  className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700"
                  alt="Map visualization"
                />
              </div>
              <div className="p-6 flex-1 flex flex-col justify-between">
                <div>
                  <div className="p-3 bg-purple-500/10 text-purple-400 rounded-2xl w-fit mb-4 border border-purple-500/20 shadow-inner">
                    <MapPin size={22} />
                  </div>
                  <h3 className="text-lg font-bold text-white mb-2 group-hover:text-purple-400 transition-colors">Interactive Map Finder</h3>
                  <p className="text-sm text-muted-foreground leading-relaxed">
                    Explore campuses visually with integrated Google Maps. View realistic markers, custom routes, and spatial distributions effortlessly.
                  </p>
                </div>
                <div className="mt-6 pt-4 border-t border-white/5 flex items-center justify-between text-xs text-purple-400 font-semibold cursor-pointer" onClick={handleExplore}>
                  <span>Try Map View</span>
                  <ArrowRight size={14} />
                </div>
              </div>
            </div>

            {/* Card 2 */}
            <div className="glass rounded-3xl border border-white/10 relative overflow-hidden group flex flex-col transition-all duration-300 hover:border-blue-500/40 hover:-translate-y-2 bg-slate-900/20 backdrop-blur-xl">
              <div className="h-44 w-full overflow-hidden relative">
                <div className="absolute inset-0 bg-gradient-to-t from-slate-950/90 via-slate-950/20 to-transparent z-10" />
                <img 
                  src="https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=600&q=80" 
                  className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700"
                  alt="AI Analysis"
                />
              </div>
              <div className="p-6 flex-1 flex flex-col justify-between">
                <div>
                  <div className="p-3 bg-blue-500/10 text-blue-400 rounded-2xl w-fit mb-4 border border-blue-500/20 shadow-inner">
                    <Sparkles size={22} />
                  </div>
                  <h3 className="text-lg font-bold text-white mb-2 group-hover:text-blue-400 transition-colors">Gemini AI Analysis</h3>
                  <p className="text-sm text-muted-foreground leading-relaxed">
                    Get immediate, detailed performance reports on any college including course divisions, placement averages, and campus infrastructure.
                  </p>
                </div>
                <div className="mt-6 pt-4 border-t border-white/5 flex items-center justify-between text-xs text-blue-400 font-semibold cursor-pointer" onClick={handleExplore}>
                  <span>Run Audit Analysis</span>
                  <ArrowRight size={14} />
                </div>
              </div>
            </div>

            {/* Card 3 */}
            <div className="glass rounded-3xl border border-white/10 relative overflow-hidden group flex flex-col transition-all duration-300 hover:border-pink-500/40 hover:-translate-y-2 bg-slate-900/20 backdrop-blur-xl">
              <div className="h-44 w-full overflow-hidden relative">
                <div className="absolute inset-0 bg-gradient-to-t from-slate-950/90 via-slate-950/20 to-transparent z-10" />
                <img 
                  src="https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80" 
                  className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700"
                  alt="University Building"
                />
              </div>
              <div className="p-6 flex-1 flex flex-col justify-between">
                <div>
                  <div className="p-3 bg-pink-500/10 text-pink-400 rounded-2xl w-fit mb-4 border border-pink-500/20 shadow-inner">
                    <ShieldAlert size={22} />
                  </div>
                  <h3 className="text-lg font-bold text-white mb-2 group-hover:text-pink-400 transition-colors">Admin Control Center</h3>
                  <p className="text-sm text-muted-foreground leading-relaxed">
                    Manage institutions dynamically. Add new campuses, modify parameters, coordinates, and categories, updating the registry in real-time.
                  </p>
                </div>
                <div className="mt-6 pt-4 border-t border-white/5 flex items-center justify-between text-xs text-pink-400 font-semibold cursor-pointer" onClick={() => navigate('/admin/login')}>
                  <span>Open Admin Portal</span>
                  <ArrowRight size={14} />
                </div>
              </div>
            </div>
          </motion.div>
        </div>

        {/* Stats Row */}
        <div className="flex flex-wrap items-center justify-center gap-12 mt-20 md:mt-28 pt-8 border-t border-white/5 w-full text-center">
          <div>
            <h4 className="text-3xl font-extrabold text-white">290+</h4>
            <p className="text-[10px] text-muted-foreground uppercase tracking-widest mt-1">Preloaded Colleges</p>
          </div>
          <div className="w-px h-8 bg-white/10 hidden sm:block" />
          <div>
            <h4 className="text-3xl font-extrabold text-white">5+</h4>
            <p className="text-[10px] text-muted-foreground uppercase tracking-widest mt-1">Domain Categories</p>
          </div>
          <div className="w-px h-8 bg-white/10 hidden sm:block" />
          <div>
            <h4 className="text-3xl font-extrabold text-white">100%</h4>
            <p className="text-[10px] text-muted-foreground uppercase tracking-widest mt-1">AI Automated</p>
          </div>
        </div>

        {/* Testimonials Slider Section */}
        <div className="w-full mt-20 md:mt-24 max-w-3xl mx-auto glass p-8 rounded-3xl border border-white/10 relative overflow-hidden bg-slate-900/10">
          <div className="flex flex-col items-center text-center space-y-6">
            <h4 className="text-xs font-bold uppercase tracking-widest text-primary">Student & Admin Reviews</h4>
            
            <p className="text-sm md:text-base text-gray-300 italic max-w-2xl leading-relaxed">
              "{testimonials[activeTestimonial].quote}"
            </p>

            <div className="flex items-center gap-3">
              <img 
                src={testimonials[activeTestimonial].avatar} 
                alt={testimonials[activeTestimonial].author}
                className="w-10 h-10 rounded-full object-cover border border-white/15 shadow-md"
              />
              <div className="text-left">
                <h5 className="text-xs font-bold text-white">{testimonials[activeTestimonial].author}</h5>
                <p className="text-[10px] text-gray-400 mt-0.5">{testimonials[activeTestimonial].role}</p>
              </div>
            </div>

            <div className="flex items-center gap-1.5 pt-2">
              {testimonials.map((_, idx) => (
                <button
                  key={idx}
                  onClick={() => setActiveTestimonial(idx)}
                  className={`w-2 h-2 rounded-full transition-all ${activeTestimonial === idx ? 'bg-primary w-5' : 'bg-white/20'}`}
                />
              ))}
            </div>
          </div>
        </div>

        {/* Tamil Quote Section */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 1 }}
          className="mt-20 md:mt-28 text-center select-none"
        >
          <p 
            className="text-xl md:text-3xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400 animate-pulse tracking-wide"
            style={{ 
              textShadow: '0 0 25px rgba(168, 85, 247, 0.5), 0 0 50px rgba(236, 72, 153, 0.3)',
              fontFamily: '"Outfit", sans-serif'
            }}
          >
            கனவுகள் நனவாகும்… கல்லூரிக் கதைகளின் தொடக்கம்
          </p>
        </motion.div>
      </main>

      {/* Footer */}
      <footer className="z-10 w-full py-6 text-center text-xs text-muted-foreground/60 border-t border-white/5 bg-black/10 space-y-2">
        <div className="flex items-center justify-center gap-4">
          <Link to="/privacy" className="hover:text-white transition-colors">Privacy Policy</Link>
          <span>•</span>
          <Link to="/terms" className="hover:text-white transition-colors">Terms of Service</Link>
        </div>
        <p>© 2026 Thedal. All rights reserved.</p>
      </footer>
    </div>
  );
}
