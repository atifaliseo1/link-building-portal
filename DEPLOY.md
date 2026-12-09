# Deploy — Free Hosting (Netlify / Vercel)

This is a static site: `index.html` + `style.css` + `app.js` (+ `config.js`).
There is no build step and no server to run.

## v2 — deploy order matters

1. Set up Supabase first — see [SUPABASE_SETUP.md](SUPABASE_SETUP.md)
   (project already created: `ecwphvtvcwwiwwmuokmm`; run
   `supabase.sql`, fill in the anon key in `config.js` — the Project
   URL is already wired — create the first admin). Until then the
   live site shows only the login screen with "Supabase not
   connected" — by design.
2. Push to GitHub `main`. Netlify auto-deploys the live site
   (already linked: https://github.com/atifaliseo1/link-building-portal
   → https://incandescent-cocada-78b498.netlify.app/).
3. Sign in as admin and verify the privacy checks in
   SUPABASE_SETUP.md step 7 before inviting any vendor or client.

## Option A — Netlify Drop (easiest, no account setup in terminal)

1. Go to https://app.netlify.com/drop (create a free Netlify account if asked).
2. Drag the whole `link-building-portal-deploy` folder onto the Drop page.
3. Netlify gives you a free URL like `https://your-portal-123.netlify.app`.
   Open it from any device — that is your live portal.
4. You can rename the site in Netlify: **Site settings > Site details >
   Change site name**.

## Option B — Netlify CLI

```bash
npm install -g netlify-cli
cd link-building-portal-deploy
netlify deploy --prod --dir .
# first run: netlify login, then choose "Create & configure a new site"
```

`netlify.toml` in this folder already sets publish directory to `.`
and no build command.

## Option C — Vercel

1. Go to https://vercel.com/new and import this folder, or:
   ```bash
   npm install -g vercel
   cd link-building-portal-deploy
   vercel --prod
   ```
2. Vercel gives you a free `*.vercel.app` URL.

`vercel.json` in this folder marks the project as a static site.

## Custom domain later — app.myagency.com

You do **not** need to decide this now. When you are ready:

**Netlify:** Site settings > Domain management > Add a domain >
enter `app.myagency.com` > follow the DNS instructions Netlify shows
(add the CNAME / A record it gives you at your domain registrar).
Netlify provisions free HTTPS/SSL automatically.

**Vercel:** Project > Settings > Domains > add `app.myagency.com` >
add the DNS records Vercel shows at your registrar. HTTPS is automatic.

Your old free URL keeps working until you change it, and the portal
itself does not change — only the address does.

## Cross-device data (v2 — Supabase, free tier, required)

In v2 Supabase is not optional: it is the login system and the shared
database, with Row Level Security enforcing roles. Follow
[SUPABASE_SETUP.md](SUPABASE_SETUP.md) exactly — project already
created, run `supabase.sql`, fill in the anon key in `config.js`
(URL already wired), create the admin. Sign-in is disabled until
the anon key is filled in. Use **Settings > Backup & restore**
only to move a local JSON backup between devices, never as the
shared database.

## After deploying

1. Open the live URL and confirm the Dashboard loads with no errors.
2. Go to **Bulk Import > Import Websites** and upload your 53-site CSV
   (see README.md for its location).
3. Add one client and one order to confirm saving works, reload the
   page, and confirm they are still there.

## Option D — GitHub Pages (no phone verification, uses your GitHub login)

1. On github.com, create a new public repository, e.g. `link-building-portal`.
2. Upload all files in this folder (including `.nojekyll`) to the repo.
3. Go to the repo's **Settings > Pages**, set Source to **Deploy from a branch**,
   Branch `main`, Folder `/ (root)`, and Save.
4. GitHub gives you a free URL like `https://atifaliseo1.github.io/link-building-portal/`.
   Open it from any device — that is your live portal.
5. Custom domain later: in the same Pages settings, add `app.myagency.com`
   under Custom domain and add the DNS records GitHub shows at your registrar.
   HTTPS is automatic.

This route avoids Vercel's phone step and Netlify's Drop uploader entirely,
and it uses the GitHub login you already signed in with today.
