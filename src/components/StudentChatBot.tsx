import { useState, useRef, useEffect } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { motion, AnimatePresence } from 'motion/react';
import { X, Send, Sparkles, Compass, MessageSquareCode } from 'lucide-react';
import { getChatbotResponse, type ChatMessage } from '../lib/gemini';
import { useCollegeStore } from '../lib/store';

const SUGGESTIONS = [
  { label: "Go to Map Dashboard 🗺️", text: "Take me to the map dashboard" },
  { label: "Search TCE college 🏛️", text: "Find TCE college on the map" },
  { label: "Where is my Profile? 👤", text: "Show me my profile page" },
  { label: "How to Login? 🔑", text: "Where can I log in?" },
  { label: "Career Guidance 🎓", text: "Can you give me some career advice for choosing engineering?" }
];

export default function StudentChatBot() {
  const [isOpen, setIsOpen] = useState(false);
  const [showTooltip, setShowTooltip] = useState(false);
  const [tooltipDismissed, setTooltipDismissed] = useState(false);
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      role: 'model',
      content: "Hello! I am Thiravi, your AI Counselor. Ask me any academic doubts or ask me to navigate you around (e.g. 'go to map dashboard', 'search Mepco college', 'go to profile'). How can I help you today?"
    }
  ]);
  const [inputValue, setInputValue] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const chatBodyRef = useRef<HTMLDivElement>(null);
  
  const navigate = useNavigate();
  const location = useLocation();
  const triggerSearch = useCollegeStore(state => state.triggerSearch);

  // Automatically show tooltip on initial load after 3 seconds (unless dismissed)
  useEffect(() => {
    if (tooltipDismissed) return;
    const timer = setTimeout(() => {
      if (!isOpen && !tooltipDismissed) setShowTooltip(true);
    }, 3000);
    return () => clearTimeout(timer);
  }, [isOpen, tooltipDismissed]);

  // Scroll to bottom of chat container locally (no window scrolling)
  useEffect(() => {
    if (chatBodyRef.current) {
      chatBodyRef.current.scrollTo({
        top: chatBodyRef.current.scrollHeight,
        behavior: 'smooth'
      });
    }
  }, [messages, isLoading]);

  const handleSendMessage = async (textToSend: string) => {
    if (!textToSend.trim() || isLoading) return;

    const userMsg: ChatMessage = { role: 'user', content: textToSend };
    setMessages(prev => [...prev, userMsg]);
    setInputValue('');
    setIsLoading(true);
    setShowTooltip(false);

    try {
      const response = await getChatbotResponse(
        textToSend,
        messages,
        location.pathname
      );

      setMessages(prev => [...prev, { role: 'model', content: response.reply }]);

      // Perform navigation if requested
      if (response.navigate) {
        setTimeout(() => {
          navigate(response.navigate!);
        }, 1200);
      }

      // Trigger map search if college search parameter is detected
      if (response.searchCollege) {
        setTimeout(() => {
          triggerSearch(response.searchCollege!);
        }, 1500);
      }

    } catch (error) {
      console.error("Failed to get chatbot response:", error);
      setMessages(prev => [
        ...prev,
        { role: 'model', content: "I'm sorry, I encountered an issue. Let's try navigating to the Dashboard!" }
      ]);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="fixed bottom-6 right-20 z-50 font-sans">
      <AnimatePresence>
        {/* Floating Bubble Button */}
        {!isOpen && (
          <div className="relative flex items-center justify-end">
            {/* Tooltip */}
            <AnimatePresence>
              {showTooltip && (
                <motion.div
                  initial={{ opacity: 0, x: 20, scale: 0.8 }}
                  animate={{ opacity: 1, x: 0, scale: 1 }}
                  exit={{ opacity: 0, x: 20, scale: 0.8 }}
                  onClick={() => {
                    setIsOpen(true);
                    setShowTooltip(false);
                  }}
                  className="absolute right-20 bg-slate-900/90 text-white text-xs px-4 py-2.5 rounded-xl border border-purple-500/30 backdrop-blur-md shadow-lg whitespace-nowrap cursor-pointer hover:border-purple-500 transition-colors flex items-center gap-1.5"
                >
                  <Sparkles size={12} className="text-yellow-400 animate-pulse" />
                  <span>Need help? Ask Thiravi!</span>
                  <button
                    type="button"
                    aria-label="Close help message"
                    onClick={(e) => {
                      e.stopPropagation();
                      e.preventDefault();
                      setShowTooltip(false);
                      setTooltipDismissed(true);
                    }}
                    className="ml-1 p-0.5 rounded-full text-white/50 hover:text-white hover:bg-white/10 transition-colors"
                  >
                    <X size={13} />
                  </button>
                </motion.div>
              )}
            </AnimatePresence>

            <motion.button
              initial={{ scale: 0, rotate: -45 }}
              animate={{ scale: 1, rotate: 0 }}
              exit={{ scale: 0, rotate: 45 }}
              whileHover={{ scale: 1.08 }}
              whileTap={{ scale: 0.95 }}
              onMouseEnter={() => {
                if (!tooltipDismissed) setShowTooltip(true);
              }}
              onClick={() => {
                setIsOpen(true);
                setShowTooltip(false);
              }}
              className="w-16 h-16 rounded-full bg-gradient-to-tr from-blue-600 via-indigo-600 to-purple-600 text-white flex items-center justify-center shadow-[0_8px_30px_rgba(99,102,241,0.4)] border border-white/20 relative group overflow-hidden"
            >
              {/* Outer gradient rotate effect */}
              <div className="absolute inset-0 bg-gradient-to-r from-pink-500 via-purple-500 to-blue-500 opacity-0 group-hover:opacity-20 transition-opacity duration-500" />
              <img src="/thiravi-logo.jpg" alt="Thiravi" className="w-full h-full object-cover rounded-full z-10 group-hover:scale-105 transition-transform duration-300" />
              <span className="absolute bottom-1 right-1 flex h-3.5 w-3.5 z-20">
                <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>
                <span className="relative inline-flex rounded-full h-3.5 w-3.5 bg-emerald-500"></span>
              </span>
            </motion.button>
          </div>
        )}

        {/* Chat Window Panel */}
        {isOpen && (
          <motion.div
            initial={{ opacity: 0, y: 80, scale: 0.9 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 80, scale: 0.9 }}
            transition={{ type: 'spring', damping: 22, stiffness: 200 }}
            className="w-[92vw] sm:w-[440px] rounded-3xl border border-white/15 bg-slate-950/85 backdrop-blur-2xl shadow-[0_20px_50px_rgba(0,0,0,0.5),0_0_40px_rgba(139,92,246,0.15)] flex flex-col overflow-hidden relative"
            style={{ height: '600px', maxHeight: 'calc(100dvh - 100px)' }}
          >
            {/* Visual background ambient flows */}
            <div className="absolute top-[-10%] left-[-10%] w-[50%] h-[50%] bg-purple-500/10 rounded-full blur-[80px] pointer-events-none" />
            <div className="absolute bottom-[-10%] right-[-10%] w-[50%] h-[50%] bg-blue-500/10 rounded-full blur-[80px] pointer-events-none" />

            {/* Header */}
            <div className="z-10 px-6 py-5 bg-slate-900/50 border-b border-white/10 flex items-center justify-between flex-shrink-0">
              <div className="flex items-center gap-3">
                <div className="w-11 h-11 rounded-2xl overflow-hidden relative shadow-lg shadow-purple-500/20 flex-shrink-0">
                  <img src="/thiravi-logo.jpg" alt="Thiravi" className="w-full h-full object-cover" />
                  <span className="absolute -bottom-1 -right-1 w-3.5 h-3.5 rounded-full bg-emerald-500 border-2 border-slate-950" />
                </div>
                <div>
                  <h3 className="font-bold text-base text-white flex items-center gap-1.5 bg-clip-text text-transparent bg-gradient-to-r from-white via-slate-100 to-purple-300">
                    Thiravi AI Counselor <Sparkles size={14} className="text-yellow-400 animate-spin-slow" />
                  </h3>
                  <div className="flex items-center gap-1.5">
                    <span className="text-[10px] uppercase font-bold tracking-wider text-emerald-400 bg-emerald-500/10 px-1.5 py-0.5 rounded">Active</span>
                    <span className="text-xs text-white/40">Doubts & Navigation Helper</span>
                  </div>
                </div>
              </div>
              <div className="flex items-center gap-2">
                {messages.length > 1 && (
                  <button 
                    onClick={() => {
                      setMessages([
                        {
                          role: 'model',
                          content: "Hello! I am Thiravi, your AI Counselor. Ask me any academic doubts or ask me to navigate you around (e.g. 'go to map dashboard', 'search Mepco college', 'go to profile'). How can I help you today?"
                        }
                      ]);
                    }}
                    className="px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-red-500/10 hover:bg-red-500/20 text-red-400 border border-red-500/20 transition-all active:scale-95"
                    title="Clear Conversation"
                  >
                    Clear Chat
                  </button>
                )}
                <button 
                  onClick={() => setIsOpen(false)}
                  className="p-2 rounded-xl hover:bg-white/10 text-white/50 hover:text-white transition-colors"
                >
                  <X size={20} />
                </button>
              </div>
            </div>

            {/* Messages Body */}
            <div ref={chatBodyRef} className="z-10 flex-1 overflow-y-auto p-5 space-y-4 scrollbar-thin scrollbar-thumb-white/10 touch-auto pointer-events-auto">
              {messages.map((msg, idx) => (
                <motion.div
                  key={idx}
                  initial={{ opacity: 0, y: 12, scale: 0.95 }}
                  animate={{ opacity: 1, y: 0, scale: 1 }}
                  transition={{ duration: 0.3 }}
                  className={`flex gap-3 max-w-[85%] ${msg.role === 'user' ? 'ml-auto flex-row-reverse' : ''}`}
                >
                  {msg.role !== 'user' && (
                    <div className="w-8 h-8 rounded-xl overflow-hidden border border-purple-500/20 flex-shrink-0">
                      <img src="/thiravi-logo.jpg" alt="Thiravi" className="w-full h-full object-cover" />
                    </div>
                  )}
                  <div
                    className={`rounded-2xl px-4 py-3 text-sm leading-relaxed shadow-sm ${
                      msg.role === 'user'
                        ? 'bg-gradient-to-r from-blue-600 to-indigo-600 text-white font-medium rounded-tr-none shadow-indigo-500/10'
                        : 'bg-white/5 border border-white/10 text-white/90 rounded-tl-none hover:bg-white/10 hover:border-white/15 transition-all duration-300'
                    }`}
                  >
                    {msg.content}
                  </div>
                </motion.div>
              ))}

              {isLoading && (
                <div className="flex gap-3 max-w-[85%]">
                  <div className="w-8 h-8 rounded-xl overflow-hidden border border-purple-500/20 flex-shrink-0">
                    <img src="/thiravi-logo.jpg" alt="Thiravi" className="w-full h-full object-cover" />
                  </div>
                  <div className="bg-white/5 border border-white/10 rounded-2xl rounded-tl-none px-4 py-3 flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-purple-400/80 animate-bounce" style={{ animationDelay: '0ms' }} />
                    <span className="w-2 h-2 rounded-full bg-purple-400/80 animate-bounce" style={{ animationDelay: '150ms' }} />
                    <span className="w-2 h-2 rounded-full bg-purple-400/80 animate-bounce" style={{ animationDelay: '300ms' }} />
                  </div>
                </div>
              )}
              {/* End of messages padding */}
            </div>

            {/* Suggestions Panel */}
            <div className="z-10 px-5 py-3.5 border-t border-white/5 bg-slate-950/90 flex flex-col gap-2 flex-shrink-0">
              <span className="text-[10px] font-bold text-white/40 uppercase tracking-wider flex items-center gap-1">
                <MessageSquareCode size={10} /> Quick Directions
              </span>
              <div className="flex gap-2 overflow-x-auto whitespace-nowrap scrollbar-none py-1 scroll-smooth">
                {SUGGESTIONS.map((sug, idx) => (
                  <button
                    key={idx}
                    onClick={() => handleSendMessage(sug.text)}
                    className="px-3.5 py-2 rounded-xl bg-white/5 hover:bg-purple-500/10 border border-white/10 hover:border-purple-500/40 text-xs text-white/80 hover:text-white transition-all duration-300 flex items-center gap-2 hover:scale-[1.03] active:scale-95 shadow-sm"
                  >
                    <Compass size={13} className="text-blue-400" />
                    {sug.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Input Form Footer */}
            <form
              onSubmit={(e) => {
                e.preventDefault();
                handleSendMessage(inputValue);
              }}
              className="z-10 p-4 border-t border-white/10 bg-slate-900/40 flex items-center gap-2.5 flex-shrink-0"
            >
              <input
                type="text"
                placeholder="Ask counseling doubts or navigate pages..."
                value={inputValue}
                onChange={(e) => setInputValue(e.target.value)}
                disabled={isLoading}
                className="flex-1 bg-white/5 hover:bg-white/10 border border-white/10 rounded-xl py-3 px-4 text-sm text-white placeholder-white/35 focus:outline-none focus:ring-2 focus:ring-purple-500/40 transition-all disabled:opacity-50"
              />
              <button
                type="submit"
                disabled={!inputValue.trim() || isLoading}
                className="w-12 h-12 rounded-xl bg-gradient-to-tr from-blue-600 to-purple-600 text-white flex items-center justify-center hover:opacity-90 active:scale-95 transition-all disabled:opacity-50 disabled:pointer-events-none shadow-lg shadow-purple-500/10"
              >
                <Send size={18} />
              </button>
            </form>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
