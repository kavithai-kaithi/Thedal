import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Sparkles, GraduationCap, MapPin, CheckCircle } from 'lucide-react';

export default function About() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen relative overflow-hidden bg-background text-foreground flex flex-col justify-between py-12 px-6">
      <div className="absolute inset-0 z-0">
        <div className="absolute top-10 left-10 w-96 h-96 bg-purple-600 rounded-full mix-blend-multiply filter blur-3xl opacity-10" />
        <div className="absolute top-20 right-20 w-96 h-96 bg-blue-600 rounded-full mix-blend-multiply filter blur-3xl opacity-10" />
      </div>

      <main className="z-10 max-w-4xl mx-auto w-full space-y-8">
        <button 
          onClick={() => navigate(-1)}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
        >
          <ArrowLeft size={16} /> Back
        </button>

        <div className="text-center space-y-4">
          <div className="inline-flex p-3 bg-primary/10 rounded-full text-primary">
            <GraduationCap size={40} />
          </div>
          <h1 className="text-4xl md:text-5xl font-extrabold tracking-tight bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400">
            About Thedal
          </h1>
          <p className="text-muted-foreground text-lg max-w-2xl mx-auto font-light leading-relaxed">
            Thedal (தேடல்) meaning 'The Search' is an advanced, AI-guided educational exploration platform helping students map out their professional future.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 pt-6">
          <div className="glass rounded-3xl p-6 border border-white/10 space-y-4">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <Sparkles className="text-purple-400" size={20} /> Intelligent AI Guidance
            </h2>
            <p className="text-sm text-gray-300 leading-relaxed">
              Leverages advanced Google Gemini modeling to offer hyper-personalized college insights, career roadmaps, placement reports, and chat counselor assistance directly aligned with your target board percentage.
            </p>
          </div>

          <div className="glass rounded-3xl p-6 border border-white/10 space-y-4">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <MapPin className="text-blue-400" size={20} /> Geographic Visualizations
            </h2>
            <p className="text-sm text-gray-300 leading-relaxed">
              Provides direct mapping integration. Instantly see college distances, landmarks, and routes using integrated Google Maps layout details.
            </p>
          </div>
        </div>

        <div className="glass rounded-3xl p-8 border border-white/10 space-y-6">
          <h2 className="text-2xl font-bold text-white text-center">Core Features</h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            {[
              "Personalized Academic Matchmaker",
              "Direct Google Maps Route Navigation",
              "Grounded Counselor AI (Thiravi)",
              "Real-time Placement Records",
              "Accreditation & Fee Trackers",
              "Admin Verification Controls"
            ].map((feature, idx) => (
              <div key={idx} className="flex items-center gap-3">
                <CheckCircle size={18} className="text-green-400 flex-shrink-0" />
                <span className="text-sm text-gray-300">{feature}</span>
              </div>
            ))}
          </div>
        </div>
      </main>

      <footer className="z-10 py-6 text-center text-xs text-muted-foreground/60 border-t border-white/5 mt-12">
        <p>© 2026 Thedal. Built with supreme engineering precision.</p>
      </footer>
    </div>
  );
}
