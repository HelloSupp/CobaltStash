# Cobalt Stash: setup

The site works straight away in **demo mode**: open `index.html` in a browser.
In demo mode the owner login and any sounds you add are stored in that one browser only, so visitors can't see them.
To make the library real, connect it to a free Supabase project (about 10 minutes).

## Files

| File | What it is |
|---|---|
| `index.html` | The whole website |
| `config.js` | Where you paste your Supabase details |
| `images/mixer.jpg` | The hero photo |
| `supabase-setup.sql` | Creates the database table, storage bucket and security rules |

## 1. Create the Supabase project

1. Go to supabase.com, sign up, and create a **New project** (the free plan is fine).
2. Wait for it to finish setting up.

## 2. Create the database and storage

1. In the project, open **SQL Editor** → **New query**.
2. Paste everything from `supabase-setup.sql` and press **Run**. It should say "Success".

This creates:
- a table of folders and sounds that **anyone can read** but **only kaishi.tejima@outlook.com can change**
- a public storage bucket called `sounds` that only accepts .mp3 and .wav, up to 50 MB each

## 3. Create your login

1. Open **Authentication** → **Users** → **Add user** → **Create new user**.
2. Email: `kaishi.tejima@outlook.com`, Password: `Yokai@1234`.
3. Turn on **Auto Confirm User** (so no confirmation email is needed), then create it.
4. In the Authentication settings, turn **off** "Allow new users to sign up". Nobody else needs an account.

Tip: this password has been written in a chat, so change it to a new one in Supabase once everything works.

## 4. Connect the website

1. Open **Project Settings** → **API** (sometimes shown as **Data API** / **API Keys**).
2. Copy the **Project URL** and the **anon public** (or "publishable") key.
3. Paste them into `config.js`:

```js
window.COBALT_CONFIG = {
  supabaseUrl: 'https://YOUR-PROJECT.supabase.co',
  supabaseAnonKey: 'eyJ...your anon key...',
  ownerEmail: 'kaishi.tejima@outlook.com',
  bucket: 'sounds'
};
```

The anon key is designed to be public: the security rules from step 2 decide what it can do.
Never put the **service_role** / secret key in `config.js`.

## 5. Put the site online

Upload the whole folder (`index.html`, `config.js`, `images/`) to any static host, for example
Netlify (drag the folder onto app.netlify.com/drop), Vercel, Cloudflare Pages or GitHub Pages.

## Using the library

- Log in with the person icon at the top right.
- **New** → New folder / Upload files / Upload a folder.
- Or drag .mp3 / .wav files, or whole folders, straight onto the Sound Library page. Folder structure is kept.
- Drag a sound onto a folder (or onto a name in the path at the top) to move it.
- The ⋮ menu on any folder or sound: Rename, Move to…, Download, Delete.
- Other file types are skipped with a message. Files over 50 MB are rejected.

Check Supabase's current free-plan storage limit if you plan to upload a very large library.
