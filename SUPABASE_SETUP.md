# Supabase Setup — Proper CRM (v2)

The live site is now login-first. Nobody sees anything until Supabase
Auth signs them in and their profile role is loaded. Follow these steps
in order. No step can be skipped — without it, sign-in is disabled and
the app shows only the login screen with a "Supabase not connected"
message.

## 1. Create a free Supabase project

**Status: DONE.** Project `link-building-portal`
(`ecwphvtvcwwiwwmuokmm`, East US) already exists — skip to step 2.
(Originally: go to https://supabase.com, sign in, New project, pick a
database password and region, wait 1–2 minutes for provisioning.)

## 2. Run the schema + Row Level Security

1. In Supabase: **SQL Editor > New query**.
2. Paste the whole contents of `supabase.sql` from this repo and **Run**.
3. It creates `profiles` and `app_data`, enables Row Level Security on
   both, adds the sanitized views (`vendor_order_view`,
   `client_order_view`, `client_invoice_view`) and the
   `report_live_link()` function, plus the grants.
4. Check for errors in the SQL Editor output — fix and re-run if any.
   Do not proceed until it runs clean.

What the policies enforce (server-side, not just in the UI):

- Admin: everything.
- Team: agency data, but finance (`transactions`, `invoices`) only if
  their `team_role` is `Finance Manager`.
- Vendor: only their own orders, through `vendor_order_view` — target
  URL, anchor, keyword, deadline, instructions, status, live link.
  No client identity, no prices. Live links are submitted only via
  `report_live_link()`, which can change status / live URL / note and
  nothing else.
- Client: only their own orders, campaigns and invoices, through the
  client views — no vendor names, no purchase prices, no margins,
  no internal notes.

## 3. Copy the keys into config.js

**Status: Project URL already wired** (`https://ecwphvtvcwwiwwmuokmm.supabase.co`
is in `config.js`). Only the anon key is still missing.

1. In Supabase: **Project Settings > API**.
2. Copy the **anon / public key** (starts with `eyJ...`).
3. In this repo, open `config.js` and fill in only the key:
   ```js
   const SUPABASE_URL = "https://ecwphvtvcwwiwwmuokmm.supabase.co"; // already set
   const SUPABASE_ANON_KEY = "eyJhbGciOi..."; // <-- paste the full anon key here
   ```
4. Commit and push to `main` — Netlify auto-deploys. The **anon key**
   is safe to ship in the browser: RLS decides what it can read.
   Never put the **service_role** key in `config.js`, in the repo,
   or in the browser. Ever.

## 4. Create the first admin user

1. In Supabase: **Authentication > Users > Add user**.
2. Enter the admin email + a strong password, **Auto Confirm User: ON**,
   Create user.
3. A `profiles` row is created automatically with role `pending`.
4. In **SQL Editor**, run:
   ```sql
   update public.profiles set role='admin' where email='you@example.com';
   ```
   (Use the admin email you just created.)
5. Sign in at the live site with that email/password. You should land
   on the full admin Dashboard.

## 5. Add team, vendors and clients

For each person, repeat step 4 (create the auth user), then set their
profile in SQL Editor — the admin does this, there is no public sign-up:

```sql
-- Team member (Account Manager / Vendor Manager / SEO Specialist / Finance Manager)
update public.profiles
  set role='team', team_role='Account Manager'
  where email='manager@example.com';

-- Vendor — link to their vendor record id (the id in the Vendors module)
update public.profiles
  set role='vendor', vendor_id='ve_xxxx'
  where email='vendor@example.com';

-- Client — link to their client record id (the id in the Client CRM)
update public.profiles
  set role='client', client_id='cl_xxxx'
  where email='client@example.com';
```

To find a vendor/client record id: sign in as admin, open the Vendor /
Client record — the id is stored on the record. If a vendor/client
profile has no `vendor_id` / `client_id` link, they sign in but see
nothing — that is by design, not a bug.

To remove access: set the profile back to `pending`, or delete the
auth user in Supabase.

## 6. Move existing data into Supabase

If you already have data in the v1 browser (localStorage):

1. Sign in as admin on the **old** live site and use **Settings >
   Backup & restore > Export full JSON backup** (do this before
   deploying v2, or from the v1 files locally).
2. After v2 is live and you are signed in as admin, use **Bulk Import**
   to re-import websites/vendors/clients from CSV, and re-create
   orders — or import the JSON backup via Settings. The first
   `save()` after sign-in pushes the loaded records to Supabase.
3. Verify in Supabase: **Table Editor > app_data** — rows should
   appear with `collection` = clients / vendors / websites / orders…

## 7. Verify the privacy rules (do this before inviting vendors)

1. Sign in as a vendor test account: you should see **only** "My
   Orders" — no Dashboard, no Clients, no Finance, no prices, no
   client names.
2. Submit a live link from that vendor account and confirm it appears
   for the admin, with no price/client data visible to the vendor.
3. Sign in as a client test account: only your own placements and
   invoices, no vendor names.
4. Open the live URL in a private/incognito window: you must see
   **only the login screen**, no dashboard, no data.

## Troubleshooting

- **Login screen says "Supabase is not connected"** — `config.js`
  still has blank placeholders, or the push to GitHub has not
  deployed yet. Check Netlify Deploys for the latest `main` deploy.
- **"Your account has no profile yet" / "pending approval"** — the
  auth user exists but the admin has not set a role yet (step 5).
- **Vendor/client sees nothing after signing in** — their profile
  has no `vendor_id` / `client_id` link (step 5).
- **"Could not load your data"** — `supabase.sql` was not run, or
  RLS is blocking the role. Re-run the SQL and check the Table
  Editor.
- **A vendor tries to guess another order's URL** — they cannot:
  the app never fetches other rows, and RLS rejects the request
  server-side even if they call the API directly.
