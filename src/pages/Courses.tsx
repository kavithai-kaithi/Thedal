import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Clock, Award } from 'lucide-react';

const POPULAR_COURSES = [
  { id: 'cs', name: 'B.E. Computer Science and Engineering', duration: '4 Years', dept: 'CSE', description: 'Study of computation, algorithms, software design, and artificial intelligence architectures.' },
  { id: 'it', name: 'B.Tech Information Technology', duration: '4 Years', dept: 'IT', description: 'Focus on communication systems, cloud databases, business software, and cybersecurity.' },
  { id: 'ece', name: 'B.E. Electronics and Communication', duration: '4 Years', dept: 'ECE', description: 'Covers semiconductor devices, network protocols, digital signals, and wireless communication.' },
  { id: 'eee', name: 'B.E. Electrical and Electronics', duration: '4 Years', dept: 'EEE', description: 'Covers generation and distribution of electrical power, machines, and control grids.' },
  { id: 'mech', name: 'B.E. Mechanical Engineering', duration: '4 Years', dept: 'MECH', description: 'Classic discipline dealing with thermodynamics, materials, structural analysis, and manufacturing.' },
  { id: 'civil', name: 'B.E. Civil Engineering', duration: '4 Years', dept: 'CIVIL', description: 'Infrastructure design, city layouts, construction materials, and environmental engineering.' },
  { id: 'aids', name: 'B.Tech Artificial Intelligence and Data Science', duration: '4 Years', dept: 'AIDS', description: 'Specialized focus on machine learning algorithms, deep neural nets, and big data analysis.' }
];

export default function Courses() {
  const navigate = useNavigate();
  const [search, setSearch] = useState('');

  const filtered = POPULAR_COURSES.filter(c => 
    c.name.toLowerCase().includes(search.toLowerCase()) ||
    c.dept.toLowerCase().includes(search.toLowerCase())
  );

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
          <h1 className="text-3xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400">
            Academic Courses
          </h1>
          <div className="w-12"></div>
        </div>

        <div className="relative max-w-md">
          <input 
            type="text"
            placeholder="Search courses or departments (e.g. CSE, Mechanical)..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full bg-black/40 border border-white/10 rounded-xl py-3 px-4 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/40"
          />
        </div>

        <div className="space-y-4">
          {filtered.map(c => (
            <div key={c.id} className="glass rounded-3xl p-6 border border-white/10 hover:border-primary/40 transition-all flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
              <div className="space-y-2">
                <div className="flex items-center gap-2">
                  <span className="px-2 py-0.5 rounded-full text-[10px] font-semibold bg-purple-500/20 text-purple-400 border border-purple-500/30 uppercase">
                    {c.dept}
                  </span>
                  <h3 className="text-lg font-bold text-white">{c.name}</h3>
                </div>
                <p className="text-sm text-muted-foreground max-w-2xl">{c.description}</p>
              </div>

              <div className="flex flex-row sm:flex-col items-center sm:items-end gap-2 shrink-0">
                <span className="text-xs text-white/60 flex items-center gap-1">
                  <Clock size={12} className="text-blue-400" /> {c.duration}
                </span>
                <span className="text-xs text-white/60 flex items-center gap-1">
                  <Award size={12} className="text-yellow-400" /> Under Graduate
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
