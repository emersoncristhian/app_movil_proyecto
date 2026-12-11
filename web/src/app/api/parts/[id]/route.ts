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
  if (!user || user.role !== "admin") {
    return jsonResponse({ error: "Requiere rol administrador." }, { status: 403 });
  }

  const { id } = await context.params;
  try {
    const body = (await request.json()) as { stock?: string };
    const db = getDb();
    if (body.stock === "En stock" || body.stock === "Bajo pedido") {
      db.prepare("update spare_parts set stock = ? where id = ?").run(
        body.stock,
        id,
      );
    }

    const updated = db.prepare("select * from spare_parts where id = ?").get(id);
    if (!updated) {
      return jsonResponse({ error: "Repuesto no encontrado." }, { status: 404 });
    }
    return jsonResponse({ part: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar repuesto." },
      { status: 400 },
    );
  }
}

export async function DELETE(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
) {
  const user = await getCurrentUser(request);
  if (!user || user.role !== "admin") {
    return jsonResponse({ error: "Requiere rol administrador." }, { status: 403 });
  }

  const { id } = await context.params;
  const db = getDb();
  db.prepare("delete from spare_parts where id = ?").run(id);
  return jsonResponse({ ok: true });
}
