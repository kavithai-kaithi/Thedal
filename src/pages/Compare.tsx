import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, GitCompare, Trash2 } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import type { College } from '../lib/store';

export default function Compare() {
  const navigate = useNavigate();
  const { colleges } = useCollegeStore();
  const [selectedIds, setSelectedIds] = useState<string[]>([]);

  const handleAdd = (id: string) => {
    if (selectedIds.length >= 3) {
      alert("You can compare a maximum of 3 colleges at once.");
      return;
    }
    if (!selectedIds.includes(id)) {
      setSelectedIds([...selectedIds, id]);
    }
  };

  const handleRemove = (id: string) => {
    setSelectedIds(selectedIds.filter(x => x !== id));
  };

  const comparedColleges = selectedIds.map(id => colleges.find(c => c.id === id)).filter(Boolean) as College[];

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-7xl mx-auto space-y-8">
        <div className="flex items-center justify-between border-b border-white/5 pb-6">
          <button 
            onClick={() => navigate(-1)}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
          >
            <ArrowLeft size={16} /> Back
          </button>
          <h1 className="text-3xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400 flex items-center gap-2">
            <GitCompare size={28} /> College Comparison Matrix
          </h1>
          <div className="w-12"></div>
        </div>

        {/* Selection bar */}
        <div className="glass rounded-3xl p-6 border border-white/10 space-y-4">
          <h3 className="text-sm font-semibold text-white">Select Colleges to Compare (Up to 3)</h3>
          <div className="flex flex-wrap gap-2">
            {colleges.slice(0, 12).map(c => {
              const active = selectedIds.includes(c.id);
              return (
                <button 
                  key={c.id}
                  onClick={() => active ? handleRemove(c.id) : handleAdd(c.id)}
                  className={`px-3 py-1.5 rounded-xl border text-xs font-medium transition-all ${
                    active 
                      ? 'bg-primary border-primary text-primary-foreground' 
                      : 'bg-white/5 border-white/10 hover:bg-white/10 text-white'
                  }`}
                >
                  {c.name}
                </button>
              );
            })}
          </div>
        </div>

        {/* Matrix grid */}
        {comparedColleges.length === 0 ? (
          <div className="text-center py-20 text-muted-foreground">
            Select colleges from above to see comparison details side-by-side.
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {comparedColleges.map(c => (
              <div 
                key={c.id} 
                className="glass rounded-3xl overflow-hidden border border-white/10 flex flex-col justify-between relative group glow-hover bg-black/20"
              >
                {/* College Image Header */}
                <div className="h-32 relative bg-slate-900 overflow-hidden border-b border-white/5">
                  <img 
                    src={c.imageUrl || "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80"}
                    className="w-full h-full object-cover opacity-70 group-hover:scale-105 transition-transform duration-300"
                    alt={c.name}
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-black/80 to-transparent pointer-events-none" />
                  <span className="absolute top-4 left-4 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-primary/20 text-primary border border-primary/30 uppercase backdrop-blur-md">
                    {c.type}
                  </span>
                  <button 
                    onClick={() => handleRemove(c.id)}
                    className="absolute top-4 right-4 p-1.5 bg-black/40 hover:bg-red-500/20 text-white hover:text-red-400 rounded-full transition-colors border border-white/10 backdrop-blur-md"
                  >
                    <Trash2 size={14} />
                  </button>
                </div>

                <div className="p-6 flex-1 flex flex-col justify-between space-y-6">
                  <div className="space-y-4">
                    <div>
                      <h3 className="text-xl font-bold text-white line-clamp-2">{c.name}</h3>
                      <p className="text-xs text-muted-foreground mt-1">{c.location}</p>
                    </div>

                    <div className="space-y-3 pt-4 border-t border-white/5">
                      <div className="flex justify-between text-sm">
                        <span className="text-white/60">Latitude</span>
                        <span className="font-semibold text-white">{c.lat.toFixed(6)}</span>
                      </div>
                      <div className="flex justify-between text-sm">
                        <span className="text-white/60">Longitude</span>
                        <span className="font-semibold text-white">{c.lng.toFixed(6)}</span>
                      </div>
                      <div className="flex justify-between text-sm">
                        <span className="text-white/60">Affiliation</span>
                        <span className="font-semibold text-white">Anna University</span>
                      </div>
                    </div>
                  </div>

                  <div className="pt-6 border-t border-white/5 mt-6">
                    <button 
                      onClick={() => {
                        useCollegeStore.getState().triggerSearch(c.name);
                        navigate('/dashboard');
                      }}
                      className="w-full py-3 bg-white/5 hover:bg-primary hover:text-primary-foreground border border-white/10 rounded-xl text-xs font-semibold transition-all active:scale-95"
                    >
                      View on Main Map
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
