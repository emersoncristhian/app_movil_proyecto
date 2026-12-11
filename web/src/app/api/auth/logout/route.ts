import {
  AUTH_COOKIE,
  corsOptionsResponse,
  jsonResponse,
} from "@/lib/auth";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST() {
  const res = jsonResponse({ ok: true });
  res.cookies.set(AUTH_COOKIE, "", {
    httpOnly: true,
    sameSite: "lax",
    path: "/",
    maxAge: 0,
  });
  return res;
}
