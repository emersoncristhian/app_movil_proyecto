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
    .prepare("select id, user_id, issue_type from sos_requests where id = ?")
    .get(id) as { id: string; user_id: string; issue_type: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Solicitud no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && !isPartnerOrAdmin(user)) {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  try {
    const body = (await request.json()) as {
      status?: string;
      responder_name?: string;
    };

    const nextStatus =
      body.status === "Abierta" ||
      body.status === "En camino" ||
      body.status === "Resuelta"
        ? body.status
        : null;

    const responder = body.responder_name?.trim() || user.full_name;
    if (nextStatus) {
      db.prepare(
        "update sos_requests set status = ?, responder_name = ? where id = ?",
      ).run(nextStatus, responder, id);

      if (nextStatus === "En camino" || nextStatus === "Resuelta") {
        db.prepare(
          `insert into notifications (id, user_id, title, description, type, is_read, created_at)
           values (?, ?, ?, ?, 'success', 0, ?)`,
        ).run(
          `notif-${crypto.randomUUID()}`,
          existing.user_id,
          nextStatus === "En camino"
            ? "¡Auxilio mecánico en camino!"
            : "Auxilio mecánico resuelto",
          `${responder} actualizó tu SOS (${existing.issue_type}) a: ${nextStatus}.`,
          new Date().toISOString(),
        );
      }
    }

    const updated = db
      .prepare("select * from sos_requests where id = ?")
      .get(id);
    emitRealtimeEvent("sos", "updated");
    return jsonResponse({ sos: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar SOS." },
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
    .prepare("select id, user_id from sos_requests where id = ?")
    .get(id) as { id: string; user_id: string } | undefined;

  if (!existing) {
    return jsonResponse({ error: "Solicitud no encontrada." }, { status: 404 });
  }
  if (existing.user_id !== user.id && !isPartnerOrAdmin(user)) {
    return jsonResponse({ error: "Sin permiso." }, { status: 403 });
  }

  db.prepare("delete from sos_requests where id = ?").run(id);
  return jsonResponse({ ok: true });
}
