/**
 * Routing for SkinLabs on Cloudflare Workers. It follows the same order as the Vercel deployment
 * (scripts/assemble-vercel-output.ts) and reads the same redirects and headers from vercel.json, so both hosts answer
 * alike. Pure functions, tested in cloudflare/routing.test.ts. Vercel never loads this folder.
 */

interface HeaderRule {
  source: string;
  headers: { key: string; value: string }[];
}
interface RedirectRule {
  source: string;
  destination: string;
  permanent?: boolean;
}
export interface HostRules {
  headers: HeaderRule[];
  redirects: RedirectRule[];
}

export type Handler = (request: Request) => Promise<Response> | Response;

export interface RouterParts {
  rules: HostRules;
  /** A real file of the site, or a 404. */
  assets: Handler;
  /** The TanStack Start server: live content pages, sitemap.xml and the fallback to the app. */
  ssr: Handler;
  /** The functions in api/. */
  api: Record<string, Handler>;
}

/** Same lists as in scripts/assemble-vercel-output.ts; the test compares them. */
export const SSR_BEFORE_FILES = ["/briefings/", "/reviews/", "/web-stories/"];
export const SSR_AFTER_FILES = ["/ingredients/", "/spotlight/"];
export const SSR_EXACT = ["/sitemap.xml"];

/** vercel.json sources are regular expressions with `:name` for one path segment. */
const pattern = (source: string) => {
  const names: string[] = [];
  const body = source.replace(/:([a-z]\w*)/gi, (_, name: string) => {
    names.push(name);
    return "([^/]+)";
  });
  return { regex: new RegExp(`^${body}$`), names };
};

const oneSegment = (prefixes: string[], path: string) =>
  prefixes.some((prefix) => path.startsWith(prefix) && /^[^/]+$/.test(path.slice(prefix.length)));

export function redirectFor(rules: RedirectRule[], path: string): { to: string; status: number } | null {
  for (const rule of rules) {
    const { regex, names } = pattern(rule.source);
    const match = regex.exec(path);
    if (!match) continue;
    const to = names.reduce((url, name, i) => url.replace(`:${name}`, match[i + 1]), rule.destination);
    return { to, status: rule.permanent ? 308 : 307 };
  }
  return null;
}

/** All rules that match, later ones winning, as on Vercel. */
export function headersFor(rules: HeaderRule[], path: string): Map<string, string> {
  const out = new Map<string, string>();
  for (const rule of rules) {
    if (!pattern(rule.source).regex.test(path)) continue;
    for (const { key, value } of rule.headers) out.set(key.toLowerCase(), value);
  }
  return out;
}

/**
 * One part of a file. Safari only plays sound and video from hosts that can send a part, and Cloudflare's file service
 * always sends the whole file. Files there are at most 25 MB, so reading one into memory is fine.
 */
export async function partOf(response: Response, range: string | null): Promise<Response> {
  const match = /^bytes=(\d*)-(\d*)$/.exec(range?.trim() ?? "");
  if (response.status !== 200 || !match || (!match[1] && !match[2])) return response;
  const bytes = await response.arrayBuffer();
  const size = bytes.byteLength;
  const start = match[1] ? Number(match[1]) : Math.max(0, size - Number(match[2]));
  const end = match[1] && match[2] ? Math.min(Number(match[2]), size - 1) : size - 1;
  const headers = new Headers(response.headers);
  headers.set("accept-ranges", "bytes");
  if (start >= size || start > end) {
    headers.set("content-range", `bytes */${size}`);
    headers.delete("content-length");
    return new Response(null, { status: 416, headers });
  }
  headers.set("content-range", `bytes ${start}-${end}/${size}`);
  headers.set("content-length", String(end - start + 1));
  return new Response(bytes.slice(start, end + 1), { status: 206, headers });
}

const MEDIA = /\.(mp3|m4a|mp4)$/i;

export function createRouter({ rules, assets, ssr, api }: RouterParts): Handler {
  const answer = async (request: Request, path: string): Promise<{ response: Response; file: boolean }> => {
    const live = async (response: Promise<Response> | Response) => ({ response: await response, file: false });

    if (Object.hasOwn(api, path)) return live(api[path](request));
    // Only pages and files are left, and those are only read.
    if (request.method !== "GET" && request.method !== "HEAD") return live(ssr(request));
    if (oneSegment(SSR_BEFORE_FILES, path) || SSR_EXACT.includes(path)) return live(ssr(request));

    const file = await assets(request);
    if (file.status !== 404) {
      if (!MEDIA.test(path) || request.method !== "GET") return { response: file, file: true };
      return { response: await partOf(file, request.headers.get("range")), file: true };
    }
    if (oneSegment(SSR_AFTER_FILES, path)) return live(ssr(request));
    // An old tab asking for a chunk of a previous deploy: a fast 404 lets the app reload itself (chunkRecovery.ts).
    if (path.startsWith("/assets/")) return live(new Response("Not found", { status: 404, headers: { "cache-control": "no-store" } }));
    return live(ssr(request));
  };

  return async (request) => {
    const url = new URL(request.url);
    const path = url.pathname;
    const go = (to: string, status: number) =>
      new Response(null, { status, headers: { location: to + (to.includes("?") ? "" : url.search) } });

    if (path.length > 1 && path.endsWith("/")) {
      // Never "//host": that would leave the site.
      return go(`/${path.replace(/^\/+|\/+$/g, "")}`, 308);
    }
    const redirect = redirectFor(rules.redirects, path);
    if (redirect) return go(redirect.to, redirect.status);

    const { response, file } = await answer(request, path);
    // A copy, because some responses have headers that can't be changed.
    const headers = new Headers(response.headers);
    for (const [key, value] of headersFor(rules.headers, path)) {
      // A function that chose its own value keeps it; for a plain file the rule decides.
      if (file || !headers.has(key)) headers.set(key, value);
    }
    if (file && MEDIA.test(path)) headers.set("accept-ranges", "bytes");
    return new Response(response.body, { status: response.status, statusText: response.statusText, headers });
  };
}
