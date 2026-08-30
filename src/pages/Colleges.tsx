import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Search, MapPin, ExternalLink } from 'lucide-react';
import { useCollegeStore } from '../lib/store';

export default function Colleges() {
  const navigate = useNavigate();
  const { colleges } = useCollegeStore();
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedType, setSelectedType] = useState('All');
  const [selectedDistrict, setSelectedDistrict] = useState('All');

  const districts = ['All', ...Array.from(new Set(colleges.map(c => c.location.split(',')[0].trim())))];

  const filteredColleges = colleges.filter(c => {
    const matchesSearch = c.name.toLowerCase().includes(searchTerm.toLowerCase()) || 
                          c.location.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesType = selectedType === 'All' || c.type === selectedType;
    const matchesDistrict = selectedDistrict === 'All' || c.location.toLowerCase().includes(selectedDistrict.toLowerCase());
    return matchesSearch && matchesType && matchesDistrict;
  });

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-7xl mx-auto space-y-8">
        {/* Navigation & Header */}
        <div className="flex items-center justify-between border-b border-white/5 pb-6">
          <button 
            onClick={() => navigate('/')}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
          >
            <ArrowLeft size={16} /> Home
          </button>
          <h1 className="text-3xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400">
            Explore All Institutions
          </h1>
          <div className="w-24"></div>
        </div>

        {/* Filter Toolbar */}
        <div className="glass rounded-3xl p-6 border border-white/10 grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="relative">
            <Search size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground" />
            <input 
              type="text"
              placeholder="Search college name or town..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full bg-black/40 border border-white/10 rounded-xl py-3 pl-12 pr-4 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/40"
            />
          </div>

          <div>
            <select 
              value={selectedType}
              onChange={(e) => setSelectedType(e.target.value)}
              className="w-full bg-black/40 border border-white/10 rounded-xl py-3 px-4 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white"
            >
              <option value="All">All Categories</option>
              <option value="Engineering">Engineering</option>
              <option value="Arts & Science">Arts & Science / Kalai</option>
              <option value="Medical">Medical</option>
              <option value="Management">Management</option>
              <option value="Design">Design</option>
              <option value="Other">Other</option>
            </select>
          </div>

          <div>
            <select 
              value={selectedDistrict}
              onChange={(e) => setSelectedDistrict(e.target.value)}
              className="w-full bg-black/40 border border-white/10 rounded-xl py-3 px-4 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white"
            >
              <option value="All">All Locations / Districts</option>
              {districts.map(d => (
                <option key={d} value={d}>{d}</option>
              ))}
            </select>
          </div>
        </div>

        {/* Grid view of colleges */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredColleges.map(c => (
            <div 
              key={c.id} 
              className="glass rounded-3xl overflow-hidden border border-white/10 hover:border-primary/40 transition-all flex flex-col justify-between group glow-hover bg-black/20"
            >
              {/* College Image Thumbnail */}
              <div className="h-44 relative bg-slate-900 overflow-hidden border-b border-white/5">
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

                <div className="pt-6 border-t border-white/5 mt-6 flex items-center justify-between">
                  <span className="text-xs text-white/50">Lat: {c.lat.toFixed(4)}, Lng: {c.lng.toFixed(4)}</span>
                  <div className="flex items-center gap-2">
                    <button 
                      onClick={() => {
                        const url = c.mapsUrl || `https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lng}`;
                        window.open(url, '_blank');
                      }}
                      className="p-2 hover:bg-white/5 rounded-full text-muted-foreground hover:text-white transition-colors"
                      title="Open in Maps"
                    >
                      <ExternalLink size={16} />
                    </button>
                    <button 
                      onClick={() => {
                        useCollegeStore.getState().triggerSearch(c.name);
                        navigate('/dashboard');
                      }}
                      className="px-3 py-1.5 bg-white/5 hover:bg-primary hover:text-primary-foreground border border-white/10 rounded-xl text-xs font-semibold transition-all active:scale-95"
                    >
                      Locate
                    </button>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
