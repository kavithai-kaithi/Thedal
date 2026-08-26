import { useNavigate } from 'react-router-dom';
import { ShieldAlert, ArrowLeft, Lock } from 'lucide-react';
import { motion } from 'motion/react';

export default function ForbiddenPage() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen relative overflow-hidden flex items-center justify-center p-4 bg-[#030014]">
      {/* Background Gradients */}
      <div className="absolute inset-0 z-0">
        <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-red-600 rounded-full mix-blend-multiply filter blur-3xl opacity-10 animate-blob" />
        <div className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-purple-600 rounded-full mix-blend-multiply filter blur-3xl opacity-10 animate-blob animation-delay-2000" />
      </div>

      <motion.div
        initial={{ opacity: 0, scale: 0.95 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.5 }}
        className="z-10 w-full max-w-lg"
      >
        <div className="glass rounded-3xl p-8 md:p-12 shadow-2xl border border-red-500/20 overflow-hidden text-center backdrop-blur-xl bg-black/40">
          {/* Top glowing boundary line */}
          <div className="absolute top-0 left-0 w-full h-[2px] bg-gradient-to-r from-transparent via-red-500 to-transparent shadow-[0_0_15px_rgba(239,68,68,0.7)]" />

          {/* Locked Shield Icon */}
          <div className="relative inline-flex items-center justify-center w-24 h-24 rounded-full bg-red-500/10 text-red-500 mb-8 border border-red-500/20 shadow-[0_0_30px_rgba(239,68,68,0.15)]">
            <div className="absolute inset-0 rounded-full border border-red-500/30 animate-ping opacity-25" />
            <ShieldAlert size={48} className="animate-pulse" />
            <div className="absolute -bottom-1 -right-1 bg-red-600 text-white p-1.5 rounded-full border border-[#030014]">
              <Lock size={14} />
            </div>
          </div>

          {/* Custom Error Codes */}
          <h1 className="text-6xl md:text-7xl font-extrabold tracking-widest text-transparent bg-clip-text bg-gradient-to-r from-red-500 via-pink-500 to-red-400 font-mono mb-4 drop-shadow-[0_0_15px_rgba(239,68,68,0.3)]">
            $)
          </h1>
          
          <h2 className="text-xl md:text-2xl font-bold text-white mb-3 text-center">
            ERROR: ACCESS DENIED
          </h2>
          
          <p className="text-sm text-gray-400 max-w-sm mx-auto leading-relaxed mb-8">
            This administrative console is strictly restricted. Directly accessing the URL is prohibited. You must authenticate through the main website portal to obtain access permission.
          </p>

          {/* Action Buttons */}
          <div className="flex flex-col sm:flex-row gap-4 justify-center items-center">
            <button
              onClick={() => navigate('/')}
              className="w-full sm:w-auto px-6 py-3 rounded-xl bg-white/5 border border-white/10 text-gray-300 hover:text-white hover:bg-white/10 transition-all duration-200 text-sm font-medium flex items-center justify-center gap-2 group"
            >
              <ArrowLeft size={16} className="group-hover:-translate-x-1 transition-transform" />
              <span>Back to Home</span>
            </button>
            <button
              onClick={() => navigate('/login')}
              className="w-full sm:w-auto px-6 py-3 rounded-xl bg-gradient-to-r from-red-600 to-pink-600 hover:from-red-500 hover:to-pink-500 text-white font-semibold shadow-[0_0_20px_rgba(239,68,68,0.35)] hover:shadow-[0_0_25px_rgba(239,68,68,0.5)] transition-all duration-200 text-sm flex items-center justify-center gap-2"
            >
              <span>Authenticate Portal</span>
            </button>
          </div>
        </div>
      </motion.div>
    </div>
  );
}
