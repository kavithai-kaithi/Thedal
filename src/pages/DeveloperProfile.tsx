import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, MessageCircle, Code2, Sparkles, Terminal, Link as LinkIcon } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { motion } from 'motion/react';

interface Developer {
  name: string;
  bio: string;
  photo_url: string;
  whatsapp_number: string;
  github_url: string;
  linkedin_url: string;
}

export default function DeveloperProfile() {
  const navigate = useNavigate();
  const [developer, setDeveloper] = useState<Developer | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function loadDeveloper() {
      // First try local mock data
      const mockDev = localStorage.getItem('mock_developer_profile');
      if (mockDev) {
        setDeveloper(JSON.parse(mockDev));
      }

      // Then try Supabase
      if (import.meta.env.VITE_SUPABASE_URL) {
        try {
          const { data, error } = await supabase
            .from('developer_profiles')
            .select('*')
            .limit(1)
            .single();

          if (!error && data) {
            setDeveloper(data as Developer);
            localStorage.setItem('mock_developer_profile', JSON.stringify(data));
          }
        } catch (err) {
          console.error("Failed to load developer profile:", err);
        }
      }
      setLoading(false);
    }
    loadDeveloper();
  }, []);

  const handleWhatsApp = () => {
    if (!developer?.whatsapp_number) {
      alert("WhatsApp number is not configured.");
      return;
    }
    
    // Clean phone number (remove anything that's not a digit)
    const cleanedNumber = developer.whatsapp_number.replace(/\D/g, '');
    const message = encodeURIComponent("Hi, I'm reaching out from the Thedal App!");
    window.open(`https://wa.me/${cleanedNumber}?text=${message}`, '_blank');
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-background flex items-center justify-center">
        <div className="animate-spin text-primary">
          <Code2 size={32} />
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background text-foreground relative overflow-hidden py-12 px-6">
      {/* Dynamic Background Elements */}
      <div className="absolute inset-0 z-0 overflow-hidden pointer-events-none">
        <div className="absolute top-[-10%] right-[-5%] w-[40%] h-[40%] bg-purple-600/20 rounded-full blur-[100px] animate-blob" />
        <div className="absolute bottom-[-10%] left-[-5%] w-[40%] h-[40%] bg-blue-600/20 rounded-full blur-[100px] animate-blob animation-delay-2000" />
      </div>

      <div className="max-w-4xl mx-auto relative z-10">
        {/* Navigation */}
        <button 
          onClick={() => navigate(-1)}
          className="flex items-center gap-2 px-4 py-2 mb-10 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300 w-fit backdrop-blur-md"
        >
          <ArrowLeft size={16} /> Back
        </button>

        {/* Profile Card */}
        <motion.div 
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="glass rounded-3xl p-8 md:p-12 border border-white/10 shadow-2xl relative"
        >
          {/* Accent Line */}
          <div className="absolute top-0 left-0 w-full h-2 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500 rounded-t-3xl" />

          <div className="flex flex-col md:flex-row gap-10 items-center md:items-start">
            
            {/* Developer Photo */}
            <div className="relative group shrink-0">
              <div className="absolute -inset-2 bg-gradient-to-r from-blue-500 to-purple-500 rounded-full blur opacity-40 group-hover:opacity-75 transition duration-500"></div>
              {developer?.photo_url ? (
                <img 
                  src={developer.photo_url} 
                  alt="Developer" 
                  className="relative w-40 h-40 md:w-48 md:h-48 rounded-full object-cover border-4 border-background bg-background shadow-xl"
                />
              ) : (
                <div className="relative w-40 h-40 md:w-48 md:h-48 rounded-full border-4 border-background bg-background/50 flex flex-col items-center justify-center text-muted-foreground shadow-xl backdrop-blur-sm">
                  <Terminal size={40} className="mb-2 opacity-50" />
                  <span className="text-xs font-mono">No Photo</span>
                </div>
              )}
            </div>

            {/* Developer Info */}
            <div className="flex-1 text-center md:text-left">
              <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-primary/10 border border-primary/20 text-primary text-xs font-semibold mb-4">
                <Sparkles size={14} /> Creator & Developer
              </div>
              
              <h1 className="text-4xl md:text-5xl font-extrabold mb-4 bg-clip-text text-transparent bg-gradient-to-r from-white to-gray-400">
                {developer?.name || 'Bala Subbramanian'}
              </h1>
              
              <div className="prose prose-invert max-w-none mb-8">
                <p className="text-lg text-gray-300 leading-relaxed">
                  {developer?.bio || 'Passionate developer and creator of Thedal. Dedicated to building beautiful, intelligent software that solves real-world problems.'}
                </p>
              </div>

              {/* Action Buttons */}
              <div className="flex flex-wrap items-center justify-center md:justify-start gap-4">
                <button
                  onClick={handleWhatsApp}
                  className="px-6 py-3 rounded-xl bg-gradient-to-r from-emerald-500 to-green-600 hover:from-emerald-400 hover:to-green-500 text-white font-semibold flex items-center gap-2 transition-all hover:scale-105 active:scale-95 shadow-lg shadow-emerald-500/25"
                >
                  <MessageCircle size={20} />
                  Say Hello on WhatsApp
                </button>

                {developer?.github_url && (
                  <a
                    href={developer.github_url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="p-3 rounded-xl bg-white/5 hover:bg-white/10 border border-white/10 text-white transition-all hover:scale-110 active:scale-95"
                  >
                    <LinkIcon size={22} />
                  </a>
                )}
                
                {developer?.linkedin_url && (
                  <a
                    href={developer.linkedin_url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="p-3 rounded-xl bg-white/5 hover:bg-white/10 border border-white/10 text-[#0a66c2] hover:text-[#0077b5] transition-all hover:scale-110 active:scale-95"
                  >
                    <LinkIcon size={22} />
                  </a>
                )}
              </div>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
