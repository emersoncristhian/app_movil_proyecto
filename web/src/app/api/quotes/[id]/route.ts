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

  const { id } = await context.params;
  const db = getDb();
  const existing = db
    .prepare("select id, user_id from quotes where id = ?")
    .get(id) as { id: string; user_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Cotización no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  try {
    const body = (await request.json()) as { status?: string };
    if (
      body.status === "Nueva" ||
      body.status === "Enviada" ||
      body.status === "Cerrada"
    ) {
      db.prepare("update quotes set status = ? where id = ?").run(
        body.status,
        id,
      );
    }

    const updated = db.prepare("select * from quotes where id = ?").get(id);
    return jsonResponse({ quote: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar cotización." },
      { status: 400 },
    );
  }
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
    .prepare("select id, user_id from quotes where id = ?")
    .get(id) as { id: string; user_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Cotización no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from quotes where id = ?").run(id);
  return jsonResponse({ ok: true });
}
