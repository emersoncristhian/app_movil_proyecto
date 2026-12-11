import type { NextRequest } from "next/server";
import {
  corsOptionsResponse,
  getCurrentUser,
  jsonResponse,
} from "@/lib/auth";
import { getDb } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function PATCH(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }
  if (user.role !== "admin") {
    return jsonResponse({ error: "Requiere rol administrador." }, { status: 403 });
  }

  const { id } = await context.params;
  try {
    const body = (await request.json()) as {
      status?: string;
      role?: string;
    };

    const db = getDb();
    if (body.status === "Activo" || body.status === "Inactivo") {
      db.prepare("update users set status = ? where id = ?").run(
        body.status,
        id,
      );
    }
    if (body.role === "user" || body.role === "admin") {
      db.prepare("update users set role = ? where id = ?").run(body.role, id);
    }

    const updated = db
      .prepare(
        "select id, full_name, email, account_type, role, status from users where id = ?",
      )
      .get(id);
    if (!updated) {
      return jsonResponse({ error: "Usuario no encontrado." }, { status: 404 });
    }
    return jsonResponse({ user: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar usuario." },
      { status: 400 },
    );
  }
}
