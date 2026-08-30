import { useEffect, useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { X, Navigation2, Building, Briefcase, Users, Star, Loader2, Info, Quote, BookOpen, Phone, Mail, Globe } from 'lucide-react';
import { getCollegeInsights } from '../lib/gemini';
import type { College } from '../lib/store';
import { supabase } from '../lib/supabase';

interface CollegeSidebarProps {
  college: College | null;
  onClose: () => void;
}

interface Insights {
  overview: string;
  placement: string;
  infrastructure: string;
  campusLife: string;
  rating?: string;
  alumniMessage?: string;
}

const CAMPUS_IMAGES = [
  'https://images.unsplash.com/photo-1562774053-701939374585?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1525920980995-f8a382bf42c5?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1498243691581-b145c3f54a5c?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1507537297725-24a1c029d3ca?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1492534513006-37715f336a39?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1517486808906-6ca8b3f04846?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1544531586-fde5298cdd40?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1568790308569-fc69178e792c?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1527891751199-7225231a68dd?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1532649538693-f3a2ec1bf8bd?auto=format&fit=crop&w=600&q=80',
  'https://images.unsplash.com/photo-1595113311145-76af7b088890?auto=format&fit=crop&w=600&q=80'
];

export default function CollegeSidebar({ college, onClose }: CollegeSidebarProps) {
  const [insights, setInsights] = useState<Insights | null>(null);
  const [loading, setLoading] = useState(false);
  const [isBookmarked, setIsBookmarked] = useState(false);

  useEffect(() => {
    if (college) {
      setLoading(true);
      setInsights(null);
      getCollegeInsights(college.name, college.location)
        .then((data) => setInsights(data as Insights))
        .finally(() => setLoading(false));

      // Load bookmark status
      const list = localStorage.getItem('thedal_favorites');
      if (list) {
        const ids = JSON.parse(list) as string[];
        setIsBookmarked(ids.includes(college.id));
      }
    }
  }, [college]);

  const handleToggleBookmark = async () => {
    if (!college) return;

    const list = localStorage.getItem('thedal_favorites') || '[]';
    let ids = JSON.parse(list) as string[];
    let nextBookmarked = false;

    if (ids.includes(college.id)) {
      ids = ids.filter(id => id !== college.id);
    } else {
      ids.push(college.id);
      nextBookmarked = true;
    }

    localStorage.setItem('thedal_favorites', JSON.stringify(ids));
    setIsBookmarked(nextBookmarked);

    // Sync to Supabase if configured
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
            if (nextBookmarked) {
              await supabase.from('favorite_colleges').insert({
                student_id: profile.id,
                college_id: college.id
              });
            } else {
              await supabase
                .from('favorite_colleges')
                .delete()
                .eq('student_id', profile.id)
                .eq('college_id', college.id);
            }
          }
        }
      } catch (err) {
        console.warn("Failed to sync bookmark to Supabase:", err);
      }
    }
  };

  const handleNavigate = () => {
    if (college) {
      const url = college.mapsUrl || `https://www.google.com/maps/dir/?api=1&destination=${college.lat},${college.lng}`;
      window.open(url, '_blank');
    }
  };

  // Get stable unique image index from college ID or name
  const getCampusImage = (id?: string) => {
    if (!id) return CAMPUS_IMAGES[0];
    let sum = 0;
    for (let i = 0; i < id.length; i++) {
      sum += id.charCodeAt(i);
    }
    return CAMPUS_IMAGES[sum % CAMPUS_IMAGES.length];
  };

  return (
    <AnimatePresence>
      {college && (
        <motion.div
          initial={{ x: '100%' }}
          animate={{ x: 0 }}
          exit={{ x: '100%' }}
          transition={{ type: 'spring', damping: 25, stiffness: 200 }}
          className="absolute right-0 top-0 bottom-0 w-full md:w-[450px] bg-card/95 backdrop-blur-xl border-l border-white/10 shadow-2xl z-50 flex flex-col"
        >
          {/* Top Image Banner */}
          <div className="h-44 w-full overflow-hidden relative">
            <div className="absolute inset-0 bg-gradient-to-t from-slate-950 via-slate-950/20 to-transparent z-10" />
            <img 
              src={getCampusImage(college.id || college.name)} 
              className="w-full h-full object-cover"
              alt="College Campus"
            />
            <button 
              onClick={onClose}
              className="absolute top-4 right-4 z-20 p-2 bg-black/60 hover:bg-black/80 rounded-full transition-colors text-white"
            >
              <X size={18} />
            </button>
          </div>

          {/* Header */}
          <div className="p-6 border-b border-white/10 flex flex-col gap-2 bg-gradient-to-br from-white/5 to-transparent relative">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-primary/20 text-primary border border-primary/30">
                  {college.type}
                </span>
                <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-yellow-500/20 text-yellow-400 border border-yellow-500/30 flex items-center gap-1">
                  <Star size={12} className="fill-yellow-400 text-yellow-400" /> 
                  {insights?.rating || '4.5'} / 5.0
                </span>
              </div>
              <button
                onClick={handleToggleBookmark}
                className={`p-2 rounded-full border transition-all duration-300 ${
                  isBookmarked 
                    ? 'bg-yellow-500/20 text-yellow-400 border-yellow-500/40 hover:bg-yellow-500/30' 
                    : 'bg-white/5 text-gray-400 border-white/10 hover:bg-white/10 hover:text-white'
                }`}
                title={isBookmarked ? "Remove Bookmark" : "Bookmark College"}
              >
                <Star size={18} className={isBookmarked ? "fill-yellow-400 text-yellow-400" : ""} />
              </button>
            </div>
            <h2 className="text-2xl font-bold text-white glow-text">{college.name}</h2>
            <div className="text-sm text-muted-foreground flex flex-wrap items-center gap-x-2 gap-y-1">
              <span className="flex items-center gap-1">
                <Navigation2 size={14} className="text-blue-400" /> {college.location}
              </span>
              {college.established_year && (
                <span>• Estd. {college.established_year}</span>
              )}
              {college.affiliation && (
                <span>• {college.affiliation}</span>
              )}
            </div>
          </div>

          {/* Content */}
          <div className="flex-1 overflow-y-auto p-6 space-y-6">
            {loading ? (
              <div className="flex flex-col items-center justify-center h-40 space-y-4 text-primary">
                <Loader2 className="animate-spin" size={32} />
                <p className="text-sm font-medium animate-pulse">Gemini AI is analyzing...</p>
              </div>
            ) : insights ? (
              <motion.div 
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="space-y-6"
              >
                {/* Overview Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors">
                  <h3 className="text-sm font-semibold text-purple-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <Info size={16} /> Overview
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.overview}</p>
                </div>

                {/* Placements Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors">
                  <h3 className="text-sm font-semibold text-green-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <Briefcase size={16} /> Placements & Careers
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.placement}</p>
                </div>

                {/* Courses Offered Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors">
                  <h3 className="text-sm font-semibold text-amber-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <BookOpen size={16} /> Courses Offered
                  </h3>
                  <div className="flex flex-wrap gap-2">
                    {college.type === 'Engineering' ? (
                      ['B.E. Computer Science', 'B.Tech Information Technology', 'B.E. Electronics & Communication', 'B.E. Electrical & Electronics', 'B.Tech AI & Data Science'].map((c, i) => (
                        <span key={i} className="text-xs bg-white/5 border border-white/10 rounded-lg px-2.5 py-1 text-gray-300">{c}</span>
                      ))
                    ) : college.type === 'Arts & Science' ? (
                      ['B.Sc. Computer Science', 'B.Com. Commerce', 'B.C.A. Computer Applications', 'B.A. English Literature', 'B.Sc. Mathematics', 'B.B.A. Business Administration'].map((c, i) => (
                        <span key={i} className="text-xs bg-white/5 border border-white/10 rounded-lg px-2.5 py-1 text-gray-300">{c}</span>
                      ))
                    ) : (
                      ['Bachelor of Medicine (MBBS)', 'B.Sc. Nursing', 'Bachelor of Dental Surgery (BDS)', 'Bachelor of Pharmacy'].map((c, i) => (
                        <span key={i} className="text-xs bg-white/5 border border-white/10 rounded-lg px-2.5 py-1 text-gray-300">{c}</span>
                      ))
                    )}
                  </div>
                </div>

                {/* Contact Information Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors space-y-3">
                  <h3 className="text-sm font-semibold text-sky-400 flex items-center gap-2 mb-1 uppercase tracking-wider">
                    <Phone size={16} /> Contact Details
                  </h3>
                  <div className="space-y-2 text-xs text-gray-300">
                    <p className="flex items-center gap-2">
                      <Phone size={12} className="text-sky-400" />
                      <span>{college.phone || "+91 44 2745 0600"}</span>
                    </p>
                    <p className="flex items-center gap-2">
                      <Mail size={12} className="text-sky-400" />
                      <span>{college.email || `admissions@${college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in`}</span>
                    </p>
                    <p className="flex items-center gap-2">
                      <Globe size={12} className="text-sky-400" />
                      {college.website_url ? (
                        <a href={college.website_url.startsWith('http') ? college.website_url : `https://${college.website_url}`} target="_blank" rel="noreferrer" className="underline hover:text-sky-300">
                          {college.website_url}
                        </a>
                      ) : (
                        <a href={`https://www.${college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in`} target="_blank" rel="noreferrer" className="underline hover:text-sky-300">
                          www.{college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in
                        </a>
                      )}
                    </p>
                  </div>
                </div>

                {/* Infrastructure Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors">
                  <h3 className="text-sm font-semibold text-blue-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <Building size={16} /> Infrastructure
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.infrastructure}</p>
                </div>

                {/* Campus Life Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:bg-white/10 transition-colors">
                  <h3 className="text-sm font-semibold text-pink-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <Users size={16} /> Campus Life
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.campusLife}</p>
                </div>

                {/* Alumni Testimonial Message */}
                {insights.alumniMessage && (
                  <div className="relative bg-gradient-to-r from-purple-900/40 via-pink-900/30 to-purple-900/40 border border-purple-500/20 rounded-2xl p-5 overflow-hidden shadow-inner">
                    <div className="absolute top-2 right-4 text-purple-400/20">
                      <Quote size={40} />
                    </div>
                    <h3 className="text-sm font-semibold text-yellow-400 flex items-center gap-2 mb-2 uppercase tracking-wider">
                      Alumni Message
                    </h3>
                    <p className="text-sm italic text-gray-200 leading-relaxed relative z-10">
                      "{insights.alumniMessage}"
                    </p>
                  </div>
                )}
              </motion.div>
            ) : (
              <div className="text-center text-muted-foreground pt-10">
                Failed to load insights.
              </div>
            )}
          </div>

          {/* Footer Navigation */}
          <div className="p-6 border-t border-white/10 bg-background/50">
            <button 
              onClick={handleNavigate}
              className="w-full py-4 rounded-xl bg-primary text-primary-foreground font-semibold flex items-center justify-center gap-2 hover:bg-primary/90 transition-all hover:scale-[1.02] active:scale-95 shadow-lg shadow-primary/25"
            >
              <Navigation2 size={20} />
              Navigate to College
            </button>
          </div>
        </motion.div>
      )}
    </AnimatePresence>
  );
}
