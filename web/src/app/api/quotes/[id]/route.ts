import crypto from "node:crypto";
import type { NextRequest } from "next/server";
import {
  corsOptionsResponse,
  getCurrentUser,
  isPartnerOrAdmin,
  jsonResponse,
} from "@/lib/auth";
import { getDb } from "@/lib/db";
import { emitRealtimeEvent } from "@/lib/events";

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
    .prepare("select id, user_id, part_name, best_price from quotes where id = ?")
    .get(id) as
    | { id: string; user_id: string; part_name: string; best_price: number }
    | undefined;

  if (!existing) {
    return jsonResponse({ error: "Cotización no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && !isPartnerOrAdmin(user)) {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  try {
    const body = (await request.json()) as {
      status?: string;
      response_price?: number;
      response_notes?: string;
      workshop_name?: string;
    };

    const nextStatus =
      body.status === "Nueva" ||
      body.status === "Enviada" ||
      body.status === "Cerrada"
        ? body.status
        : null;

    const responsePrice =
      typeof body.response_price === "number" && body.response_price >= 0
        ? body.response_price
        : null;

    if (responsePrice !== null) {
      const workshopName = body.workshop_name?.trim() || user.full_name;
      const notes = body.response_notes?.trim() ?? "";
      db.prepare(
        `update quotes
         set status = coalesce(?, 'Enviada'),
             best_price = ?,
             response_price = ?,
             response_notes = ?,
             workshop_name = ?
         where id = ?`,
      ).run(
        nextStatus ?? "Enviada",
        responsePrice,
        responsePrice,
        notes,
        workshopName,
        id,
      );

      db.prepare(
        `insert into notifications (id, user_id, title, description, type, is_read, created_at)
         values (?, ?, ?, ?, 'success', 0, ?)`,
      ).run(
        `notif-${crypto.randomUUID()}`,
        existing.user_id,
        `Respuesta de cotización: ${existing.part_name}`,
        `${workshopName} cotizó $${responsePrice.toFixed(0)} MXN${notes ? ` · ${notes}` : ""}.`,
        new Date().toISOString(),
      );
    } else if (nextStatus) {
      db.prepare("update quotes set status = ? where id = ?").run(nextStatus, id);
    }

    const updated = db.prepare("select * from quotes where id = ?").get(id);
    emitRealtimeEvent("quote", "updated");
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
  if (existing.user_id !== user.id && !isPartnerOrAdmin(user)) {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from quotes where id = ?").run(id);
  return jsonResponse({ ok: true });
}
