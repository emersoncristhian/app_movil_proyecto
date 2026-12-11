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
  const rows = isPartnerOrAdmin(user)
    ? db
        .prepare(
          `select s.*, u.full_name as client_name, u.email as client_email
           from sos_requests s join users u on u.id = s.user_id
           order by s.created_at desc`,
        )
        .all()
    : db
        .prepare(
          `select s.*, u.full_name as client_name, u.email as client_email
           from sos_requests s join users u on u.id = s.user_id
           where s.user_id = ? order by s.created_at desc`,
        )
        .all(user.id);

  return jsonResponse({ sos: rows });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      motorcycle_id?: string | null;
      bike_label?: string;
      issue_type?: string;
      notes?: string;
      lat?: number | null;
      lng?: number | null;
      location_label?: string;
    };

    const issueType = body.issue_type?.trim() || "Falla mecánica en ruta";
    const id = `sos-${crypto.randomUUID()}`;
    const now = new Date().toISOString();
    const db = getDb();

    let bikeLabel = body.bike_label?.trim() || "";
    if (!bikeLabel && body.motorcycle_id) {
      const moto = db
        .prepare("select brand, model, plate from motorcycles where id = ?")
        .get(body.motorcycle_id) as
        | { brand: string; model: string; plate: string }
        | undefined;
      if (moto) {
        bikeLabel = `${moto.brand} ${moto.model} (${moto.plate})`;
      }
    }

    db.prepare(
      `insert into sos_requests (id, user_id, motorcycle_id, bike_label, issue_type, notes, lat, lng, location_label, status, created_at)
       values (?, ?, ?, ?, ?, ?, ?, ?, ?, 'Abierta', ?)`,
    ).run(
      id,
      user.id,
      body.motorcycle_id || null,
      bikeLabel,
      issueType,
      body.notes?.trim() ?? "",
      typeof body.lat === "number" ? body.lat : null,
      typeof body.lng === "number" ? body.lng : null,
      body.location_label?.trim() ?? "",
      now,
    );

    db.prepare(
      `insert into notifications (id, user_id, motorcycle_id, title, description, type, is_read, created_at)
       values (?, ?, ?, ?, ?, 'alert', 0, ?)`,
    ).run(
      `notif-${crypto.randomUUID()}`,
      user.id,
      body.motorcycle_id || null,
      `SOS enviado: ${issueType}`,
      `Tu alerta de auxilio${bikeLabel ? ` para ${bikeLabel}` : ""} está visible para talleres cercanos.`,
      now,
    );

    const sos = db.prepare("select * from sos_requests where id = ?").get(id);
    emitRealtimeEvent("sos", "created");
    return jsonResponse({ sos }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al enviar solicitud SOS." },
      { status: 400 },
    );
  }
}
