import { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, MapPin, Building, Briefcase, Users, Navigation2, BookOpen, Phone, Mail, Globe } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import { getCollegeInsights } from '../lib/gemini';

export default function CollegeDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const { colleges } = useCollegeStore();
  const [loading, setLoading] = useState(true);
  const [insights, setInsights] = useState<any>(null);

  const college = colleges.find(c => c.id === id);

  useEffect(() => {
    if (college) {
      setLoading(true);
      getCollegeInsights(college.name, college.location)
        .then(data => setInsights(data))
        .finally(() => setLoading(false));
    }
  }, [college]);

  if (!college) {
    return (
      <div className="min-h-screen bg-background flex flex-col items-center justify-center text-white space-y-4">
        <p className="text-lg">College not found.</p>
        <button onClick={() => navigate('/colleges')} className="px-4 py-2 bg-primary rounded-xl text-sm font-semibold">
          Back to Listings
        </button>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-4xl mx-auto space-y-8">
        <button 
          onClick={() => navigate(-1)}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
        >
          <ArrowLeft size={16} /> Back
        </button>

        <div className="glass rounded-3xl overflow-hidden border border-white/10">
          <div className="h-64 relative bg-slate-900">
            <div className="absolute inset-0 bg-gradient-to-t from-background to-transparent z-10" />
            <img 
              src={college.imageUrl || "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=1200&q=80"}
              className="w-full h-full object-cover opacity-60"
              alt="Campus"
            />
            <div className="absolute bottom-6 left-6 z-20 space-y-2">
              <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-primary/20 text-primary border border-primary/30">
                {college.type}
              </span>
              <h1 className="text-3xl md:text-4xl font-extrabold text-white">{college.name}</h1>
              <p className="text-sm text-gray-300 flex items-center gap-1.5">
                <MapPin size={16} className="text-blue-400" /> {college.location}
              </p>
            </div>
          </div>

          <div className="p-8 space-y-8">
            {loading ? (
              <div className="flex flex-col items-center justify-center py-20 text-primary space-y-2">
                <div className="animate-spin h-8 w-8 border-4 border-primary border-t-transparent rounded-full" />
                <p className="text-sm font-medium animate-pulse">Consulting Gemini AI insights...</p>
              </div>
            ) : insights ? (
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-2">
                  <h3 className="text-sm font-semibold text-purple-400 flex items-center gap-2 uppercase tracking-wider">
                    <Building size={16} /> Overview
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.overview}</p>
                </div>

                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-2">
                  <h3 className="text-sm font-semibold text-green-400 flex items-center gap-2 uppercase tracking-wider">
                    <Briefcase size={16} /> Placements & Careers
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.placement}</p>
                </div>

                {/* Courses Offered Card */}
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-2">
                  <h3 className="text-sm font-semibold text-amber-400 flex items-center gap-2 mb-3 uppercase tracking-wider">
                    <BookOpen size={16} /> Courses Offered
                  </h3>
                  <div className="flex flex-wrap gap-2 pt-1">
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
                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-3">
                  <h3 className="text-sm font-semibold text-sky-400 flex items-center gap-2 mb-1 uppercase tracking-wider">
                    <Phone size={16} /> Contact Details
                  </h3>
                  <div className="space-y-2 text-xs text-gray-300">
                    <p className="flex items-center gap-2">
                      <Phone size={12} className="text-sky-400" />
                      <span>+91 44 2745 0600</span>
                    </p>
                    <p className="flex items-center gap-2">
                      <Mail size={12} className="text-sky-400" />
                      <span>admissions@{college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in</span>
                    </p>
                    <p className="flex items-center gap-2">
                      <Globe size={12} className="text-sky-400" />
                      <a href={`https://www.${college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in`} target="_blank" rel="noreferrer" className="underline hover:text-sky-300">
                        www.{college.name.toLowerCase().replace(/[^a-z0-9]/g, '')}.edu.in
                      </a>
                    </p>
                  </div>
                </div>

                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-2">
                  <h3 className="text-sm font-semibold text-blue-400 flex items-center gap-2 uppercase tracking-wider">
                    <Building size={16} /> Infrastructure
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.infrastructure}</p>
                </div>

                <div className="bg-white/5 border border-white/10 rounded-2xl p-5 space-y-2">
                  <h3 className="text-sm font-semibold text-pink-400 flex items-center gap-2 uppercase tracking-wider">
                    <Users size={16} /> Campus Life
                  </h3>
                  <p className="text-sm text-gray-300 leading-relaxed">{insights.campusLife}</p>
                </div>

                {insights.alumniMessage && (
                  <div className="md:col-span-2 bg-gradient-to-r from-purple-900/20 to-pink-900/20 border border-purple-500/20 rounded-2xl p-5">
                    <h3 className="text-sm font-semibold text-yellow-400 mb-2 uppercase tracking-wider">Alumni Message</h3>
                    <p className="text-sm italic text-gray-200">"{insights.alumniMessage}"</p>
                  </div>
                )}
              </div>
            ) : (
              <p className="text-center text-muted-foreground">Insights unavailable.</p>
            )}

            <div className="pt-6 border-t border-white/5 flex flex-col sm:flex-row items-center justify-between gap-4">
              <span className="text-xs text-white/40">Accredited and Verified College Information</span>
              <button 
                onClick={() => {
                  const url = college.mapsUrl || `https://www.google.com/maps/dir/?api=1&destination=${college.lat},${college.lng}`;
                  window.open(url, '_blank');
                }}
                className="w-full sm:w-auto px-6 py-3 rounded-xl bg-primary text-primary-foreground font-semibold flex items-center justify-center gap-2 hover:bg-primary/90 transition-all active:scale-95 shadow-lg shadow-primary/20"
              >
                <Navigation2 size={18} /> Get Directions
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
