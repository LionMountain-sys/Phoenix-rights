# AQUAVISION Rights Management System
## Complete Deployment Guide
### From Zero to Live on the Internet — Free Forever

---

## What You Are Deploying

| Layer | Service | Cost |
|-------|---------|------|
| **Frontend** (React app) | Netlify | Free |
| **Database** (PostgreSQL) | Supabase | Free |
| **Source code** | GitHub | Free |

---

## Part 1 — Set Up Your Supabase Database

### Step 1.1 — Create a Supabase Account
1. Go to **https://supabase.com** and click **Start your project**.
2. Sign up with GitHub or email.
3. After confirming your email, you arrive at the Supabase Dashboard.

### Step 1.2 — Create a New Project
1. Click the **New project** button.
2. Choose a name like `phoenix-rights`.
3. Set a **Database Password** — write it down somewhere safe (you won't need it day-to-day but it's required here).
4. Select the **Region** closest to your users (e.g. *Southeast Asia (Singapore)* for NZ/Australia).
5. Click **Create new project** — it takes about 60 seconds to provision.

### Step 1.3 — Load the Database Schema
1. In the Supabase Dashboard, click **SQL Editor** in the left sidebar.
2. Click **New query**.
3. Open the file `schema.sql` from this project in any text editor (Notepad, TextEdit, VS Code).
4. **Select All** → **Copy** the entire contents.
5. **Paste** it into the Supabase SQL Editor.
6. Click the **Run** button (or press `Ctrl+Enter` / `Cmd+Enter`).
7. You should see: `Success. No rows returned` — this means all tables and seed data were created.

> ⚠️ **If you see an error** saying a table already exists, scroll to the top of the SQL,
> find the first `CREATE TABLE` statement, and check the Supabase "Table Editor" to see
> if the schema was partially loaded. If it was, click "Run" again — duplicate errors on
> seed data are harmless.

### Step 1.4 — Get Your API Keys
1. In the left sidebar click **Project Settings** (gear icon at the bottom).
2. Click **API** under the Configuration section.
3. Note down two values:
   - **Project URL** — looks like `https://abcdefghijkl.supabase.co`
   - **anon / public key** — a long string starting with `eyJ...`

> 🔐 The **anon key** is safe to use in a browser app. It only allows what your
> Row Level Security (RLS) policies permit. Never use the `service_role` key in the browser.

### Step 1.5 — Disable Row Level Security (for internal use)
Because AQUAVISION Rights is an **internal tool** with no public sign-up, the simplest approach
is to disable RLS on all tables so any authenticated connection can read/write.

1. In the Supabase Dashboard → **Table Editor**.
2. For **each table**, click the table name → click the **RLS** button (shield icon) → **Disable RLS**.

> Alternatively, run this in the SQL Editor to disable RLS on all tables at once:
> ```sql
> DO $$
> DECLARE
>   r RECORD;
> BEGIN
>   FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
>     EXECUTE 'ALTER TABLE public.' || quote_ident(r.tablename) || ' DISABLE ROW LEVEL SECURITY';
>   END LOOP;
> END $$;
> ```

---

## Part 2 — Put the Code on GitHub

### Step 2.1 — Create a GitHub Account
If you don't have one: go to **https://github.com** → Sign up (free).

### Step 2.2 — Create a New Repository
1. Click the **+** icon (top right) → **New repository**.
2. Repository name: `phoenix-rights` (or any name you like).
3. Visibility: **Private** (recommended — this is internal business data).
4. Leave "Initialize with README" **unchecked** — you already have all the files.
5. Click **Create repository**.

### Step 2.3 — Upload the Code

**Option A — Using GitHub's web interface (no command line needed)**

1. On the empty repository page, click **uploading an existing file**.
2. You need to upload the files in the correct folder structure.  
   The easiest way is to **zip the project folder** on your computer, then extract it,  
   then drag the entire folder into the GitHub upload area.
3. Alternatively, upload files folder by folder:
   - First upload files in the **root** (`package.json`, `index.html`, `vite.config.js`,
     `tailwind.config.js`, `postcss.config.js`, `.gitignore`, `.env.example`, `schema.sql`)
   - Then create a `src` folder and upload its contents
   - Then `src/components`, `src/screens`, `src/lib`
4. Write a commit message like `Initial commit` and click **Commit changes**.

**Option B — Using Git command line (faster)**

Open Terminal (Mac/Linux) or Git Bash (Windows):

```bash
# Navigate to the project folder
cd /path/to/phoenix-rights

# Initialise git
git init

# Add all files
git add .

# First commit
git commit -m "Initial commit — AQUAVISION Rights web app"

# Connect to your GitHub repo (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/phoenix-rights.git

# Push
git push -u origin main
```

---

## Part 3 — Deploy to Netlify

### Step 3.1 — Create a Netlify Account
1. Go to **https://netlify.com** → Sign up.
2. Choose **Sign up with GitHub** — this makes the next step seamless.

### Step 3.2 — Connect Your Repository
1. On the Netlify dashboard, click **Add new site** → **Import an existing project**.
2. Click **GitHub**.
3. Authorize Netlify to access your GitHub (click **Authorize netlify**).
4. Find and click your `phoenix-rights` repository.

### Step 3.3 — Configure the Build Settings
Netlify should auto-detect that this is a Vite project. Verify:

| Setting | Value |
|---------|-------|
| **Branch to deploy** | `main` |
| **Base directory** | *(leave blank)* |
| **Build command** | `npm run build` |
| **Publish directory** | `dist` |

Click **Deploy site** — your first deploy will **fail** because the environment
variables aren't set yet. That's expected. Continue to the next step.

### Step 3.4 — Add Environment Variables
1. In Netlify, go to your site → **Site configuration** → **Environment variables**.
2. Click **Add a variable** and add these two:

| Key | Value |
|-----|-------|
| `VITE_SUPABASE_URL` | `https://YOUR_PROJECT_ID.supabase.co` |
| `VITE_SUPABASE_ANON` | `eyJ...your anon key...` |

3. After adding both, click **Save**.

### Step 3.5 — Trigger a Redeploy
1. Go to **Deploys** tab.
2. Click **Trigger deploy** → **Deploy site**.
3. Watch the build log — it takes about 60 seconds.
4. When you see **"Published"** with a green checkmark, click the URL shown
   (e.g. `https://random-name-123456.netlify.app`) — your app is **live**!

### Step 3.6 — Set a Custom Domain (Optional)
1. In Netlify → **Domain management** → **Add custom domain**.
2. If you have a domain (e.g. `phoenix.yournhnz.com`), enter it here.
3. Follow Netlify's instructions to update your DNS records.
4. Netlify provides a **free SSL certificate** automatically.

---

## Part 4 — First-Time Login & Verification

1. Open your Netlify URL in a browser.
2. You should see the **AQUAVISION Rights — Main Menu**.
3. Go to **Maintenance → Genres** — you should see pre-loaded genres.
4. Go to **Contracts** — Contract #9000 (AQUAVISION Distributor) should already exist.
5. Try adding a test Production with an AQUAVISION Final title.
6. Run the **What Can We Sell** report — select a territory and media group.

---

## Part 5 — Ongoing Use

### Making Changes to the Database Schema
If you need to alter the schema later (add columns, etc.):
1. Write your SQL in the Supabase SQL Editor.
2. Run it there directly.
3. Update `database.js` in the React app if your query selects change.
4. Push the code change to GitHub → Netlify auto-deploys within 60 seconds.

### Updating the App
1. Edit files in the `phoenix-rights` folder on your computer.
2. Push to GitHub (`git add . && git commit -m "update" && git push`).
3. Netlify auto-detects the push and re-deploys automatically.

### Backups
Supabase free tier **does not include automatic backups**.  
To backup your data:
1. Supabase Dashboard → **SQL Editor** → run:
   ```sql
   -- Export any table as CSV via the Supabase Table Editor
   -- Or use pg_dump via the connection string in Settings → Database
   ```
2. Alternatively, use the **Table Editor** → click any table → **Export** → **CSV**.

### Free Tier Limits (as of 2025)
| Service | Free Limit |
|---------|-----------|
| Netlify | 100 GB bandwidth/month, 300 build minutes/month |
| Supabase | 500 MB database, 5 GB bandwidth/month, 2 projects |
| GitHub | Unlimited private repos |

For a typical AQUAVISION-scale usage (hundreds of records, dozens of reports/day),
these limits will **never be reached**.

---

## Troubleshooting

### "Failed to fetch" or blank data
- Check that `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON` are set in Netlify environment variables.
- Check that RLS is disabled on all Supabase tables (Part 1, Step 1.5).
- Open browser DevTools (F12) → Console for the exact error message.

### Build fails on Netlify
- Go to Netlify → Deploys → click the failed deploy → read the build log.
- Most common cause: a missing `node_modules` (Netlify installs these automatically — this should not happen).
- Check that `package.json` is in the repository root.

### Schema errors on first SQL run
- If you see `ERROR: relation "X" already exists`, the table was already created in a previous run.
- Safe to ignore these errors for lookup tables.
- Run the schema SQL again — it will skip already-existing structures.

### "Cannot delete" a company/lookup
- The record is referenced by another table (e.g., a company used in a contract).
- Reassign or delete the linked records first, then retry.

---

## Architecture Summary

```
Browser (Netlify CDN)
    │
    │  React 18 + Vite + Tailwind CSS
    │  All business logic runs in the browser
    │
    └──► Supabase REST API  (PostgREST)
              │
              └──► PostgreSQL database
                        20+ tables
                        what_can_we_sell() RPC function
                        Seed data (lookups, AQUAVISION company, Contract #9000)
```

**No backend server** — zero maintenance, zero cost, zero downtime.

---

*AQUAVISION Rights Management System — Web Edition*  
*Built with React 18, Vite, Tailwind CSS, Supabase, Netlify*
