import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useCollegeStore } from '../lib/store';
import type { College } from '../lib/store';
import { GraduationCap, ArrowLeft, Plus, Edit2, Trash2, RotateCcw, AlertTriangle, Save, CheckCircle2, Users, Mail, Code2 } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';
import { supabase } from '../lib/supabase';

export default function Admin() {
  const navigate = useNavigate();
  const { colleges, addCollege, updateCollege, deleteCollege, resetColleges } = useCollegeStore();

  // Form states
  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [lat, setLat] = useState('');
  const [lng, setLng] = useState('');
  const [type, setType] = useState('Engineering');

  // Editing state
  const [editingId, setEditingId] = useState<string | null>(null);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  // Tab states
  const [activeTab, setActiveTab] = useState<'colleges' | 'students'>('colleges');
  const [students, setStudents] = useState<any[]>([]);

  const showToast = (msg: string) => {
    setToastMessage(msg);
    setTimeout(() => setToastMessage(null), 3000);
  };

  useEffect(() => {
    const fetchStudents = async () => {
      let list: any[] = [];
      
      // Load Supabase profiles
      try {
        if (import.meta.env.VITE_SUPABASE_URL) {
          const { data } = await supabase.from('student_profiles').select('*');
          if (data) list = [...data];
        }
      } catch (err) {
        console.warn("Failed to load student profiles from Supabase:", err);
      }

      // Load mock registered students from localStorage
      const mockRegisteredStr = localStorage.getItem('mock_registered_students');
      if (mockRegisteredStr) {
        try {
          const parsedList = JSON.parse(mockRegisteredStr);
          parsedList.forEach((s: any) => {
            if (!list.some(el => el.email === s.email)) {
              list.push(s);
            }
          });
        } catch (e) {}
      }

      // Check localStorage mock session
      const mockUser = localStorage.getItem('mock_user_session');
      if (mockUser) {
        const parsed = JSON.parse(mockUser);
        if (parsed.email && !list.some(s => s.email === parsed.email)) {
          list.push({
            id: 'mock-session-id',
            first_name: parsed.firstName || 'Bala',
            last_name: parsed.lastName || 'Subbramanian',
            email: parsed.email,
            phone: parsed.phone || '9876543210',
            city: parsed.city || 'Chennai',
            current_education: parsed.currentEducation || '12th Standard',
            preferred_course: parsed.preferredCourse || 'B.E. Computer Science'
          });
        }
      }

      // Default mock student if list is empty
      if (list.length === 0) {
        list.push({
          id: 'default-student-id',
          first_name: 'Bala',
          last_name: 'Subbramanian',
          email: 'student@example.com',
          phone: '9876543210',
          city: 'Chennai',
          current_education: '12th Standard',
          preferred_course: 'B.E. Computer Science'
        });
      }

      setStudents(list);
    };

    if (activeTab === 'students') {
      fetchStudents();
    }
  }, [activeTab]);

  const handleDeleteStudent = async (id: string, email: string) => {
    if (window.confirm(`Are you sure you want to remove student profile for ${email}?`)) {
      // Remove from mock list if present
      const mockRegisteredStr = localStorage.getItem('mock_registered_students');
      if (mockRegisteredStr) {
        try {
          const parsedList = JSON.parse(mockRegisteredStr);
          const filtered = parsedList.filter((s: any) => s.id !== id && s.email !== email);
          localStorage.setItem('mock_registered_students', JSON.stringify(filtered));
        } catch (e) {}
      }

      if (id === 'mock-session-id' || id === 'default-student-id') {
        localStorage.removeItem('mock_user_session');
      } else {
        try {
          if (import.meta.env.VITE_SUPABASE_URL) {
            await supabase.from('student_profiles').delete().eq('id', id);
          }
        } catch (e) {
          console.error(e);
        }
      }
      setStudents(students.filter(s => s.id !== id && s.email !== email));
      showToast(`Removed student profile: ${email}`);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name || !location || !lat || !lng) {
      showToast('Please fill out all fields.');
      return;
    }

    const parsedLat = parseFloat(lat);
    const parsedLng = parseFloat(lng);

    if (isNaN(parsedLat) || isNaN(parsedLng)) {
      showToast('Coordinates must be valid numbers.');
      return;
    }

    const collegeData = {
      name,
      location,
      lat: parsedLat,
      lng: parsedLng,
      type
    };

    if (editingId) {
      updateCollege({ id: editingId, ...collegeData });
      showToast(`Updated college: ${name}`);
      setEditingId(null);
    } else {
      addCollege(collegeData);
      showToast(`Added college: ${name}`);
    }

    // Reset form fields
    setName('');
    setLocation('');
    setLat('');
    setLng('');
    setType('Engineering');
  };

  const handleEditClick = (c: College) => {
    setEditingId(c.id);
    setName(c.name);
    setLocation(c.location);
    setLat(c.lat.toString());
    setLng(c.lng.toString());
    setType(c.type);
  };

  const handleCancelEdit = () => {
    setEditingId(null);
    setName('');
    setLocation('');
    setLat('');
    setLng('');
    setType('Engineering');
  };

  const handleDeleteClick = (id: string, collegeName: string) => {
    if (window.confirm(`Are you sure you want to delete ${collegeName}?`)) {
      deleteCollege(id);
      showToast(`Deleted college: ${collegeName}`);
      if (editingId === id) {
        handleCancelEdit();
      }
    }
  };

  const handleResetClick = () => {
    if (window.confirm('Restore initial set of 6 colleges? This will wipe your custom changes.')) {
      resetColleges();
      showToast('Restored default colleges list.');
      handleCancelEdit();
    }
  };

  return (
    <div className="min-h-screen bg-background text-foreground flex flex-col">
      {/* Toast Notification */}
      <AnimatePresence>
        {toastMessage && (
          <motion.div
            initial={{ opacity: 0, y: -50 }}
            animate={{ opacity: 1, y: 20 }}
            exit={{ opacity: 0, y: -50 }}
            className="fixed top-0 left-1/2 -translate-x-1/2 z-50 glass border border-primary/30 text-white px-6 py-3 rounded-2xl flex items-center gap-2 shadow-2xl"
          >
            <CheckCircle2 className="text-green-400" size={18} />
            <span className="text-sm font-medium">{toastMessage}</span>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Top Header */}
      <nav className="glass border-b border-white/10 px-6 py-4 flex items-center justify-between shadow-lg sticky top-0 z-30">
        <div className="flex items-center gap-3">
          <div className="p-2 bg-primary/20 rounded-lg text-primary">
            <GraduationCap size={24} />
          </div>
          <div>
            <h1 className="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-purple-400 to-pink-400">
              Admin Portal
            </h1>
            <p className="text-xs text-muted-foreground">College List Management</p>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <button
            onClick={() => setActiveTab('colleges')}
            className={`px-4 py-2 rounded-xl transition-all text-sm font-semibold ${activeTab === 'colleges' ? 'bg-primary/20 text-primary border border-primary/30' : 'text-muted-foreground hover:text-white'}`}
          >
            Manage Colleges
          </button>
          <button
            onClick={() => setActiveTab('students')}
            className={`px-4 py-2 rounded-xl transition-all text-sm font-semibold flex items-center gap-1.5 ${activeTab === 'students' ? 'bg-primary/20 text-primary border border-primary/30' : 'text-muted-foreground hover:text-white'}`}
          >
            <Users size={16} /> Student Registry
          </button>
          <button
            onClick={() => navigate('/admin/developer')}
            className={`px-4 py-2 rounded-xl transition-all text-sm font-semibold flex items-center gap-1.5 text-muted-foreground hover:text-white`}
          >
            <Code2 size={16} /> Developer Settings
          </button>
          <button
            onClick={() => navigate('/dashboard')}
            className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/5 border border-white/10 text-muted-foreground hover:text-white hover:bg-white/10 transition-colors text-sm"
          >
            <ArrowLeft size={16} />
            <span>Student View</span>
          </button>
        </div>
      </nav>

      {activeTab === 'colleges' ? (
        <div className="flex-1 max-w-7xl w-full mx-auto p-6 grid grid-cols-1 lg:grid-cols-12 gap-8">
          
          {/* Left Side: Create/Edit College Form */}
          <div className="lg:col-span-4 space-y-6">
            <div className="glass rounded-3xl p-6 border border-white/10 shadow-2xl relative overflow-hidden">
              <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-purple-500 to-pink-500" />
              <h2 className="text-lg font-semibold text-white mb-4 flex items-center gap-2">
                {editingId ? <Edit2 size={18} className="text-purple-400" /> : <Plus size={20} className="text-pink-400" />}
                {editingId ? 'Edit Institution' : 'Add New Institution'}
              </h2>

              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label className="block text-xs font-semibold mb-1.5 text-muted-foreground uppercase tracking-wider">Institution Name</label>
                  <input
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="e.g., IIT Madras"
                    className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm transition-all"
                    required
                  />
                </div>

                <div>
                  <label className="block text-xs font-semibold mb-1.5 text-muted-foreground uppercase tracking-wider">Location</label>
                  <input
                    type="text"
                    value={location}
                    onChange={(e) => setLocation(e.target.value)}
                    placeholder="e.g., Chennai, Tamil Nadu"
                    className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm transition-all"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-xs font-semibold mb-1.5 text-muted-foreground uppercase tracking-wider">Latitude</label>
                    <input
                      type="text"
                      value={lat}
                      onChange={(e) => setLat(e.target.value)}
                      placeholder="e.g., 12.9915"
                      className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm transition-all"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold mb-1.5 text-muted-foreground uppercase tracking-wider">Longitude</label>
                    <input
                      type="text"
                      value={lng}
                      onChange={(e) => setLng(e.target.value)}
                      placeholder="e.g., 80.2336"
                      className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white placeholder-white/30 text-sm transition-all"
                      required
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-semibold mb-1.5 text-muted-foreground uppercase tracking-wider">Domain Type</label>
                  <select
                    value={type}
                    onChange={(e) => setType(e.target.value)}
                    className="w-full px-4 py-2.5 bg-black/40 border border-white/10 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/50 text-white text-sm transition-all cursor-pointer"
                  >
                    <option value="Engineering" className="bg-neutral-900">Engineering</option>
                    <option value="Arts & Science" className="bg-neutral-900">Arts & Science / Kalai</option>
                    <option value="Medical" className="bg-neutral-900">Medical</option>
                    <option value="Management" className="bg-neutral-900">Management</option>
                    <option value="Design" className="bg-neutral-900">Design</option>
                    <option value="Research" className="bg-neutral-900">Research</option>
                    <option value="Other" className="bg-neutral-900">Other</option>
                  </select>
                </div>

                <div className="pt-2 flex gap-3">
                  <button
                    type="submit"
                    className="flex-1 py-3 rounded-xl bg-primary text-primary-foreground font-semibold flex items-center justify-center gap-1.5 hover:bg-primary/90 transition-all hover:scale-[1.02] text-sm shadow-lg shadow-primary/20"
                  >
                    {editingId ? <Save size={16} /> : <Plus size={16} />}
                    {editingId ? 'Save Changes' : 'Add Institution'}
                  </button>
                  {editingId && (
                    <button
                      type="button"
                      onClick={handleCancelEdit}
                      className="px-4 py-3 rounded-xl bg-white/5 border border-white/10 text-muted-foreground hover:text-white hover:bg-white/10 transition-colors text-sm"
                    >
                      Cancel
                    </button>
                  )}
                </div>
              </form>
            </div>

            {/* Quick Info & Reset Options */}
            <div className="glass rounded-3xl p-6 border border-white/10 shadow-2xl relative overflow-hidden bg-gradient-to-br from-red-500/5 to-transparent">
              <h3 className="text-sm font-bold text-white mb-2 flex items-center gap-2">
                <AlertTriangle className="text-yellow-500" size={16} />
                Maintenance Options
              </h3>
              <p className="text-xs text-muted-foreground mb-4 leading-relaxed">
                Reset the database structure back to the default 6 Indian institutes (IIT Bombay, IIT Delhi, AIIMS, IIM Ahmedabad, NID, IISc Bangalore). This is useful for clearing custom test values.
              </p>
              <button
                onClick={handleResetClick}
                className="w-full py-2.5 rounded-xl border border-red-500/20 bg-red-500/10 text-red-400 hover:bg-red-500/20 font-medium text-xs transition-all flex items-center justify-center gap-1.5"
              >
                <RotateCcw size={14} />
                Reset Database to Defaults
              </button>
            </div>
          </div>

          {/* Right Side: Colleges Table List */}
          <div className="lg:col-span-8 flex flex-col">
            <div className="glass rounded-3xl border border-white/10 shadow-2xl flex-1 flex flex-col overflow-hidden">
              <div className="p-6 border-b border-white/10 flex items-center justify-between">
                <h2 className="text-lg font-semibold text-white">Active College Databases</h2>
                <span className="px-3 py-1 rounded-full text-xs font-semibold bg-primary/20 text-primary border border-primary/20">
                  {colleges.length} Total
                </span>
              </div>

              <div className="flex-1 overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-white/5 bg-white/5 text-xs text-muted-foreground uppercase tracking-wider font-semibold">
                      <th className="px-6 py-4">College Name</th>
                      <th className="px-6 py-4">Location</th>
                      <th className="px-6 py-4">Domain</th>
                      <th className="px-6 py-4">Coordinates</th>
                      <th className="px-6 py-4 text-center">Actions</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-white/5 text-sm">
                    {colleges.map((college) => (
                      <tr 
                        key={college.id} 
                        className={`hover:bg-white/5 transition-colors ${editingId === college.id ? 'bg-primary/5' : ''}`}
                      >
                        <td className="px-6 py-4 font-semibold text-white">{college.name}</td>
                        <td className="px-6 py-4 text-gray-300">{college.location}</td>
                        <td className="px-6 py-4">
                          <span className="px-2.5 py-0.5 rounded-full text-xs font-medium bg-white/5 border border-white/10 text-gray-300">
                            {college.type}
                          </span>
                        </td>
                        <td className="px-6 py-4 text-xs font-mono text-gray-400">
                          {college.lat.toFixed(4)}, {college.lng.toFixed(4)}
                        </td>
                        <td className="px-6 py-4">
                          <div className="flex items-center justify-center gap-2">
                            <button
                              onClick={() => handleEditClick(college)}
                              className="p-2 hover:bg-white/10 rounded-lg text-blue-400 hover:text-blue-300 transition-colors"
                              title="Edit College"
                            >
                              <Edit2 size={15} />
                            </button>
                            <button
                              onClick={() => handleDeleteClick(college.id, college.name)}
                              className="p-2 hover:bg-white/10 rounded-lg text-red-400 hover:text-red-300 transition-colors"
                              title="Delete College"
                            >
                              <Trash2 size={15} />
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                    {colleges.length === 0 && (
                      <tr>
                        <td colSpan={5} className="text-center py-10 text-muted-foreground">
                          No colleges found in the database. Use the left panel to add one.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>
      ) : (
        <div className="flex-1 max-w-7xl w-full mx-auto p-6 flex flex-col">
          <div className="glass rounded-3xl border border-white/10 shadow-2xl flex-1 flex flex-col overflow-hidden">
            <div className="p-6 border-b border-white/10 flex items-center justify-between">
              <div>
                <h2 className="text-lg font-semibold text-white">Registered Students</h2>
                <p className="text-xs text-muted-foreground">Detailed student signup information and preferences</p>
              </div>
              <span className="px-3 py-1 rounded-full text-xs font-semibold bg-primary/20 text-primary border border-primary/20">
                {students.length} Registered
              </span>
            </div>

            <div className="flex-1 overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="border-b border-white/5 bg-white/5 text-xs text-muted-foreground uppercase tracking-wider font-semibold">
                    <th className="px-6 py-4">Student Name</th>
                    <th className="px-6 py-4">Contact Info</th>
                    <th className="px-6 py-4">Education Level</th>
                    <th className="px-6 py-4">Preferences</th>
                    <th className="px-6 py-4 text-center">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-white/5 text-sm">
                  {students.map((student) => (
                    <tr key={student.id} className="hover:bg-white/5 transition-colors">
                      <td className="px-6 py-4">
                        <div className="font-semibold text-white">
                          {student.first_name} {student.last_name || ''}
                        </div>
                        <div className="text-xs text-gray-400 font-mono mt-0.5">{student.city || 'India'}</div>
                      </td>
                      <td className="px-6 py-4 space-y-1">
                        <div className="text-gray-300 flex items-center gap-1.5 text-xs">
                          <Mail size={12} className="text-purple-400" />
                          {student.email || 'student@example.com'}
                        </div>
                        {student.phone && (
                          <div className="text-gray-400 text-xs">📞 {student.phone}</div>
                        )}
                      </td>
                      <td className="px-6 py-4">
                        <div className="text-gray-300 text-xs">{student.current_education || '12th Standard'}</div>
                      </td>
                      <td className="px-6 py-4 space-y-1">
                        <div className="text-purple-300 text-xs font-semibold">{student.preferred_course || 'CS Engineering'}</div>
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex items-center justify-center">
                          <button
                            onClick={() => handleDeleteStudent(student.id, student.email || 'student@example.com')}
                            className="p-2 hover:bg-white/10 rounded-lg text-red-400 hover:text-red-300 transition-colors"
                            title="Remove Student Profile"
                          >
                            <Trash2 size={15} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                  {students.length === 0 && (
                    <tr>
                      <td colSpan={5} className="text-center py-10 text-muted-foreground">
                        No registered students found.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
