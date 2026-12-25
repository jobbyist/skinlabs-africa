/** Lets the functions in api/, written for Vercel's request and response objects, answer a normal web request. */

type Value = string | string[] | undefined;
interface Req {
  method: string;
  headers: Record<string, Value>;
  query: Record<string, Value>;
  cookies: Record<string, string>;
  body: unknown;
}
interface Res {
  status: (code: number) => Res;
  json: (body: unknown) => void;
  setHeader: (name: string, value: string | string[]) => void;
  end: () => void;
}

const decode = (value: string) => {
  try {
    return decodeURIComponent(value);
  } catch {
    return value;
  }
};

export function fromVercel(handler: (req: Req, res: Res) => unknown) {
  return async (request: Request): Promise<Response> => {
    const query: Record<string, Value> = {};
    const params = new URL(request.url).searchParams;
    for (const key of new Set(params.keys())) {
      const all = params.getAll(key);
      query[key] = all.length > 1 ? all : all[0];
    }
    const cookies: Record<string, string> = {};
    for (const part of (request.headers.get("cookie") ?? "").split(";")) {
      const at = part.indexOf("=");
      if (at > 0) cookies[part.slice(0, at).trim()] = decode(part.slice(at + 1).trim());
    }
    let body: unknown;
    if (request.method !== "GET" && request.method !== "HEAD") {
      const text = await request.text();
      body = text;
      if (text && request.headers.get("content-type")?.includes("application/json")) {
        try {
          body = JSON.parse(text);
        } catch {
          return Response.json({ ok: false, error: "Invalid JSON" }, { status: 400 });
        }
      }
    }

    const headers = new Headers();
    let status = 200;
    let payload: string | null = null;
    const res: Res = {
      status(code) {
        status = code;
        return res;
      },
      setHeader(name, value) {
        headers.delete(name);
        for (const one of Array.isArray(value) ? value : [value]) headers.append(name, one);
      },
      json(data) {
        if (!headers.has("content-type")) headers.set("content-type", "application/json; charset=utf-8");
        payload = JSON.stringify(data);
      },
      end() {},
    };
    try {
      await handler(
        { method: request.method, headers: Object.fromEntries(request.headers), query, cookies, body },
        res,
      );
    } catch (error) {
      console.error("api function failed", error instanceof Error ? error.message : error);
      return Response.json({ ok: false, error: "Something went wrong" }, { status: 500 });
    }
    return new Response(payload, { status, headers });
  };
}
