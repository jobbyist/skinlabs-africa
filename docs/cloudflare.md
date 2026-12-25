# Running SkinLabs on Cloudflare

SkinLabs runs on Vercel today. This page is for the planned move to Cloudflare Workers. Vercel ignores `cloudflare/`
and the `:cloudflare` scripts, so the live site does not change until the switch.

## How it works

- `npm run build:cloudflare` runs the same steps as the Vercel build, then puts the finished site in
  `.cloudflare/public` and the live-page server in `.output/server`. It stops if the pages for search engines were not
  made; the Vercel build carries on without them.
- `cloudflare/worker.ts` answers every page. `cloudflare/routing.ts` keeps Vercel's order (live articles and reviews,
  then files, then the app) and takes redirects and headers from `vercel.json`.
- The functions in `api/` are used as they are, through `cloudflare/vercelHandler.ts`.
- Payments, emails and all scheduled jobs run in Supabase and call Supabase, so they do not move.

## Settings

| When | Names |
| --- | --- |
| Building | `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_VAPID_PUBLIC_KEY`, `VITE_UNSPLASH_ACCESS_KEY`, `VITE_SKINLABS_CALENDLY_URL`, `VITE_FORMSPREE_BRAND_AMBASSADOR_ENDPOINT` |
| Running | `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `GIPHY_API_KEY` (or `VITE_GIPHY_API_KEY`), `MARKETPLACE_USERNAME`, `MARKETPLACE_PASSWORD`, `VERCEL_API_TOKEN`, `VERCEL_PROJECT_ID`, `VERCEL_TEAM_ID` |

Compare this list with the settings in the Vercel project before the switch: a name that is only there is not covered.

## Changes with the move

**Admin > Analytics:** page views and visitors come from Vercel Web Analytics, which stops counting when visitors no
longer reach Vercel. Export the history first, and choose what replaces it. The SkinLabs events on the same page come
from our own database and carry on.

## Before the switch, on the test address

- [ ] Home, a briefing, a review, an ingredient, a brand, a web story and `/sitemap.xml`: compare the page source with
      the live site (title, description, structured data).
- [ ] An old link redirects, an unknown address gives a 404, `/dashboard` opens the app.
- [ ] Sign up, sign in, run a Basic analysis, search a GIF in the forum, open the marketplace lock.
- [ ] Play a podcast and the SKYNN video on an iPhone, and skip ahead.
- [ ] Install the app and receive a push message.
- [ ] Payments: PayFast sandbox and PayPal, back to the site afterwards.

## The switch and the way back

1. DNS records, mail records included, are already copied and compared.
2. Point `skinlabs.co.za` at the Worker, and redirect `www` to it as today (permanent).
3. Repeat the list above. To go back, point the domain at Vercel; the project stays there until the owner says it can go.
