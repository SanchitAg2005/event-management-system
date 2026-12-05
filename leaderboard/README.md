# Technika 2026 Live Leaderboard Website

A standalone, real-time festival leaderboard web dashboard completely decoupled from the mobile app and backend.

## Features
- **Two-Column Split**: Dedicated Boys (`♂`) and Girls (`♀`) ranking lists.
- **University / College Display**: Prominently shows the institution affiliation for every participant.
- **Rankings & Medals**: Gold (`🥇`), Silver (`🥈`), and Bronze (`🥉`) badges for top 3 positions.
- **Live Supabase Sync**: Connects directly to Supabase via `@supabase/supabase-js` with automatic 15-second polling for live projector displays.
- **Search & Filters**: Instant live filtering by participant name, university, or specific competition events.

## How to Run Locally

You can open `index.html` directly in any web browser, or serve it with any static HTTP server:

```bash
# Option 1: Using Python
cd "c:\Users\agarw\Downloads\technika registration v.2\leaderboard"
python -m http.server 3000

# Option 2: Using npx serve
npx serve .

# Option 3: Double-click index.html
```

## Hosting & Deployment
This is a 100% static project (HTML, CSS, JS). You can drag-and-drop the `leaderboard` folder directly onto:
- **Vercel**
- **Netlify**
- **GitHub Pages**
- **Cloudflare Pages**

