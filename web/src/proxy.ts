import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

function storeSlug(hostname: string, rootDomain: string) {
  const normalizedHost = hostname.toLowerCase().split(":")[0];
  const normalizedRoot = rootDomain.toLowerCase().replace(/^\.+|\.+$/g, "");
  if (!normalizedHost.endsWith(`.${normalizedRoot}`)) return null;
  const subdomain = normalizedHost.slice(0, -(normalizedRoot.length + 1));
  if (!subdomain || subdomain.includes(".") || ["www", "admin", "api"].includes(subdomain)) return null;
  return /^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$/.test(subdomain) ? subdomain : null;
}

export async function proxy(request: NextRequest) {
  let response = NextResponse.next({ request });
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (url && key) {
    const supabase = createServerClient(url, key, {
      cookies: {
        getAll: () => request.cookies.getAll(),
        setAll(cookies) {
          cookies.forEach(({ name, value }) => request.cookies.set(name, value));
          response = NextResponse.next({ request });
          cookies.forEach(({ name, value, options }) => response.cookies.set(name, value, options));
        },
      },
    });
    await supabase.auth.getUser();
  }

  const rootDomain = process.env.NEXT_PUBLIC_STORE_DOMAIN;
  if (rootDomain) {
    const slug = storeSlug(request.nextUrl.hostname, rootDomain);
    if (slug && !request.nextUrl.pathname.startsWith("/store/")) {
      const target = request.nextUrl.clone();
      target.pathname = `/store/${slug}`;
      const rewritten = NextResponse.rewrite(target, { request });
      response.cookies.getAll().forEach((cookie) => rewritten.cookies.set(cookie));
      return rewritten;
    }
  }
  return response;
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)"],
};
