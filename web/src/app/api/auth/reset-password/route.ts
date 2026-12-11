import type { NextRequest } from "next/server";
import { corsOptionsResponse, jsonResponse } from "@/lib/auth";
import { getDb, hashPassword } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST(request: NextRequest) {
  try {
    const body = (await request.json()) as {
      email?: string;
      code?: string;
      new_password?: string;
    };
    const email = body.email?.trim().toLowerCase() ?? "";
    const code = body.code?.trim() ?? "";
    const newPassword = body.new_password ?? "";

    if (!email || !code || newPassword.length < 6) {
      return jsonResponse(
        { error: "Correo, código y nueva contraseña (mín. 6 caracteres) requeridos." },
        { status: 400 },
      );
    }

    const db = getDb();
    const user = db
      .prepare("select id from users where lower(email) = ?")
      .get(email) as { id: string } | undefined;
    if (!user) {
      return jsonResponse({ error: "Código inválido o expirado." }, { status: 400 });
    }

    const reset = db
      .prepare(
        `select id, code, expires_at, used from password_resets
         where user_id = ? and used = 0
         order by created_at desc limit 1`,
      )
      .get(user.id) as
      | { id: string; code: string; expires_at: string; used: number }
      | undefined;

    if (
      !reset ||
      reset.code !== code ||
      new Date(reset.expires_at).getTime() < Date.now()
    ) {
      return jsonResponse(
        { error: "Código inválido o expirado." },
        { status: 400 },
      );
    }

    db.prepare("update users set password_hash = ? where id = ?").run(
      hashPassword(newPassword),
      user.id,
    );
    db.prepare("update password_resets set used = 1 where id = ?").run(reset.id);

    return jsonResponse({ ok: true, message: "Contraseña restablecida." });
  } catch {
    return jsonResponse(
      { error: "Error al restablecer contraseña." },
      { status: 400 },
    );
  }
}
