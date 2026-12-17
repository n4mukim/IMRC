/* Blog back end. Leave both empty to run the blog in demo mode (posts stay in the browser).
   Fill in from Supabase: Project settings > API. The anon key is public by design; every table is protected by RLS. */
window.IMRC_BLOG = {
  supabaseUrl: "https://tzezmkebppqbzpvoxlco.supabase.co",
  supabaseAnonKey: "sb_publishable_ibfxB9_K0aWxVYCMDCUxmg_pB8ZRLTe",
  // Cloudflare Turnstile SITE key (public). The SECRET key goes in Supabase: Auth > Attack Protection > CAPTCHA.
  turnstileSiteKey: ""
};
