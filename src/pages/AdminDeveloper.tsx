import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Save, Loader2, Camera, User, Link as LinkIcon, MessageCircle } from 'lucide-react';
import { supabase } from '../lib/supabase';

export default function AdminDeveloper() {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [fetching, setFetching] = useState(true);
  const [saveSuccess, setSaveSuccess] = useState(false);
  
  const [name, setName] = useState('');
  const [bio, setBio] = useState('');
  const [whatsapp, setWhatsapp] = useState('');
  const [github, setGithub] = useState('');
  const [linkedin, setLinkedin] = useState('');
  const [avatar, setAvatar] = useState('');

  useEffect(() => {
    async function fetchDeveloperData() {
      if (import.meta.env.VITE_SUPABASE_URL) {
        try {
          const { data } = await supabase
            .from('developer_profiles')
            .select('*')
            .limit(1)
            .single();

          if (data) {
            setName(data.name || '');
            setBio(data.bio || '');
            setWhatsapp(data.whatsapp_number || '');
            setGithub(data.github_url || '');
            setLinkedin(data.linkedin_url || '');
            setAvatar(data.photo_url || '');
          }
        } catch (err) {
          console.error("Failed to fetch developer details:", err);
        }
      } else {
        // Fallback for mock mode
        const mockDev = localStorage.getItem('mock_developer_profile');
        if (mockDev) {
          const parsed = JSON.parse(mockDev);
          setName(parsed.name || '');
          setBio(parsed.bio || '');
          setWhatsapp(parsed.whatsapp_number || '');
          setGithub(parsed.github_url || '');
          setLinkedin(parsed.linkedin_url || '');
          setAvatar(parsed.photo_url || '');
        }
      }
      setFetching(false);
    }
    fetchDeveloperData();
  }, []);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        const img = new Image();
        img.onload = () => {
          const canvas = document.createElement('canvas');
          const MAX_WIDTH = 400;
          const MAX_HEIGHT = 400;
          let width = img.width;
          let height = img.height;

          if (width > height) {
            if (width > MAX_WIDTH) {
              height *= MAX_WIDTH / width;
              width = MAX_WIDTH;
            }
          } else {
            if (height > MAX_HEIGHT) {
              width *= MAX_HEIGHT / height;
              height = MAX_HEIGHT;
            }
          }
          
          canvas.width = width;
          canvas.height = height;
          const ctx = canvas.getContext('2d');
          ctx?.drawImage(img, 0, 0, width, height);
          
          const compressedBase64 = canvas.toDataURL('image/jpeg', 0.7);
          setAvatar(compressedBase64);
        };
        img.src = reader.result as string;
      };
      reader.readAsDataURL(file);
    }
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setSaveSuccess(false);

    const devData = {
      name,
      bio,
      whatsapp_number: whatsapp,
      github_url: github,
      linkedin_url: linkedin,
      photo_url: avatar
    };

    if (import.meta.env.VITE_SUPABASE_URL) {
      try {
        // Always updating the seeded ID: 00000000-0000-0000-0000-000000000001
        const { error } = await supabase
          .from('developer_profiles')
          .update(devData)
          .eq('id', '00000000-0000-0000-0000-000000000001');

        if (error) throw error;
        
        localStorage.setItem('mock_developer_profile', JSON.stringify(devData));
        setSaveSuccess(true);
      } catch (err) {
        console.error("Failed to save developer details:", err);
        alert("Failed to save details to database.");
      }
    } else {
      localStorage.setItem('mock_developer_profile', JSON.stringify(devData));
      setSaveSuccess(true);
    }
    
    setLoading(false);
    setTimeout(() => setSaveSuccess(false), 3000);
  };

  if (fetching) {
    return (
      <div className="min-h-screen bg-background flex items-center justify-center">
        <Loader2 className="animate-spin text-primary" size={32} />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background text-foreground py-10 px-6">
      <div className="max-w-3xl mx-auto space-y-8 relative z-10">
        
        {/* Header */}
        <div className="flex items-center justify-between border-b border-white/10 pb-6">
          <button 
            onClick={() => navigate('/admin')}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold"
          >
            <ArrowLeft size={16} /> Back to Admin
          </button>
          <h1 className="text-2xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-blue-400 to-purple-400">
            Developer Settings
          </h1>
        </div>

        <form onSubmit={handleSave} className="space-y-6">
          {/* Photo Upload */}
          <div className="glass rounded-2xl p-6 border border-white/10 flex flex-col items-center justify-center">
            <div className="relative group mb-4">
              <div className="absolute -inset-1 bg-gradient-to-r from-blue-500 to-purple-500 rounded-full blur opacity-40 group-hover:opacity-75 transition duration-500"></div>
              {avatar ? (
                <img 
                  src={avatar} 
                  alt="Developer" 
                  className="relative w-32 h-32 rounded-full object-cover border-4 border-background bg-background"
                />
              ) : (
                <div className="relative w-32 h-32 rounded-full border-4 border-background bg-background/50 flex flex-col items-center justify-center text-muted-foreground">
                  <User size={32} className="mb-2" />
                </div>
              )}
              <label className="absolute bottom-0 right-0 p-2 bg-primary text-primary-foreground rounded-full cursor-pointer hover:bg-primary/90 transition-colors shadow-lg">
                <Camera size={16} />
                <input 
                  type="file" 
                  accept="image/*" 
                  className="hidden" 
                  onChange={handleFileChange} 
                />
              </label>
            </div>
            <p className="text-xs text-muted-foreground text-center">
              Upload a clear, professional photo. (Max recommended: 400x400)
            </p>
          </div>

          <div className="glass rounded-2xl p-6 border border-white/10 space-y-5">
            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground flex items-center gap-2">
                <User size={16} /> Full Name
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm"
                placeholder="Developer Name"
                required
              />
            </div>

            <div>
              <label className="block text-sm font-medium mb-1.5 text-muted-foreground">
                Biography / Description
              </label>
              <textarea
                value={bio}
                onChange={(e) => setBio(e.target.value)}
                rows={4}
                className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm resize-none"
                placeholder="Write an attractive biography..."
                required
              />
            </div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
              <div>
                <label className="block text-sm font-medium mb-1.5 text-muted-foreground flex items-center gap-2">
                  <MessageCircle size={16} /> WhatsApp Number
                </label>
                <input
                  type="text"
                  value={whatsapp}
                  onChange={(e) => setWhatsapp(e.target.value)}
                  className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm"
                  placeholder="+91 98765 43210"
                />
              </div>
              
              <div>
                <label className="block text-sm font-medium mb-1.5 text-muted-foreground flex items-center gap-2">
                  <LinkIcon size={16} /> GitHub URL
                </label>
                <input
                  type="url"
                  value={github}
                  onChange={(e) => setGithub(e.target.value)}
                  className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm"
                  placeholder="https://github.com/..."
                />
              </div>

              <div>
                <label className="block text-sm font-medium mb-1.5 text-muted-foreground flex items-center gap-2">
                  <LinkIcon size={16} /> LinkedIn URL
                </label>
                <input
                  type="url"
                  value={linkedin}
                  onChange={(e) => setLinkedin(e.target.value)}
                  className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm"
                  placeholder="https://linkedin.com/in/..."
                />
              </div>
            </div>
          </div>

          <div className="flex justify-end pt-4">
            <button
              type="submit"
              disabled={loading}
              className={`px-8 py-3 rounded-xl font-semibold flex items-center gap-2 transition-all ${
                saveSuccess 
                  ? 'bg-green-500/20 text-green-400 border border-green-500/50' 
                  : 'bg-primary text-primary-foreground hover:bg-primary/90 hover:scale-105 active:scale-95'
              }`}
            >
              {loading ? (
                <Loader2 className="animate-spin" size={18} />
              ) : saveSuccess ? (
                <>Saved Successfully!</>
              ) : (
                <><Save size={18} /> Save Settings</>
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
