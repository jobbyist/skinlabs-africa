#!/usr/bin/env bash
# The build for Cloudflare. Same steps as `npm run build`, but it ends with Cloudflare's output instead of Vercel's.
# The first four steps may fail without stopping the build, as on Vercel; the rest may not.
set -euo pipefail
cd "$(dirname "$0")/.."
export VITE_DEPLOY_TARGET=cloudflare

npm run types:fix
npm run sitemap || echo 'Sitemap generation failed, continuing build...'
npm run podcast-rss || echo 'Podcast RSS generation failed, continuing build...'
npm run search-index:check || echo 'Search index check failed, continuing build...'
npm run compress-images || echo 'Image compression failed, continuing with uncompressed pictures...'
npx vite build
npm run prerender
NITRO_PRESET=cloudflare_module npx vite build --config vite.tanstack-start.config.ts
bun run scripts/assemble-cloudflare-output.ts
