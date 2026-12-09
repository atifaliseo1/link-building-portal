# Link Building Agency Management Portal — Deployable Version

A standalone, production-ready agency operating system for link building.
No build step, no server code, no dependencies to install.

## What is inside

15 modules on one shared data model, in `index.html` + `style.css` + `app.js`:

Dashboard, Client CRM (10-stage pipeline), Vendor Management, Website
Database, Order Management (table / Kanban / calendar), Campaign
Management, Follow-up Tracker, Communication Center, Team Management,
Finance & Payments, Reports & Analytics, Bulk Import & Export,
Notifications, Client Portal, Settings.

## Data — read this first

- The app starts **empty**. No demo clients, vendors, orders or websites.
- Data is stored in the browser (`localStorage`). It survives reloads
  in the same browser, but it is **not shared across devices** on a
  free static deploy. That is the honest limit of this version.
- Move data between devices with **Settings > Backup & restore**
  (Export full JSON backup, then Restore on the other device), or
  fill in the optional Supabase fields in Settings for cross-device
  sync (see DEPLOY.md). No Supabase keys are included — the fields
  start blank, and the app works fully without them.
- Communication is manual logging only. No WhatsApp / email sync
  is claimed or faked.

## Quick start locally

```bash
cd link-building-portal-deploy
python3 -m http.server 8000
# open http://localhost:8000
```

Or just open `index.html` in a browser (a local server is recommended
so fonts load cleanly).

## Load your real websites

A ready-to-import CSV of the 53 Adsy sites is at
`workspace/your_files/adsy-websites-portal-import-53-sites.csv`
(50 Approved, 2 Rejected, 1 Pending specification; $3,461 cost /
$4,343 selling at +25%). It is **not** auto-loaded. In the portal go
to **Bulk Import > Import Websites**, upload that file, preview it,
then import. Choose Skip or Update for duplicates — nothing is
silently overwritten.

## Deploy for free

See [DEPLOY.md](DEPLOY.md) for exact Netlify Drop / Netlify CLI /
Vercel steps, and how to point `app.myagency.com` at it later.

## Files

- `index.html` — app shell, sidebar, header
- `style.css` — professional agency UI: dark navy sidebar, light
  content, navy/slate/blue palette, SVG icons only, no emoji
- `app.js` — all modules, data model, CSV import, Supabase sync adapter
- `netlify.toml` — Netlify: publish `.`, no build command
- `vercel.json` — Vercel: static site
- `README.md`, `DEPLOY.md` — this guide and deployment steps
