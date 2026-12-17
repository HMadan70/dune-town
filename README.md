# Dune Town – web version (Supabase + GitHub Pages)

A desert city-builder you can play on your phone, iPad and laptop with one account.

## What's in this folder

| File | What it does |
| --- | --- |
| `index.html` | The whole game |
| `config.js` | Your Supabase URL and anon key (you fill this in) |
| `supabase.sql` | Creates the database tables and security rules |
| `manifest.webmanifest`, `sw.js`, `icon-*.png` | Make it installable on the Home Screen, and playable offline |

## 1. Supabase project

Already done: the tables and security rules are in **hussainmadan07 Project**, and `config.js` already has its URL and publishable key. The only thing left here is step 3 below (email confirmation).

To set up a fresh project instead:

1. Go to **supabase.com** and sign up (free). Click **New project**, give it a name (for example `dune-town`), choose a database password and a region close to you, then wait for it to finish.
2. Open **SQL Editor → New query**, paste everything from `supabase.sql`, and click **Run**. You should see "Success".
3. Open **Authentication → Sign In / Providers → Email**:
   - Keep **Email** enabled.
   - For the fastest login, turn **Confirm email** off. If you leave it on, new players have to click a link in an email before they can sign in.
4. Open **Project Settings → API** (or **Data API**) and copy:
   - **Project URL**, for example `https://abcdxyz.supabase.co`
   - **anon public** key (the long key labelled *anon* or *publishable*, **not** the `service_role` / secret key)
5. Paste both into `config.js`.

The anon key is safe to put in a public website: the security rules in `supabase.sql` only let each player change their own city. Never put the `service_role` key in the game.

## 2. Put it online with GitHub Pages

1. On github.com create a new **public** repository called `dune-town`.
2. Click **Add file → Upload files** and upload every file in this folder (including the filled-in `config.js`). Commit.
3. Go to **Settings → Pages**. Under *Build and deployment* choose **Deploy from a branch**, branch **main**, folder **/ (root)**, then **Save**.
4. After a minute your game is live at `https://hmadan70.github.io/dune-town/`.
5. Back in Supabase, open **Authentication → URL Configuration** and set **Site URL** to that address, so any confirmation emails link back to your game.

## 3. Install it on your devices

- **iPhone / iPad:** open the link in Safari → Share → **Add to Home Screen**. It opens full screen like an app.
- **Android / Chrome:** open the link → menu → **Install app**.
- **Laptop:** open the link in Chrome or Edge, then click the install icon in the address bar.

Sign in with the same email on each device and the same city loads.

## How it works

- **Login:** email + password, with a unique username (3–20 letters, numbers or `_`).
- **Cloud save:** every 15 seconds while playing and whenever you leave the game. If another device has a newer save, the game offers to load it.
- **Leaderboard:** 🏆 button on the map. Ranked by level, then rating, then total visitors.
- **Visit cities:** tap **Visit** on the leaderboard to walk around someone else's city read-only, then tap **🏠 Home**.
- **Offline:** you can always press PLAY without signing in. Your city then saves on that device only.

## Known limits

- The game runs in the browser, so a determined player could edit their own save and fake a high score on the leaderboard. Stopping that would need the money and building logic to run on a server (for example Supabase Edge Functions).
- Signed-in players can see every city's layout (that's what makes visiting work). Emails are never shown, only usernames.
- After you change the game files, bump `CACHE` in `sw.js` (for example to `dune-town-v2`) so phones pick up the new version.
