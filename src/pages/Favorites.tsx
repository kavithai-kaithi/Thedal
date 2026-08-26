import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Star, Trash2, MapPin } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import type { College } from '../lib/store';
import { supabase } from '../lib/supabase';

export default function Favorites() {
  const navigate = useNavigate();
  const { colleges } = useCollegeStore();
  const [favorites, setFavorites] = useState<College[]>([]);

  useEffect(() => {
    async function loadFavorites() {
      let localIds: string[] = [];
      const list = localStorage.getItem('thedal_favorites');
      if (list) {
        localIds = JSON.parse(list) as string[];
      } else {
        const defaultFavs = colleges.slice(0, 3);
        localIds = defaultFavs.map(c => c.id);
        localStorage.setItem('thedal_favorites', JSON.stringify(localIds));
      }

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
              const { data: dbFavs } = await supabase
                .from('favorite_colleges')
                .select('college_id')
                .eq('student_id', profile.id);

              if (dbFavs && dbFavs.length > 0) {
                const dbIds = dbFavs.map(f => f.college_id);
                // merge both lists
                const merged = Array.from(new Set([...localIds, ...dbIds]));
                localStorage.setItem('thedal_favorites', JSON.stringify(merged));
                localIds = merged;
              }
            }
          }
        } catch (err) {
          console.warn("Failed to load favorites from Supabase, fallback to local storage:", err);
        }
      }

      setFavorites(colleges.filter(c => localIds.includes(c.id)));
    }

    loadFavorites();
  }, [colleges]);

  const handleRemove = async (id: string) => {
    const next = favorites.filter(c => c.id !== id);
    setFavorites(next);
    localStorage.setItem('thedal_favorites', JSON.stringify(next.map(c => c.id)));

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
            await supabase
              .from('favorite_colleges')
              .delete()
              .eq('student_id', profile.id)
              .eq('college_id', id);
          }
        }
      } catch (err) {
        console.warn("Failed to delete favorite from Supabase:", err);
      }
    }
  };

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-4xl mx-auto space-y-8">
        <div className="flex items-center justify-between border-b border-white/5 pb-6">
          <button 
            onClick={() => navigate(-1)}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
          >
            <ArrowLeft size={16} /> Back
          </button>
          <h1 className="text-3xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400 flex items-center gap-2">
            <Star size={28} className="text-yellow-400 fill-yellow-400" /> Bookmarked Colleges
          </h1>
          <div className="w-12"></div>
        </div>

        {favorites.length === 0 ? (
          <div className="text-center py-20 text-muted-foreground">
            No bookmarked colleges. Explore colleges on the dashboard to save them!
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {favorites.map(c => (
              <div 
                key={c.id} 
                className="glass rounded-3xl overflow-hidden border border-white/10 hover:border-primary/40 transition-all flex flex-col justify-between group glow-hover bg-black/20"
              >
                {/* College Image Thumbnail */}
                <div className="h-40 relative bg-slate-900 overflow-hidden border-b border-white/5">
                  <img 
                    src={c.imageUrl || "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80"}
                    className="w-full h-full object-cover opacity-70 group-hover:scale-105 transition-transform duration-300 cursor-pointer"
                    alt={c.name}
                    onClick={() => navigate(`/colleges/${c.id}`)}
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/20 to-transparent pointer-events-none" />
                  <span className="absolute top-4 left-4 px-2.5 py-0.5 rounded-full text-xs font-semibold bg-primary/20 text-primary border border-primary/30 backdrop-blur-md">
                    {c.type}
                  </span>
                  <button 
                    onClick={() => handleRemove(c.id)}
                    className="absolute top-4 right-4 p-2 bg-black/40 hover:bg-red-500/20 text-white hover:text-red-400 rounded-full transition-colors border border-white/10 backdrop-blur-md"
                    title="Remove Bookmark"
                  >
                    <Trash2 size={14} />
                  </button>
                </div>

                {/* College Info Body */}
                <div className="p-6 flex-1 flex flex-col justify-between">
                  <div className="space-y-3">
                    <h3 
                      onClick={() => navigate(`/colleges/${c.id}`)}
                      className="text-lg font-bold text-white group-hover:text-primary transition-colors cursor-pointer line-clamp-2"
                    >
                      {c.name}
                    </h3>
                    <p className="text-sm text-muted-foreground flex items-center gap-1.5">
                      <MapPin size={14} className="text-blue-400 shrink-0" /> 
                      <span className="truncate">{c.location}</span>
                    </p>
                  </div>

                  <div className="pt-6 border-t border-white/5 mt-6 flex justify-end">
                    <button 
                      onClick={() => {
                        useCollegeStore.getState().triggerSearch(c.name);
                        navigate('/dashboard');
                      }}
                      className="px-4 py-2 bg-primary text-primary-foreground rounded-xl text-xs font-semibold hover:bg-primary/95 transition-all active:scale-95"
                    >
                      Locate on Map
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
