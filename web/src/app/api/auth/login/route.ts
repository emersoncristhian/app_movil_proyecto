import type { NextRequest } from "next/server";
import {
  AUTH_COOKIE,
  corsOptionsResponse,
  jsonResponse,
  signAuthToken,
} from "@/lib/auth";
import { getDb, verifyPassword } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST(request: NextRequest) {
  try {
    const body = (await request.json()) as {
      email?: string;
      password?: string;
    };
    const email = body.email?.trim().toLowerCase() ?? "";
    const password = body.password ?? "";

    if (!email || !password) {
      return jsonResponse(
        { error: "Correo y contraseña requeridos." },
        { status: 400 },
      );
    }

    const db = getDb();
    const row = db
      .prepare(
        "select id, full_name, email, password_hash, account_type, role, status from users where lower(email) = ?",
      )
      .get(email) as
      | {
          id: string;
          full_name: string;
          email: string;
          password_hash: string;
          account_type: string;
          role: string;
          status: string;
        }
      | undefined;

    if (!row || !verifyPassword(password, row.password_hash)) {
      return jsonResponse(
        { error: "Correo o contraseña incorrectos." },
        { status: 401 },
      );
    }

    const token = signAuthToken(row.id);
    const user = {
      id: row.id,
      full_name: row.full_name,
      email: row.email,
      account_type: row.account_type,
      role: row.role,
      status: row.status,
    };

    const res = jsonResponse({ token, user });
    res.cookies.set(AUTH_COOKIE, token, {
      httpOnly: true,
      sameSite: "lax",
      path: "/",
      maxAge: 60 * 60 * 24 * 7,
    });
    return res;
  } catch {
    return jsonResponse({ error: "Solicitud inválida." }, { status: 400 });
  }
}
