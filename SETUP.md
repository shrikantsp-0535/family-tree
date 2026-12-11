# Family tree: setup (about 15 minutes, all free)

The website runs on GitHub Pages. Names and photos are saved in a free Supabase database.
Anyone with the link can see the tree. Adding a name or photo needs the family password.

## 1. Create the database
1. Sign up at supabase.com and press **New project**. Pick a region close to you (for India, Mumbai).
2. Open **SQL Editor** > **New query**.
3. Open `supabase-setup.sql`, change `PUT-YOUR-FAMILY-PASSWORD-HERE` to your chosen password (it appears once in the insert line and once in a comment), paste the whole file in, press **Run**. It should say "Success".

## 2. Copy the two connection values
In Supabase open **Project Settings > API** (or the **Connect** button) and copy:
- the **Project URL** (looks like `https://abcdxyz.supabase.co`)
- the **anon / publishable key** (a long text; it is meant to be public)

Paste both into `config.js`.

## 3. Publish the website
1. Upload `index.html` and `config.js` to the root of your `family-tree` repo on GitHub (replace the old `index.html`).
2. In the repo open **Settings > Pages**. Under "Build and deployment" choose **Deploy from a branch**, branch **main**, folder **/ (root)**, then Save.
3. After a minute your site is at `https://shrikantsp-0535.github.io/family-tree/`.

## Using it
- Press **+** next to a name to add a child. Enter the name, choose an optional photo, enter the family password (asked once per phone), then **जोडा**.
- Press the camera button on any name to add or change its photo, and **×** on names added later to remove the name (and everyone under it).
- Everyone sees new names within about 30 seconds, or at once when they reopen the page.

## Good to know
- Anyone who knows the password can add, change or remove added names. Share it only with family. To change it, run the `insert` part of the SQL file again with a new password.
- The website is public: anyone who gets the link can see the names and photos.
- Supabase free projects can pause after a period with no activity. If the page stops loading names, open the project in Supabase and press Restore.
