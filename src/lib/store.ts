import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { supabase } from './supabase';
import { DEFAULT_COLLEGES } from './defaultColleges';

import type { College } from './types';
export type { College };

interface CollegeState {
  colleges: College[];
  loadColleges: () => Promise<void>;
  addCollege: (college: Omit<College, 'id'>) => Promise<void>;
  updateCollege: (college: College) => Promise<void>;
  deleteCollege: (id: string) => Promise<void>;
  resetColleges: () => Promise<void>;
  searchTrigger: { query: string; timestamp: number } | null;
  triggerSearch: (query: string) => void;
  theme: 'dark' | 'light';
  toggleTheme: () => void;
}

const CAMPUS_IMAGES = [
  "https://images.unsplash.com/photo-1562774053-701939374585?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1507842217343-583bb7270b66?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1498243691581-b148c55361c5?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1581092921461-eab62e97a780?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1527891751199-7225231a68dd?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1519452635265-7b1fbfd1e4e0?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1592280771190-3e2e4d571952?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=600&q=80",
  "https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=600&q=80"
];

function ensureCollegeImages(cols: College[]): College[] {
  return cols.map(c => {
    if (c.imageUrl) return c;
    const str = (c.name || '') + (c.location || '');
    let hash = 0;
    for (let i = 0; i < str.length; i++) {
      hash = str.charCodeAt(i) + ((hash << 5) - hash);
    }
    const index = Math.abs(hash) % CAMPUS_IMAGES.length;
    return { ...c, imageUrl: CAMPUS_IMAGES[index] };
  });
}

export const useCollegeStore = create<CollegeState>()(
  persist(
    (set, get) => ({
      colleges: ensureCollegeImages(DEFAULT_COLLEGES),
      searchTrigger: null,
      theme: (localStorage.getItem('theme') as 'dark' | 'light') || 'dark',
      triggerSearch: (query: string) => {
        set({ searchTrigger: { query, timestamp: Date.now() } });
      },
      toggleTheme: () => {
        const nextTheme = get().theme === 'dark' ? 'light' : 'dark';
        if (nextTheme === 'light') {
          document.documentElement.classList.add('light');
        } else {
          document.documentElement.classList.remove('light');
        }
        localStorage.setItem('theme', nextTheme);
        set({ theme: nextTheme });
      },

      loadColleges: async () => {
        try {
          const { data, error } = await supabase.from('colleges').select('*');
          if (error) throw error;
          if (data && data.length > 0) {
            const supabaseIds = new Set(data.map((c: College) => c.id));
            const extras = DEFAULT_COLLEGES.filter(c => !supabaseIds.has(c.id));
            set({ colleges: ensureCollegeImages([...data, ...extras]) });
          } else {
            set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
          }
        } catch (err) {
          console.warn('Supabase unavailable, loading local college registry default data:', err);
          if (get().colleges.length < DEFAULT_COLLEGES.length) {
            set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
          }
        }
      },

      addCollege: async (newCol) => {
        const id = Date.now().toString();
        const fullCollege = { ...newCol, id };
        try { 
          await supabase.from('colleges').insert(fullCollege); 
        } catch (err) { 
          console.warn('Offline: college added locally only. Detail:', err); 
        }
        set((state) => ({ colleges: ensureCollegeImages([...state.colleges, fullCollege]) }));
      },

      updateCollege: async (updatedCol) => {
        try { 
          await supabase.from('colleges').update(updatedCol).eq('id', updatedCol.id); 
        } catch (err) { 
          console.warn('Offline: college updated locally only. Detail:', err); 
        }
        set((state) => ({ colleges: ensureCollegeImages(state.colleges.map((c) => c.id === updatedCol.id ? updatedCol : c)) }));
      },

      deleteCollege: async (id) => {
        try { 
          await supabase.from('colleges').delete().eq('id', id); 
        } catch (err) { 
          console.warn('Offline: college deleted locally only. Detail:', err); 
        }
        set((state) => ({ colleges: state.colleges.filter((c) => c.id !== id) }));
      },

      resetColleges: async () => {
        try {
          const ids = get().colleges.map(c => c.id);
          if (ids.length > 0) await supabase.from('colleges').delete().in('id', ids);
          await supabase.from('colleges').insert(DEFAULT_COLLEGES);
        } catch (err) { 
          console.warn('Offline: college reset completed locally only. Detail:', err); 
        }
        set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
      },
    }),
    {
      // v23: forces old v22 browser cache to be discarded, loads corrected Ooty registries with image mappings
      name: 'college-finder-storage-v23',
    }
  )
);
