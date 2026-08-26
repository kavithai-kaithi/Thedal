import { useNavigate } from 'react-router-dom';
import { ArrowLeft, RefreshCw } from 'lucide-react';

export default function NotFound() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-background text-foreground flex flex-col items-center justify-center space-y-6 px-6 text-center">
      <h1 className="text-9xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400">
        404
      </h1>
      <div className="space-y-2">
        <h3 className="text-2xl font-bold text-white">Page Not Found</h3>
        <p className="text-sm text-muted-foreground max-w-sm">The resource you are looking for has been relocated or doesn't exist.</p>
      </div>

      <div className="flex gap-4">
        <button 
          onClick={() => navigate('/')}
          className="flex items-center gap-2 px-5 py-3 rounded-xl bg-primary text-primary-foreground font-semibold hover:bg-primary/95 transition-all text-sm shadow-lg shadow-primary/25"
        >
          <ArrowLeft size={16} /> Home
        </button>
        <button 
          onClick={() => window.location.reload()}
          className="flex items-center gap-2 px-5 py-3 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 text-gray-300 font-semibold transition-all text-sm"
        >
          <RefreshCw size={16} /> Reload
        </button>
      </div>
    </div>
  );
}
