import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import rules from "../vercel.json";
import { createRouter, headersFor, redirectFor, SSR_AFTER_FILES, SSR_BEFORE_FILES, SSR_EXACT, type Handler } from "./routing";
import { fromVercel } from "./vercelHandler";

const read = (path: string) => readFileSync(new URL(path, import.meta.url), "utf8");
const FILES = new Set(["/", "/about", "/ingredients/checker", "/ep1skinlabs.mp3", "/assets/app-1.js", "/sitemap.xml", "/reviews/stale"]);

const assets: Handler = (r) => {
  const { pathname } = new URL(r.url);
  return FILES.has(pathname)
    ? new Response("file", { headers: { "cache-control": "public, max-age=0, must-revalidate" } })
    : new Response(null, { status: 404 });
};
const router = createRouter({
  rules,
  assets,
  ssr: (r) => new Response(`ssr ${r.method}`, { headers: { "x-from": "ssr" } }),
  api: { "/api/giphy": () => new Response("api", { headers: { "cache-control": "private, no-store" } }) },
});
const get = (path: string, init?: RequestInit) => router(new Request(`https://skinlabs.test${path}`, init));
const body = async (path: string) => (await get(path)).text();

describe("Cloudflare routing answers like Vercel", () => {
  test("the live-page lists match scripts/assemble-vercel-output.ts", () => {
    const source = read("../scripts/assemble-vercel-output.ts");
    const list = (name: string) => JSON.parse(new RegExp(`const ${name} = (\\[[^\\]]*\\])`).exec(source)![1]) as string[];
    expect(SSR_BEFORE_FILES).toEqual(list("SSR_ROUTE_CONTENT_TYPES_PRE_FILESYSTEM"));
    expect(SSR_AFTER_FILES).toEqual(list("SSR_ROUTE_CONTENT_TYPES_POST_FILESYSTEM"));
    expect(SSR_EXACT).toEqual(list("SSR_EXACT_ROUTES_PRE_FILESYSTEM"));
  });

  test("pages: live content first, then files, then the app", async () => {
    expect(await body("/about")).toBe("file");
    expect(await body("/reviews/stale")).toBe("ssr GET"); // a stale file never hides a live review
    expect(await body("/sitemap.xml")).toBe("ssr GET");
    expect(await body("/ingredients/checker")).toBe("file"); // a real page next to the ingredient pages
    expect(await body("/ingredients/niacinamide")).toBe("ssr GET");
    expect(await body("/dashboard")).toBe("ssr GET");
    expect(await body("/api/giphy?q=x")).toBe("api");
    expect(await (await get("/about", { method: "POST", body: "x" })).text()).toBe("ssr POST");
  });

  test("a missing build file is a fast 404, not the app", async () => {
    const res = await get("/assets/old-9.js");
    expect([res.status, res.headers.get("cache-control")]).toEqual([404, "no-store"]);
  });

  test("sound and video can be read in parts, which Safari needs", async () => {
    const part = async (range: string) => {
      const res = await get("/ep1skinlabs.mp3", { headers: { range } });
      return [res.status, res.headers.get("content-range"), await res.text()];
    };
    expect(await part("bytes=0-1")).toEqual([206, "bytes 0-1/4", "fi"]);
    expect(await part("bytes=2-")).toEqual([206, "bytes 2-3/4", "le"]);
    expect(await part("bytes=-1")).toEqual([206, "bytes 3-3/4", "e"]);
    expect(await part("bytes=9-")).toEqual([416, "bytes */4", ""]);
    expect((await part("bytes=0-1,2-3"))[0]).toBe(200);
    expect((await get("/ep1skinlabs.mp3")).headers.get("accept-ranges")).toBe("bytes");
    expect((await get("/about", { headers: { range: "bytes=0-1" } })).status).toBe(200);
  });

  test("every redirect in vercel.json works, keeps the query and never leaves the site", async () => {
    for (const rule of rules.redirects) {
      const path = rule.source.replace(":slug", "some-article");
      const res = await get(`${path}?utm_source=x`);
      expect([path, res.status, res.headers.get("location")]).toEqual([
        path,
        rule.permanent ? 308 : 307,
        `${rule.destination.replace(":slug", "some-article")}?utm_source=x`,
      ]);
    }
    expect((await get("/about/")).headers.get("location")).toBe("/about");
    expect((await get("//evil.example/")).headers.get("location")).toBe("/evil.example");
    expect(redirectFor(rules.redirects, "/reviews/anything")).toBeNull();
  });

  test("headers come from vercel.json; a function keeps its own cache rule", async () => {
    const page = await get("/about");
    expect(page.headers.get("cache-control")).toBe("public, max-age=0, s-maxage=120, stale-while-revalidate=604800");
    expect(page.headers.get("x-frame-options")).toBe("DENY");
    expect((await get("/ep1skinlabs.mp3")).headers.get("cache-control")).toBe("public, max-age=86400, stale-while-revalidate=2592000");
    const api = await get("/api/giphy");
    expect(api.headers.get("cache-control")).toBe("private, no-store");
    expect(api.headers.get("x-content-type-options")).toBe("nosniff");
  });
});

describe("functions written for Vercel", () => {
  test("get the same request and can answer with JSON, a status and cookies", async () => {
    let seen: unknown;
    const handler = fromVercel((req, res) => {
      seen = req;
      res.setHeader("Set-Cookie", ["a=1; Path=/", "b=2; Path=/"]);
      res.status(201).json({ ok: true });
    });
    const res = await handler(
      new Request("https://x.test/api/a?q=1&tag=a&tag=b", {
        method: "POST",
        headers: { "content-type": "application/json", cookie: "s=a%20b; bad=%", authorization: "Bearer t" },
        body: JSON.stringify({ username: "u" }),
      }),
    );
    expect(seen).toMatchObject({
      method: "POST",
      query: { q: "1", tag: ["a", "b"] },
      cookies: { s: "a b", bad: "%" },
      body: { username: "u" },
      headers: { authorization: "Bearer t" },
    });
    expect([res.status, await res.json(), res.headers.getSetCookie()]).toEqual([201, { ok: true }, ["a=1; Path=/", "b=2; Path=/"]]);
  });

  test("the marketplace lock works end to end", async () => {
    process.env.MARKETPLACE_USERNAME = "shop";
    process.env.MARKETPLACE_PASSWORD = "test-only";
    const lock = fromVercel((await import("../api/marketplace-auth")).default);
    const url = "https://x.test/api/marketplace-auth";
    const signIn = (password: string) =>
      lock(new Request(url, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ username: "shop", password }) }));
    expect((await signIn("wrong")).status).toBe(401);
    const ok = await signIn("test-only");
    expect(ok.status).toBe(200);
    const cookie = ok.headers.getSetCookie()[0].split(";")[0];
    expect((await lock(new Request(url, { headers: { cookie } }))).status).toBe(200);
    expect((await lock(new Request(url))).status).toBe(401);
    delete process.env.MARKETPLACE_USERNAME;
    delete process.env.MARKETPLACE_PASSWORD;
  });

  test("bad JSON is a 400 and a crash is a 500, never an unhandled error", async () => {
    const post = (body: string) => new Request("https://x.test/", { method: "POST", headers: { "content-type": "application/json" }, body });
    expect((await fromVercel(() => {})(post("{"))).status).toBe(400);
    const crash = fromVercel(() => {
      throw new Error("boom");
    });
    expect((await crash(post("{}"))).status).toBe(500);
  });
});
