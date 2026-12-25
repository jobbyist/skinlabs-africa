/**
 * Makes .cloudflare/public, the files that Cloudflare serves for SkinLabs: the finished site in dist/ (all pages and
 * optimised pictures) and the live pages' own build files. The Cloudflare counterpart of assemble-vercel-output.ts.
 * It stops with an error where that script ships a lesser site, because a Cloudflare
 * deploy is started on purpose and must never quietly lose pages.
 */
import { cpSync, existsSync, mkdirSync, readdirSync, rmSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const dist = join(root, "dist");
const out = join(root, ".cloudflare", "public");

const need = (path: string, why: string) => {
  if (!existsSync(join(root, path))) throw new Error(`assemble-cloudflare-output: ${path} is missing. ${why}`);
};
need("dist/index.html", "The site build did not finish.");
need("dist/sw.js", "The service worker was not built.");
need("dist/about/index.html", "The pages for search engines were not made (scripts/prerender.ts).");
need("dist/reviews/index.html", "The pages for search engines were not all made (scripts/prerender.ts).");
need(".output/server/index.mjs", "The live-page server was not built (vite.tanstack-start.config.ts).");

rmSync(join(root, ".cloudflare"), { recursive: true, force: true });
mkdirSync(join(out, "assets"), { recursive: true });
cpSync(dist, out, { recursive: true });

let extra = 0;
const own = join(root, ".output", "public", "assets");
for (const name of existsSync(own) ? readdirSync(own) : []) {
  if (existsSync(join(out, "assets", name))) continue;
  cpSync(join(own, name), join(out, "assets", name));
  extra += 1;
}
console.log(`[assemble-cloudflare-output] .cloudflare/public ready, with ${extra} files of the live pages`);
