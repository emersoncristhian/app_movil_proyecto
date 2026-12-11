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

export async function DELETE(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  const { id } = await context.params;
  const db = getDb();
  const existing = db
    .prepare("select id, user_id from fuel_logs where id = ?")
    .get(id) as { id: string; user_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Registro no encontrado." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from fuel_logs where id = ?").run(id);
  return jsonResponse({ ok: true });
}
