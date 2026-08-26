import { useState, useRef, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Send, Bot, Loader2 } from 'lucide-react';
import { getChatbotResponse, type ChatMessage } from '../lib/gemini';

export default function Chat() {
  const navigate = useNavigate();
  const [messages, setMessages] = useState<ChatMessage[]>([
    { role: 'model', content: 'Hello! I am Thiravi, your premium AI Counselor. Ask me anything about engineering colleges in Tamil Nadu, courses, placement statistics, or maps navigation.' }
  ]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const scrollRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    scrollRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, loading]);

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!input.trim() || loading) return;

    const userMsg: ChatMessage = { role: 'user', content: input };
    setMessages(prev => [...prev, userMsg]);
    const text = input;
    setInput('');
    setLoading(true);

    try {
      const res = await getChatbotResponse(text, messages, '/chat');
      setMessages(prev => [...prev, { role: 'model', content: res.reply }]);
      
      if (res.navigate) {
        setTimeout(() => navigate(res.navigate!), 1500);
      }
    } catch (err: any) {
      console.error("Chatbot connection failed:", err);
      setMessages(prev => [...prev, { role: 'model', content: "Sorry, I had trouble connecting. Let's head to the dashboard." }]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-background text-foreground flex flex-col justify-between h-screen w-full">
      {/* Top Bar */}
      <header className="px-6 py-4 glass border-b border-white/10 flex items-center justify-between shrink-0">
        <button 
          onClick={() => navigate(-1)}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-all text-sm font-semibold text-gray-300"
        >
          <ArrowLeft size={16} /> Back
        </button>
        <div className="flex items-center gap-2">
          <img src="/thiravi-logo.jpg" alt="Thiravi" className="w-6 h-6 object-cover rounded-full border border-primary/30" />
          <span className="font-bold text-white text-lg">AI Counselor Chat</span>
        </div>
        <div className="w-12"></div>
      </header>

      {/* Messages */}
      <div className="flex-1 overflow-y-auto p-6 space-y-4 max-w-4xl mx-auto w-full">
        {messages.map((m, idx) => (
          <div key={idx} className={`flex ${m.role === 'user' ? 'justify-end' : 'justify-start'}`}>
            <div className={`max-w-[75%] rounded-3xl p-4 text-sm leading-relaxed ${
              m.role === 'user'
                ? 'bg-primary text-primary-foreground font-medium rounded-tr-none'
                : 'glass text-gray-200 border border-white/10 rounded-tl-none'
            }`}>
              {m.content}
            </div>
          </div>
        ))}

        {loading && (
          <div className="flex justify-start">
            <div className="glass border border-white/10 rounded-3xl rounded-tl-none p-4 text-sm text-primary flex items-center gap-2">
              <Loader2 className="animate-spin" size={16} />
              <span>Thinking...</span>
            </div>
          </div>
        )}
        <div ref={scrollRef} />
      </div>

      {/* Input bar */}
      <div className="p-6 border-t border-white/10 bg-background shrink-0">
        <form onSubmit={handleSend} className="max-w-4xl mx-auto flex gap-3 relative">
          <input 
            type="text"
            placeholder="Ask Thiravi anything..."
            value={input}
            onChange={(e) => setInput(e.target.value)}
            disabled={loading}
            className="flex-1 bg-black/40 border border-white/10 rounded-full py-4 pl-6 pr-12 text-sm focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30"
          />
          <button 
            type="submit"
            disabled={loading || !input.trim()}
            className="absolute right-2 top-1/2 -translate-y-1/2 p-2.5 rounded-full bg-primary text-primary-foreground hover:bg-primary/95 transition-all disabled:opacity-50"
          >
            <Send size={18} />
          </button>
        </form>
      </div>
    </div>
  );
}
