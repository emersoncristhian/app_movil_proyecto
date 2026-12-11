import crypto from "node:crypto";
import { cookies } from "next/headers";
import { NextResponse, type NextRequest } from "next/server";
import { getDb } from "./db";

export const AUTH_COOKIE = "motokm_token";

const SESSION_SECRET =
  process.env.MOTOKM_SESSION_SECRET || "motokm-local-dev-secret-2026";

if (
  process.env.NODE_ENV === "production" &&
  !process.env.MOTOKM_SESSION_SECRET
) {
  console.warn(
    "[MotoKm] Define MOTOKM_SESSION_SECRET en producción para proteger las sesiones.",
  );
}

export type SessionUser = {
  id: string;
  full_name: string;
  email: string;
  account_type: "Motociclista" | "Taller";
  role: "user" | "admin";
  status: "Activo" | "Inactivo";
};

export function isPartnerOrAdmin(user: SessionUser | null): boolean {
  return Boolean(user && (user.role === "admin" || user.account_type === "Taller"));
}

type TokenPayload = {
  sub: string;
  exp: number;
};

export function signAuthToken(userId: string): string {
  const payload: TokenPayload = {
    sub: userId,
    exp: Date.now() + 7 * 24 * 60 * 60 * 1000,
  };
  const body = Buffer.from(JSON.stringify(payload)).toString("base64url");
  const sig = crypto
    .createHmac("sha256", SESSION_SECRET)
    .update(body)
    .digest("base64url");
  return `${body}.${sig}`;
}

export function verifyAuthToken(token: string | undefined): string | null {
  if (!token) return null;
  const parts = token.split(".");
  if (parts.length !== 2) return null;
  const [body, sig] = parts;
  const expectedSig = crypto
    .createHmac("sha256", SESSION_SECRET)
    .update(body)
    .digest("base64url");

  const sigBuf = Buffer.from(sig);
  const expectedBuf = Buffer.from(expectedSig);
  if (
    sigBuf.length !== expectedBuf.length ||
    !crypto.timingSafeEqual(sigBuf, expectedBuf)
  ) {
    return null;
  }

  try {
    const parsed = JSON.parse(
      Buffer.from(body, "base64url").toString("utf8"),
    ) as TokenPayload;
    if (!parsed.sub || typeof parsed.exp !== "number" || parsed.exp < Date.now()) {
      return null;
    }
    return parsed.sub;
  } catch {
    return null;
  }
}

export function getUserById(userId: string): SessionUser | null {
  const db = getDb();
  const user = db
    .prepare(
      "select id, full_name, email, account_type, role, status from users where id = ?",
    )
    .get(userId) as SessionUser | undefined;
  return user ?? null;
}

export async function getCurrentUser(
  request?: NextRequest,
): Promise<SessionUser | null> {
  let token: string | undefined;

  if (request) {
    const authHeader = request.headers.get("authorization");
    if (authHeader?.toLowerCase().startsWith("bearer ")) {
      token = authHeader.slice(7).trim();
    }
    if (!token) {
      token = request.cookies.get(AUTH_COOKIE)?.value;
    }
  } else {
    const cookieStore = await cookies();
    token = cookieStore.get(AUTH_COOKIE)?.value;
  }

  const userId = verifyAuthToken(token);
  if (!userId) return null;
  return getUserById(userId);
}

export function withCorsHeaders(response: NextResponse): NextResponse {
  response.headers.set("Access-Control-Allow-Origin", "*");
  response.headers.set(
    "Access-Control-Allow-Methods",
    "GET, POST, PATCH, DELETE, OPTIONS",
  );
  response.headers.set(
    "Access-Control-Allow-Headers",
    "Content-Type, Authorization",
  );
  return response;
}

export function jsonResponse(
  data: unknown,
  init?: { status?: number },
): NextResponse {
  return withCorsHeaders(NextResponse.json(data, init));
}

export function corsOptionsResponse(): NextResponse {
  return withCorsHeaders(new NextResponse(null, { status: 204 }));
}
