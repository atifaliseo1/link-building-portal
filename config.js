/* Link Building Agency Management Portal — Supabase configuration (v2).
   Project: link-building-portal
   URL and anon public key are wired below. The anon key is public by design
   and cannot read any data without a signed-in user — Row Level Security
   enforces that in the database. Do NOT use the service_role key here — ever.
   The app refuses to sign anyone in until both values are set. */
const SUPABASE_URL = "https://ecwphvtvcwwiwwmuokmm.supabase.co";
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVjd3BodnR2Y3d3aXd3bXVva21tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY4MjI3NTUsImV4cCI6MjExMjM5ODc1NX0.JgNpw9GWV4JaOFGYpYTm83xzlbktdKn0h8FQhEVMNso";
window.SUPABASE_CONFIG = { url: SUPABASE_URL, anonKey: SUPABASE_ANON_KEY };
