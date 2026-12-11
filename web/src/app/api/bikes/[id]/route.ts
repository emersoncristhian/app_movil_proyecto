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
    .prepare("select id, user_id, current_km from motorcycles where id = ?")
    .get(id) as { id: string; user_id: string; current_km: number } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Moto no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  try {
    const body = (await request.json()) as {
      brand?: string;
      model?: string;
      year?: number;
      plate?: string;
      photo_url?: string | null;
      current_km?: number;
      status?: string;
    };
    const now = new Date().toISOString();

    if (body.brand?.trim() || body.model?.trim() || body.plate?.trim() || typeof body.year === "number" || body.photo_url !== undefined) {
      db.prepare(
        `update motorcycles
         set brand = coalesce(?, brand),
             model = coalesce(?, model),
             year = coalesce(?, year),
             plate = coalesce(?, plate),
             photo_url = case when ? then ? else photo_url end,
             updated_at = ?
         where id = ?`,
      ).run(
        body.brand?.trim() || null,
        body.model?.trim() || null,
        typeof body.year === "number" && body.year >= 1950 ? Math.floor(body.year) : null,
        body.plate?.trim() || null,
        body.photo_url !== undefined ? 1 : 0,
        body.photo_url ?? null,
        now,
        id,
      );
    }

    if (typeof body.current_km === "number" && body.current_km >= 0) {
      const nextKm = Math.floor(body.current_km);
      db.prepare(
        "update motorcycles set current_km = ?, updated_at = ? where id = ?",
      ).run(nextKm, now, id);
      recalculateBikeAlerts(db, id, nextKm);
    }

    if (
      body.status === "Al día" ||
      body.status === "Revisión cercana" ||
      body.status === "Vencido"
    ) {
      db.prepare(
        "update motorcycles set status = ?, updated_at = ? where id = ?",
      ).run(body.status, now, id);
    }

    const updated = db
      .prepare("select * from motorcycles where id = ?")
      .get(id);
    return jsonResponse({ bike: updated });
  } catch {
    return jsonResponse({ error: "Error al actualizar moto." }, { status: 400 });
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
    .prepare("select id, user_id from motorcycles where id = ?")
    .get(id) as { id: string; user_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Moto no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && user.role !== "admin") {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from motorcycles where id = ?").run(id);
  return jsonResponse({ ok: true });
}
