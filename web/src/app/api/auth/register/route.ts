import crypto from "node:crypto";
import type { NextRequest } from "next/server";
import {
  AUTH_COOKIE,
  corsOptionsResponse,
  jsonResponse,
  signAuthToken,
} from "@/lib/auth";
import { getDb, hashPassword } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST(request: NextRequest) {
  try {
    const body = (await request.json()) as {
      full_name?: string;
      email?: string;
      password?: string;
      account_type?: string;
    };
    const fullName = body.full_name?.trim() ?? "";
    const email = body.email?.trim().toLowerCase() ?? "";
    const password = body.password ?? "";
    const accountType =
      body.account_type === "Taller" ? "Taller" : "Motociclista";

    if (!fullName || !email || password.length < 6) {
      return jsonResponse(
        { error: "Nombre, correo y contraseña (mín. 6 caracteres) requeridos." },
        { status: 400 },
      );
    }

    const db = getDb();
    const existing = db
      .prepare("select id from users where lower(email) = ?")
      .get(email);
    if (existing) {
      return jsonResponse(
        { error: "Ya existe una cuenta registrada con ese correo." },
        { status: 409 },
      );
    }

    const id = `usr-${crypto.randomUUID()}`;
    db.prepare(
      `insert into users (id, full_name, email, password_hash, account_type, role, status)
       values (?, ?, ?, ?, ?, 'user', 'Activo')`,
    ).run(id, fullName, email, hashPassword(password), accountType);

    const token = signAuthToken(id);
    const user = {
      id,
      full_name: fullName,
      email,
      account_type: accountType,
      role: "user",
      status: "Activo",
    };

    const res = jsonResponse({ token, user }, { status: 201 });
    res.cookies.set(AUTH_COOKIE, token, {
      httpOnly: true,
      sameSite: "lax",
      path: "/",
      maxAge: 60 * 60 * 24 * 7,
    });
    return res;
  } catch {
    return jsonResponse({ error: "Error al registrar usuario." }, { status: 400 });
  }
}
