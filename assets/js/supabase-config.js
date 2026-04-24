// Supabase configuration
// The anon/publishable key is safe to expose in the browser — Row Level Security
// policies (see database/migrations/2026_01_01_000008_create_contact_messages_supabase.sql)
// control what it can actually do.
//
// NOTE: The database password must NEVER be placed in client-side code.
// It belongs only in server-side environment variables / Supabase dashboard.
window.SUPABASE_CONFIG = {
  url: 'https://tekyifbjmkvxksjcedxx.supabase.co',
  anonKey: 'sb_publishable_cqRyaOqzlWPmsi4zt3hwgg_R0G-lvkF'
};
