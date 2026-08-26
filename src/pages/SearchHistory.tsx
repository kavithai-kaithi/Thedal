import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, History, Search } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import { supabase } from '../lib/supabase';

export default function SearchHistory() {
  const navigate = useNavigate();
  const [history, setHistory] = useState<string[]>([]);

  useEffect(() => {
    async function loadSearchHistory() {
      let localHistory: string[] = [];
      const saved = localStorage.getItem('thedal_search_history');
      if (saved) {
        localHistory = JSON.parse(saved) as string[];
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
              const { data: dbHistory } = await supabase
                .from('search_history')
                .select('search_query')
                .eq('student_id', profile.id)
                .order('created_at', { ascending: false });

              if (dbHistory && dbHistory.length > 0) {
                const dbQueries = dbHistory.map(h => h.search_query).filter(Boolean) as string[];
                const merged = Array.from(new Set([...dbQueries, ...localHistory]));
                localStorage.setItem('thedal_search_history', JSON.stringify(merged));
                localHistory = merged;
              }
            }
          }
        } catch (err) {
          console.warn("Failed to load search history from Supabase, fallback to local storage:", err);
        }
      }

      setHistory(localHistory);
    }

    loadSearchHistory();
  }, []);

  const handleClear = async () => {
    setHistory([]);
    localStorage.removeItem('thedal_search_history');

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
              .from('search_history')
              .delete()
              .eq('student_id', profile.id);
          }
        }
      } catch (err) {
        console.warn("Failed to clear search history from Supabase:", err);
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
            <History size={28} /> Search History
          </h1>
          <button 
            onClick={handleClear}
            className="px-4 py-2 rounded-xl bg-red-500/10 hover:bg-red-500/20 text-red-400 border border-red-500/20 text-xs font-semibold transition-all"
          >
            Clear History
          </button>
        </div>

        {history.length === 0 ? (
          <div className="text-center py-20 text-muted-foreground">
            Your search history is empty.
          </div>
        ) : (
          <div className="glass rounded-3xl overflow-hidden border border-white/10 divide-y divide-white/5">
            {history.map((q, idx) => (
              <div 
                key={idx} 
                className="p-5 flex items-center justify-between hover:bg-white/5 transition-colors cursor-pointer"
                onClick={() => {
                  useCollegeStore.getState().triggerSearch(q);
                  navigate('/dashboard');
                }}
              >
                <div className="flex items-center gap-3">
                  <Search size={16} className="text-muted-foreground" />
                  <span className="text-sm font-medium text-white">{q}</span>
                </div>
                <span className="text-xs text-white/40">Recently Searched</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
