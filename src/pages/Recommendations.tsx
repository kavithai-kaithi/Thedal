import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Sparkles, Loader2, GraduationCap, Star } from 'lucide-react';
import { useCollegeStore } from '../lib/store';
import { GoogleGenerativeAI } from '@google/generative-ai';

export default function Recommendations() {
  const navigate = useNavigate();
  const { colleges } = useCollegeStore();
  const [loading, setLoading] = useState(false);
  const [recommendations, setRecommendations] = useState<any[]>([]);

  useEffect(() => {
    // Generate AI recommendations based on user profile
    const generateRecommendations = async () => {
      setLoading(true);
      const mockSession = localStorage.getItem('mock_user_session');
      let targetCourse = 'Computer Science';
      let score = '90%';

      if (mockSession) {
        const parsed = JSON.parse(mockSession);
        if (parsed.preferredCourse) targetCourse = parsed.preferredCourse;
        if (parsed.percentage) score = parsed.percentage + '%';
      }

      const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
      if (!apiKey || apiKey === 'mock-key') {
        // Fallback recommendations
        setTimeout(() => {
          setRecommendations([
            {
              collegeName: colleges[0]?.name || "Thiagarajar College of Engineering (TCE)",
              reason: `Based on your interest in ${targetCourse} and strong score of ${score}, this college provides an excellent tech incubation ecosystem and 95%+ campus placements.`,
              score: 98
            },
            {
              collegeName: colleges[1]?.name || "Mepco Schlenk Engineering College",
              reason: `Strong faculty support in core IT subjects. Your academic background fits perfectly with their CSE/IT average cutoffs.`,
              score: 92
            },
            {
              collegeName: colleges[2]?.name || "Ramco Institute of Technology",
              reason: `Modern labs and state-of-the-art computational infrastructure suited for AI & Data Science research.`,
              score: 87
            }
          ]);
          setLoading(false);
        }, 1200);
        return;
      }

      try {
        const genAI = new GoogleGenerativeAI(apiKey);
        const model = genAI.getGenerativeModel({ model: 'gemini-flash-latest' });
        const listStr = colleges.slice(0, 15).map(c => c.name).join(', ');
        
        const prompt = `Student Preferences:
        - Target Course: ${targetCourse}
        - Academic Score: ${score}
        
        Available Colleges: ${listStr}
        
        Select the top 3 best matching colleges for this student and generate a personalized recommendation reason.
        Format your response EXACTLY as a JSON array of objects with keys: "collegeName", "reason", "score" (a match score from 50 to 100). Do not include markdown wraps.`;

        const result = await model.generateContent(prompt);
        const response = await result.response;
        const text = response.text();

        const start = text.indexOf('[');
        const end = text.lastIndexOf(']');
        if (start !== -1 && end !== -1) {
          const json = text.substring(start, end + 1);
          setRecommendations(JSON.parse(json));
        } else {
          throw new Error("Invalid output format");
        }
      } catch (err) {
        console.warn("Recommendations generation failed:", err);
        setRecommendations([
          {
            collegeName: colleges[0]?.name || "Thiagarajar College of Engineering (TCE)",
            reason: `Matches your choice of ${targetCourse} and academic marks. Highly ranked for infrastructure and placements.`,
            score: 95
          }
        ]);
      } finally {
        setLoading(false);
      }
    };

    generateRecommendations();
  }, [colleges]);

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
            <Sparkles size={28} className="text-purple-400" /> AI College Matchmaker
          </h1>
          <div className="w-12"></div>
        </div>

        {loading ? (
          <div className="flex flex-col items-center justify-center py-20 text-purple-400 space-y-4">
            <Loader2 className="animate-spin" size={36} />
            <p className="text-sm font-semibold animate-pulse">Running advanced machine matching algorithms...</p>
          </div>
        ) : (
          <div className="space-y-6">
            {recommendations.map((rec, idx) => (
              <div key={idx} className="glass rounded-3xl p-6 border border-white/10 hover:border-primary/40 transition-all flex flex-col md:flex-row gap-6 items-start md:items-center justify-between group glow-hover">
                <div className="space-y-3">
                  <div className="flex items-center gap-3">
                    <div className="p-3 bg-purple-500/10 text-purple-400 rounded-2xl">
                      <GraduationCap size={24} />
                    </div>
                    <div>
                      <h3 className="text-lg font-bold text-white group-hover:text-primary transition-colors">{rec.collegeName}</h3>
                      <span className="inline-flex items-center gap-1 text-xs text-yellow-400 font-semibold bg-yellow-500/10 px-2 py-0.5 rounded-full border border-yellow-500/20 mt-1">
                        <Star size={12} className="fill-yellow-400" /> Match Score: {rec.score}%
                      </span>
                    </div>
                  </div>
                  <p className="text-sm text-gray-300 leading-relaxed max-w-2xl">{rec.reason}</p>
                </div>

                <button 
                  onClick={() => {
                    useCollegeStore.getState().triggerSearch(rec.collegeName);
                    navigate('/dashboard');
                  }}
                  className="w-full md:w-auto shrink-0 px-6 py-3 bg-primary text-primary-foreground font-semibold rounded-xl text-xs hover:bg-primary/90 transition-all hover:scale-[1.02] active:scale-95"
                >
                  Locate on Map
                </button>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
