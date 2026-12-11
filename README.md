# Link Building Agency Management Portal — Deployable Version (v2, proper CRM)

A standalone agency operating system for link building, with login
and role-based access. No build step, no server code to install.

## v2 — read this first: it is NOT a public page anymore

- **Login first.** Opening the live link shows only a login screen.
  No dashboard, client, price or order is visible until Supabase
  Auth signs a user in. There is no public sign-up and no demo
  bypass — an account with no assigned role cannot sign in.
- **Roles:** admin (everything), team (assigned agency work, finance
  only for Finance Manager), vendor (only their own orders, no client
  identity, no prices — they report live links), client (only their
  own placements and invoices, no vendor names, no costs/margins).
- **Supabase is required.** The app refuses to sign anyone in until
  `config.js` has a real Supabase URL + anon key. The Project URL is
  already wired in `config.js`
  (`https://ecwphvtvcwwiwwmuokmm.supabase.co`); only the anon key is
  still blank — paste it from Supabase Settings > API Keys. See
  [SUPABASE_SETUP.md](SUPABASE_SETUP.md) — run `supabase.sql`, fill in
  the anon key, create the first admin.
- **Privacy is enforced server-side** by Row Level Security in
  `supabase.sql`, plus sanitized views for vendors/clients. Hiding
  a field in the UI is not the protection — the database policies are.
- The app starts **empty**. No demo clients, vendors, orders or websites.
- localStorage is only an offline cache of rows your role was allowed
  to see. Supabase is the source of truth.
- Communication is manual logging only. No WhatsApp / email sync
  is claimed or faked.

## What is inside

15 modules on one shared data model, in `index.html` + `style.css` + `app.js`:

Dashboard, Client CRM (10-stage pipeline), Vendor Management, Website
Database, Order Management (table / Kanban / calendar), Campaign
Management, Follow-up Tracker, Communication Center, Team Management,
Finance & Payments, Reports & Analytics, Bulk Import & Export,
Notifications, Client Portal, Settings — plus a dedicated Vendor
Reporting view (My Orders) for vendor accounts.

Website records also carry per-service prices — Guest Post, Listicle
and Link Insertion purchase + selling prices — plus Permanence
(Lifetime / Permanent / 1 Year / 6 Months / 3 Months / Other) and
Turnaround (days). The original single Purchase / Selling price fields
are kept for backward compatibility. Bulk Import accepts the new
columns (`guest_post_purchase`, `guest_post_selling`,
`listicle_purchase`, `listicle_selling`, `link_insertion_purchase`,
`link_insertion_selling`, `permanence`, `turnaround_days`) and
human-readable headers such as "Guest Post Selling Price".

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

- `index.html` — app shell, login screen, sidebar, header
- `config.js` — Supabase URL (wired) + anon key (STILL BLANK — paste
  from Supabase Settings > API Keys, see SUPABASE_SETUP.md)
- `style.css` — professional agency UI: dark navy sidebar, light
  content, navy/slate/blue palette, SVG icons only, no emoji
- `app.js` — all modules, auth + roles, data model, CSV import,
  Supabase data layer (source of truth when configured)
- `supabase.sql` — tables, Row Level Security, sanitized vendor/client
  views, vendor reporting function, grants
- `SUPABASE_SETUP.md` — exact Supabase setup steps
- `netlify.toml` — Netlify: publish `.`, no build command
- `vercel.json` — Vercel: static site
- `README.md`, `DEPLOY.md` — this guide and deployment steps
