# Deploy — Free Hosting (Netlify / Vercel)

This is a static site: `index.html` + `style.css` + `app.js`.
There is no build step and no server to run.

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

## Cross-device data (optional — Supabase, free tier)

By default data lives in each browser only. To share it across devices:

1. Create a free project at https://supabase.com (free tier is enough).
2. In Supabase, create tables matching the portal collections
   (`clients`, `vendors`, `websites`, `orders`, `campaigns`,
   `followups`, `comms`, `team`, `transactions`, `invoices`) — or use
   the `Sync.push()` / `Sync.pull()` adapter in `app.js` as the
   starting point for your table schema.
3. In the portal, go to **Settings > Cloud sync**, paste the Supabase
   **URL** and **anon key**, save, and use **Test connection**.
4. No keys are shipped in this code — the fields start blank.

Without Supabase, use **Settings > Backup & restore** to move data
between devices as a JSON file.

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
