# Seclink — GitHub Pages + Supabase

A simple Seclink-style chat web app with **real accounts and cross-device messages**.
GitHub Pages hosts the website; Supabase provides hosted authentication, database, and realtime message updates.

## 1) Create the backend (Supabase)

1. Create a project at https://supabase.com/dashboard
2. Open **SQL Editor → New query**.
3. Paste all of `supabase/schema.sql` and click **Run**.
4. If you already ran the older Seclink SQL, run the updated `supabase/schema.sql` again so the group-chat tables and policies are added.
5. Go to **Project Settings → API** and copy:
   - Project URL
   - `anon` / publishable key

## 2) Configure the site

Open `public/config.js` and replace the two placeholders:

```js
window.SECLINK_CONFIG = {
  supabaseUrl: "https://YOUR-PROJECT.supabase.co",
  supabaseAnonKey: "YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY"
};
```

The anon/publishable key is designed to be used in a public browser. **Never put a Supabase service-role key in this project.**

## 3) Publish on GitHub Pages

1. Create a new GitHub repository (e.g. `seclink`).
2. Upload the contents of this folder (make `index.html` and `config.js` visible at the repository root; easiest is to upload the contents of `public/` to root, plus `supabase/` and this README).
3. In the repo, open **Settings → Pages**.
4. Choose **Deploy from a branch**, select `main` and `/ (root)`, then Save.
5. Open the published Pages URL.

If you keep `public/` as a folder, configure Pages to deploy that folder using a GitHub Actions workflow; simplest is to copy `public/index.html` and `public/config.js` to the repository root.

## 4) Supabase Auth settings

In Supabase **Authentication → URL Configuration**:
- Set Site URL to your GitHub Pages URL.
- Add that URL to Redirect URLs (include the exact project Pages URL).
- For local preview, add `http://localhost:5500/**` if using a local web server.

## Current features

- Email + password account creation and sign-in
- Public username profiles
- User search / contacts
- Direct messages stored in Supabase
- Group chat creation by name and username list
- Group messages with sender names and realtime updates
- Uploadable profile pictures (PNG/JPEG/WebP/GIF, up to 2 MB)
- Browser-based voice rooms for direct and group conversations using WebRTC (microphone permission required)
- Realtime updates for the open conversation
- Responsive desktop and mobile UI
- Sign out

## Voice chat and profile pictures

- Run the updated `supabase/schema.sql` to add the avatar URL field, public `avatars` bucket, and upload policies.
- Profile pictures are uploaded to Supabase Storage. Each signed-in user can upload only inside their own user-ID folder.
- Voice chat uses browser microphone access and peer-to-peer WebRTC audio, with Supabase Realtime Broadcast for signaling. It requires HTTPS (GitHub Pages provides this), microphone permission, and a browser that supports WebRTC.
- Voice chat is an early mesh implementation intended for small friend groups, not large servers. Each participant connects directly to the others; connection quality can vary depending on networks and NAT/firewall settings. A TURN relay server may be needed for some networks and is not included in this free starter.

## Notes

- This is a working starter, not a finished Discord-scale platform.
- Supabase free projects may pause when inactive and have usage limits.
- Use a unique password; enable email confirmation or configure it according to your preferences.
- Row-level security limits direct messages to their participants and group messages to group members. Group creators add the selected members. Profile usernames are visible to signed-in users.
- Do not commit secrets. The browser config contains only the public anon/publishable key.


## Chat file attachments

The current build supports pasting screenshots with **Ctrl+V**, choosing multiple files with the **＋** button, and dropping files onto the message area. Images display an inline preview; other attachments appear as links. Files are limited to 20 MB each by default. The account username `xXGooberTheGuy02Xx` has a 200 MB per-file limit; this is enforced in the browser and by the Storage upload policy. Common active-content/executable file extensions are blocked by the browser UI.

Before using attachments, run `supabase/attachments.sql` in the Supabase SQL Editor. This is a separate, safe-to-run migration for existing projects: it creates a private `chat-files` Storage bucket and policies for direct-message participants and group members. (For a brand-new project, the full `schema.sql` also includes these policies.) Existing messages, groups, profile pictures, and voice chat remain in place.

After running the SQL, upload/commit the updated `index.html`, `public/index.html`, and the new `supabase/attachments.sql` to GitHub. Wait for GitHub Pages to redeploy, then hard-refresh the site (Ctrl+Shift+R).

Attachments are stored in a private bucket and served through temporary signed URLs. Keep your Supabase service-role key out of browser files; only the public publishable/anon key belongs in `config.js`.
