import { useNavigate } from 'react-router-dom';
import { CheckCircle2 } from 'lucide-react';
import { motion } from 'motion/react';

export default function Verify() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen relative overflow-hidden flex items-center justify-center p-4 bg-background">
      <div className="absolute inset-0 z-0">
        <div className="absolute top-10 left-10 w-72 h-72 bg-purple-500 rounded-full mix-blend-multiply filter blur-2xl opacity-20 animate-blob" />
        <div className="absolute top-10 right-10 w-72 h-72 bg-blue-500 rounded-full mix-blend-multiply filter blur-2xl opacity-20 animate-blob animation-delay-2000" />
      </div>

      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="z-10 w-full max-w-md text-center space-y-6"
      >
        <div className="glass rounded-3xl p-8 border border-white/10 relative overflow-hidden space-y-6">
          <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500" />

          <div className="inline-flex p-4 bg-green-500/10 text-green-400 rounded-full">
            <CheckCircle2 size={40} />
          </div>

          <div className="space-y-2">
            <h1 className="text-2xl font-bold text-white">Email Verification</h1>
            <p className="text-sm text-muted-foreground">Your account has been successfully verified! You can now access all personalized search resources.</p>
          </div>

          <button 
            onClick={() => navigate('/login')}
            className="w-full py-3 bg-primary text-primary-foreground rounded-xl font-semibold hover:bg-primary/95 transition-all text-sm"
          >
            Go to Login
          </button>
        </div>
      </motion.div>
    </div>
  );
}
