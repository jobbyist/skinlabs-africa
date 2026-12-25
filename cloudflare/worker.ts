/**
 * SkinLabs' entry on Cloudflare Workers. `npm run build:cloudflare` makes the two things it needs: the TanStack Start
 * server in .output/server and the site's files in .cloudflare/public. Vercel never loads this file.
 */
// @ts-expect-error -- made by the build
import server from "../.output/server/index.mjs";
import adminAnalytics from "../api/admin-analytics";
import giphy from "../api/giphy";
import marketplaceAuth from "../api/marketplace-auth";
import rules from "../vercel.json";
import { createRouter } from "./routing";
import { fromVercel } from "./vercelHandler";

interface Env {
  ASSETS: { fetch: (request: Request) => Promise<Response> };
}

export default {
  fetch(request: Request, env: Env, ctx: unknown) {
    const route = createRouter({
      rules,
      assets: (r) => env.ASSETS.fetch(r),
      ssr: (r) => server.fetch(r, env, ctx),
      api: {
        "/api/admin-analytics": fromVercel(adminAnalytics),
        "/api/giphy": fromVercel(giphy),
        "/api/marketplace-auth": fromVercel(marketplaceAuth),
      },
    });
    return route(request);
  },
};
