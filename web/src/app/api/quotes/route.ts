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

export async function GET(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  const db = getDb();
  const quotes = isPartnerOrAdmin(user)
    ? db
        .prepare(
          `select q.*, u.full_name as client_name, u.email as client_email
           from quotes q join users u on u.id = q.user_id
           order by q.created_at desc`,
        )
        .all()
    : db
        .prepare(
          `select q.*, u.full_name as client_name, u.email as client_email
           from quotes q join users u on u.id = q.user_id
           where q.user_id = ?
           order by q.created_at desc`,
        )
        .all(user.id);

  return jsonResponse({ quotes });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      part_id?: string | null;
      part_name?: string;
      stores_count?: number;
      best_price?: number;
      store_name?: string;
    };

    const partName = body.part_name?.trim() ?? "";
    if (!partName) {
      return jsonResponse(
        { error: "Selecciona o escribe un repuesto." },
        { status: 400 },
      );
    }

    const db = getDb();
    const id = `q-${crypto.randomUUID()}`;
    const bestPrice = Math.max(0, Number(body.best_price) || 0);
    const storesCount = Math.max(1, Number(body.stores_count) || 1);
    const now = new Date().toISOString();

    db.prepare(
      `insert into quotes (id, user_id, part_id, part_name, stores_count, best_price, status, created_at)
       values (?, ?, ?, ?, ?, ?, 'Nueva', ?)`,
    ).run(
      id,
      user.id,
      body.part_id || null,
      partName,
      storesCount,
      bestPrice,
      now,
    );

    if (body.store_name) {
      db.prepare(
        `insert into notifications (id, user_id, title, description, type, is_read, created_at)
         values (?, ?, ?, ?, 'success', 0, ?)`,
      ).run(
        `notif-${crypto.randomUUID()}`,
        user.id,
        `Cotización enviada: ${partName}`,
        `Solicitaste contacto con ${body.store_name} por $${bestPrice.toFixed(0)} MXN.`,
        now,
      );
    }

    const quote = db.prepare("select * from quotes where id = ?").get(id);
    emitRealtimeEvent("quote", "created");
    return jsonResponse({ quote }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al crear cotización." },
      { status: 400 },
    );
  }
}
