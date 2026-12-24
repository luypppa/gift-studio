# Gift Studio — Multi-gift creator

A small Arabic admin dashboard for creating multiple digital gifts, each with its own public link. Each gift supports a countdown, recipient name, message, signature, ordered memories/photos, and optional music. The archive also includes `music_from_video.mp3`, extracted from the video you supplied; upload it in the music field when creating a gift if you want that soundtrack. The recipient needs no account.

## Important: setup is required before the app works

This package is a deployable starter. I cannot publish it into your accounts without you creating/authorizing the hosting and database projects. The free setup uses GitHub Pages + Supabase.

### 1) Create Supabase project
1. Create a free project at https://supabase.com.
2. In Project Settings → API, copy the Project URL and anon/public key.
3. Edit `config.js` and paste them into `url` and `anonKey`. Never use the `service_role` key in a browser app.

### 2) Create database and security rules
1. In Supabase → SQL Editor → New query, paste all of `schema.sql`, then Run.
2. In Supabase → Storage, create a bucket named exactly `gift-assets`.
3. Set the bucket to **Public** (public read is needed for images/audio on shared gift pages).
4. In Authentication → Users, create your own user with your email and a strong password. Disable public sign-ups in Auth settings if enabled. The app intentionally has login only.

The SQL enables Row Level Security: your account can manage its own gifts; visitors can read only published gifts and their memories. The public bucket means anyone who obtains a direct asset URL can view that asset; do not upload sensitive/private photos.

### 3) Publish free using GitHub Pages
1. Create a GitHub account and a new public repository (e.g. `gift-studio`).
2. Upload `index.html`, `config.js`, and `schema.sql` to the repository root.
3. Repository → Settings → Pages → Deploy from a branch → `main` → `/ (root)` → Save.
4. Wait for GitHub Pages to publish. Your dashboard URL will be `https://YOUR-USERNAME.github.io/gift-studio/`.

### 4) Create and share gifts
1. Open your site URL and sign in using the Supabase user you created.
2. Create a gift, add memories, upload images, and optionally upload an MP3 you have rights to use.
3. Click **Publish gift**.
4. Copy its independent link from the gift card. It will look like:
   `https://YOUR-USERNAME.github.io/gift-studio/?gift=gift-title-abcdef`
5. Send that link. The recipient sees the published gift and does not need to sign in.

## Notes / current limitations
- No payment or subscription is required for GitHub Pages or Supabase Free within their quotas/terms.
- Supabase Free projects may pause after a period of inactivity; quotas and plan limits can change.
- The countdown uses the date/time saved for each gift and the viewer's device clock.
- Uploads are stored in a public bucket so the recipient can load them. Do not use sensitive content.
- The public page is read-only. Only the authenticated owner sees the dashboard.
- This is a starter implementation; for stronger privacy and larger scale, use a server-side publishing flow and private object storage with signed URLs.
