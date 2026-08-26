import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Settings as SettingsIcon, Shield, Bell, Moon, Sun } from 'lucide-react';
import { useCollegeStore } from '../lib/store';

export default function Settings() {
  const navigate = useNavigate();
  const { theme, toggleTheme } = useCollegeStore();

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-3xl mx-auto space-y-8">
        <div className="flex items-center justify-between border-b border-white/5 pb-6">
          <button 
            onClick={() => navigate(-1)}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
          >
            <ArrowLeft size={16} /> Back
          </button>
          <h1 className="text-3xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 via-purple-400 to-pink-400 flex items-center gap-2">
            <SettingsIcon size={28} /> Settings
          </h1>
          <div className="w-12"></div>
        </div>

        <div className="glass rounded-3xl p-6 border border-white/10 space-y-6">
          <div className="flex items-center justify-between p-4 bg-white/5 rounded-2xl">
            <div className="space-y-1">
              <h3 className="text-sm font-bold text-white flex items-center gap-2">
                {theme === 'dark' ? <Moon size={18} className="text-purple-400" /> : <Sun size={18} className="text-amber-400" />}
                Theme Options
              </h3>
              <p className="text-xs text-muted-foreground">Toggle between Light and Dark interface modes.</p>
            </div>
            <button 
              onClick={toggleTheme}
              className="px-4 py-2 bg-primary text-primary-foreground font-semibold rounded-xl text-xs hover:bg-primary/95 transition-all"
            >
              Toggle Mode
            </button>
          </div>

          <div className="flex items-center justify-between p-4 bg-white/5 rounded-2xl">
            <div className="space-y-1">
              <h3 className="text-sm font-bold text-white flex items-center gap-2">
                <Bell size={18} className="text-blue-400" /> Notifications
              </h3>
              <p className="text-xs text-muted-foreground">Receive regular alerts about admission cutoffs and matching updates.</p>
            </div>
            <span className="text-xs text-green-400 font-semibold bg-green-500/10 px-2 py-0.5 rounded-full border border-green-500/20">
              Enabled
            </span>
          </div>

          <div className="flex items-center justify-between p-4 bg-white/5 rounded-2xl">
            <div className="space-y-1">
              <h3 className="text-sm font-bold text-white flex items-center gap-2">
                <Shield size={18} className="text-pink-400" /> Privacy & Security
              </h3>
              <p className="text-xs text-muted-foreground">Control data tracking settings and secure your authentication logs.</p>
            </div>
            <button className="px-4 py-2 bg-white/5 hover:bg-white/10 border border-white/10 rounded-xl text-xs font-semibold text-gray-300 transition-all">
              Manage Security
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
