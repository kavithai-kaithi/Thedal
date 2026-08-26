import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || 'https://placeholder.supabase.co';
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || 'placeholder_key';

// Only warn in development if real keys are missing
if (!import.meta.env.VITE_SUPABASE_URL && import.meta.env.DEV) {
  console.warn('Missing VITE_SUPABASE_URL environment variable');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
