import type { NextRequest } from "next/server";
import {
  corsOptionsResponse,
  getCurrentUser,
  jsonResponse,
} from "@/lib/auth";
import { getDb, recalculateBikeAlerts } from "@/lib/db";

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
    .prepare("select id, user_id, motorcycle_id from services where id = ?")
    .get(id) as { id: string; user_id: string; motorcycle_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Servicio no encontrado." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  try {
    const body = (await request.json()) as {
      title?: string;
      category?: string;
      status?: string;
      cost?: number;
      notes?: string;
      recorded_km?: number;
      due_km?: number;
    };

    const validStatus =
      body.status === "Al día" ||
      body.status === "Revisión cercana" ||
      body.status === "Vencido" ||
      body.status === "Completado"
        ? body.status
        : null;

    db.prepare(
      `update services
       set title = coalesce(?, title),
           category = coalesce(?, category),
           status = coalesce(?, status),
           cost = coalesce(?, cost),
           notes = coalesce(?, notes),
           recorded_km = coalesce(?, recorded_km),
           due_km = coalesce(?, due_km)
       where id = ?`,
    ).run(
      body.title?.trim() || null,
      body.category?.trim() || null,
      validStatus,
      typeof body.cost === "number" ? Math.max(0, body.cost) : null,
      body.notes !== undefined ? body.notes.trim() : null,
      typeof body.recorded_km === "number" ? Math.max(0, Math.floor(body.recorded_km)) : null,
      typeof body.due_km === "number" ? Math.max(0, Math.floor(body.due_km)) : null,
      id,
    );

    const bike = db
      .prepare("select current_km from motorcycles where id = ?")
      .get(existing.motorcycle_id) as { current_km: number } | undefined;
    if (bike) {
      recalculateBikeAlerts(db, existing.motorcycle_id, bike.current_km);
    }

    const updated = db.prepare("select * from services where id = ?").get(id);
    return jsonResponse({ service: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar servicio." },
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
    .prepare("select id, user_id, motorcycle_id from services where id = ?")
    .get(id) as { id: string; user_id: string; motorcycle_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Servicio no encontrado." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from services where id = ?").run(id);
  const bike = db
    .prepare("select current_km from motorcycles where id = ?")
    .get(existing.motorcycle_id) as { current_km: number } | undefined;
  if (bike) {
    recalculateBikeAlerts(db, existing.motorcycle_id, bike.current_km);
  }

  return jsonResponse({ ok: true });
}
