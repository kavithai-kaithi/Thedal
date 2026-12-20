import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { api } from './api';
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

// Helper to map DB row with joined locations to frontend College model
function mapDbToCollege(c: any): College {
  const locs = c.college_locations;
  const loc = Array.isArray(locs) ? locs[0] : locs;
  return {
    id: c.id,
    name: c.college_name || '',
    location: loc?.landmark || c.address || '',
    lat: loc?.latitude ? parseFloat(loc.latitude) : 0,
    lng: loc?.longitude ? parseFloat(loc.longitude) : 0,
    type: c.college_type || 'Other',
    mapsUrl: loc?.map_url || '',
    established_year: c.established_year,
    accreditation: c.accreditation,
    affiliation: c.affiliation,
    website_url: c.website_url,
    phone: c.phone,
    email: c.email,
    address: c.address,
    city: c.city,
    district: c.district,
    imageUrl: c.image_url || ''
  };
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
          const data = await api.getColleges();
          if (data && data.length > 0) {
            const dbColleges = data.map(mapDbToCollege);
            const dbCodes = new Set(data.map((c: any) => c.college_code).filter(Boolean));
            const extras = DEFAULT_COLLEGES.filter(c => !dbCodes.has(c.id));
            set({ colleges: ensureCollegeImages([...dbColleges, ...extras]) });
          } else {
            set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
          }
        } catch (err) {
          console.warn('Server unavailable, loading local college registry default data:', err);
          if (get().colleges.length < DEFAULT_COLLEGES.length) {
            set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
          }
        }
      },

      addCollege: async (newCol) => {
        const id = crypto.randomUUID();
        const fullCollege = { ...newCol, id };
        try {
          await api.createCollege(fullCollege);
        } catch (err) {
          console.warn('Failed to save college:', err);
        }
        set((state) => ({ colleges: ensureCollegeImages([...state.colleges, fullCollege]) }));
      },

      updateCollege: async (updatedCol) => {
        try {
          await api.updateCollege(updatedCol.id, updatedCol);
        } catch (err) {
          console.warn('Failed to update college:', err);
        }
        set((state) => ({ colleges: ensureCollegeImages(state.colleges.map((c) => c.id === updatedCol.id ? updatedCol : c)) }));
      },

      deleteCollege: async (id) => {
        try {
          await api.deleteCollege(id);
        } catch (err) {
          console.warn('Failed to delete college:', err);
        }
        set((state) => ({ colleges: state.colleges.filter((c) => c.id !== id) }));
      },

      resetColleges: async () => {
        try {
          await api.resetColleges(DEFAULT_COLLEGES);
        } catch (err) {
          console.warn('Failed to reset colleges:', err);
        }
        set({ colleges: ensureCollegeImages(DEFAULT_COLLEGES) });
      },
    }),
    {
      name: 'college-finder-storage-v24',
    }
  )
);
