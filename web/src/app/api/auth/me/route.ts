import type { NextRequest } from "next/server";
import {
  corsOptionsResponse,
  getCurrentUser,
  jsonResponse,
} from "@/lib/auth";
import { getDb, hashPassword, verifyPassword } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function GET(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }
  return jsonResponse({ user });
}

export async function PATCH(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      full_name?: string;
      email?: string;
      current_password?: string;
      new_password?: string;
    };

    const db = getDb();

    if (body.new_password !== undefined) {
      if (body.new_password.length < 6) {
        return jsonResponse(
          { error: "La nueva contraseña debe tener al menos 6 caracteres." },
          { status: 400 },
        );
      }
      const row = db
        .prepare("select password_hash from users where id = ?")
        .get(user.id) as { password_hash: string } | undefined;
      if (
        !row ||
        !body.current_password ||
        !verifyPassword(body.current_password, row.password_hash)
      ) {
        return jsonResponse(
          { error: "La contraseña actual es incorrecta." },
          { status: 400 },
        );
      }
      db.prepare("update users set password_hash = ? where id = ?").run(
        hashPassword(body.new_password),
        user.id,
      );
    }

    const nextName = body.full_name?.trim();
    const nextEmail = body.email?.trim().toLowerCase();

    if (nextEmail && nextEmail !== user.email.toLowerCase()) {
      const taken = db
        .prepare("select id from users where lower(email) = ? and id != ?")
        .get(nextEmail, user.id);
      if (taken) {
        return jsonResponse(
          { error: "Ese correo ya está en uso por otra cuenta." },
          { status: 409 },
        );
      }
    }

    if (nextName || nextEmail) {
      db.prepare(
        "update users set full_name = coalesce(?, full_name), email = coalesce(?, email) where id = ?",
      ).run(nextName || null, nextEmail || null, user.id);
    }

    const updated = db
      .prepare(
        "select id, full_name, email, account_type, role, status from users where id = ?",
      )
      .get(user.id);

    return jsonResponse({ user: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar perfil." },
      { status: 400 },
    );
  }
}
