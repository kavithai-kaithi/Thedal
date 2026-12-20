import { Link, useNavigate } from 'react-router-dom';
import { ArrowLeft, Shield, Mail, Lock, Database, Globe, UserCheck } from 'lucide-react';
import { motion } from 'motion/react';

export default function PrivacyPolicy() {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen relative overflow-hidden bg-background text-foreground py-12 px-4 sm:px-6">
      {/* Background Ambient Glow */}
      <div className="absolute inset-0 z-0 pointer-events-none">
        <div className="absolute top-10 -left-10 w-80 h-80 bg-blue-600/15 rounded-full blur-3xl animate-blob" />
        <div className="absolute bottom-10 -right-10 w-80 h-80 bg-purple-600/15 rounded-full blur-3xl animate-blob animation-delay-2000" />
      </div>

      <div className="max-w-4xl mx-auto relative z-10 space-y-8">
        {/* Top Bar */}
        <div className="flex items-center justify-between gap-4">
          <button
            onClick={() => navigate(-1)}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 hover:bg-white/10 transition-colors text-sm font-medium text-gray-300 hover:text-white"
          >
            <ArrowLeft size={16} /> Back
          </button>
          <Link
            to="/terms"
            className="text-xs font-semibold text-primary hover:underline"
          >
            View Terms of Service →
          </Link>
        </div>

        {/* Main Card */}
        <motion.div
          initial={{ opacity: 0, y: 16 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.5 }}
          className="glass rounded-3xl p-6 sm:p-10 border border-white/10 shadow-2xl relative overflow-hidden space-y-8"
        >
          <div className="absolute top-0 left-0 w-full h-1.5 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500" />

          <div className="space-y-3 border-b border-white/10 pb-6">
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-blue-500/10 border border-blue-500/20 text-blue-400 text-xs font-semibold">
              <Shield size={14} /> Legal & Privacy
            </div>
            <h1 className="text-3xl sm:text-4xl font-extrabold bg-clip-text text-transparent bg-gradient-to-r from-white via-blue-200 to-purple-300">
              Privacy Policy
            </h1>
            <p className="text-sm text-muted-foreground">
              Effective Date: December 20, 2026 &nbsp;|&nbsp; Application: <strong className="text-white">Thedal</strong>
            </p>
          </div>

          <section className="space-y-3 text-sm sm:text-base text-gray-300 leading-relaxed">
            <p>
              Welcome to <strong className="text-white">Thedal</strong>, an AI-powered college finder designed to help students explore, compare, and locate colleges across Tamil Nadu. Your privacy is important to us. This Privacy Policy explains what information we collect, how we use it, and how we protect it.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <UserCheck size={18} className="text-blue-400" /> 1. Information We Collect
            </h2>
            <ul className="list-disc pl-6 space-y-2 text-sm text-gray-300 leading-relaxed">
              <li>
                <strong className="text-white">Account & Google Sign-In Information:</strong> When you create an account or sign in with Google, we receive your email address, display name, and profile picture (if provided by Google).
              </li>
              <li>
                <strong className="text-white">Student Profile Details:</strong> Optional information you choose to save in your profile, such as phone number, date of birth, gender, city, educational background, percentage/CGPA, preferred course, preferred location, fee budget, and bio.
              </li>
              <li>
                <strong className="text-white">App Activity:</strong> Colleges you bookmark as favorites and your recent college search history so you can access them across sessions.
              </li>
              <li>
                <strong className="text-white">Location (Optional):</strong> If you grant browser location permission on the home page, we use your coordinates solely to display nearby colleges.
              </li>
            </ul>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <Database size={18} className="text-purple-400" /> 2. How We Use Your Information
            </h2>
            <ul className="list-disc pl-6 space-y-2 text-sm text-gray-300 leading-relaxed">
              <li>To authenticate you securely and maintain your login session.</li>
              <li>To save and personalize your student profile, favorites, and search history.</li>
              <li>To provide relevant college discovery, comparison, and map navigation features.</li>
              <li>To respond to questions you ask the Thiravi AI Counselor chatbot.</li>
              <li>We do <strong className="text-white">not</strong> sell, rent, or trade your personal information to third parties for advertising.</li>
            </ul>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <Globe size={18} className="text-pink-400" /> 3. Third-Party Services
            </h2>
            <p className="text-sm text-gray-300 leading-relaxed">
              Thedal integrates with trusted third-party services to provide core functionality:
            </p>
            <ul className="list-disc pl-6 space-y-2 text-sm text-gray-300 leading-relaxed">
              <li><strong className="text-white">Google Identity Services:</strong> Used for optional Sign in with Google authentication.</li>
              <li><strong className="text-white">Google Maps:</strong> Used to display interactive college maps, markers, and directions.</li>
              <li><strong className="text-white">Google Gemini AI:</strong> Used to process messages you send to the Thiravi AI Counselor chatbot.</li>
              <li><strong className="text-white">OpenStreetMap Nominatim:</strong> Used for geocoding college location searches when needed.</li>
            </ul>
            <p className="text-sm text-gray-300 leading-relaxed">
              Use of these services is also governed by their respective privacy policies.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <Lock size={18} className="text-emerald-400" /> 4. Data Security & Storage
            </h2>
            <p className="text-sm text-gray-300 leading-relaxed">
              Passwords are stored using salted cryptographic hashing — never in plain text. Session tokens are securely hashed and expire automatically. Some convenience data (such as theme preference and cached search history) is also stored in your browser&apos;s local storage and can be cleared anytime from your browser settings.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white">5. Your Rights & Choices</h2>
            <ul className="list-disc pl-6 space-y-2 text-sm text-gray-300 leading-relaxed">
              <li>You can view and update your personal details anytime on your Profile page.</li>
              <li>You can remove saved favorites and clear your search history directly within the app.</li>
              <li>You may request deletion of your account and associated data by contacting us at the email below.</li>
            </ul>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold text-white">6. Changes to This Policy</h2>
            <p className="text-sm text-gray-300 leading-relaxed">
              We may update this Privacy Policy from time to time as new features are added to Thedal. Updates will be reflected on this page with an updated effective date.
            </p>
          </section>

          <section className="rounded-2xl bg-white/5 border border-white/10 p-5 space-y-2">
            <h2 className="text-lg font-bold text-white flex items-center gap-2">
              <Mail size={18} className="text-blue-400" /> 7. Contact Us
            </h2>
            <p className="text-sm text-gray-300">
              If you have any questions about this Privacy Policy or wish to request data deletion, please contact:
            </p>
            <p className="text-sm font-semibold text-primary">
              <a href="mailto:kavithaikaithi@gmail.com" className="hover:underline">
                kavithaikaithi@gmail.com
              </a>
            </p>
          </section>
        </motion.div>

        <footer className="text-center text-xs text-muted-foreground/60 pb-4 flex items-center justify-center gap-4">
          <span>© 2026 Thedal</span>
          <Link to="/" className="hover:text-white transition-colors">Home</Link>
          <Link to="/terms" className="hover:text-white transition-colors">Terms of Service</Link>
        </footer>
      </div>
    </div>
  );
}
