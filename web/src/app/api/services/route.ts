import crypto from "node:crypto";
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

export async function GET(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  const db = getDb();
  const rows =
    user.role === "admin"
      ? db
          .prepare(
            `select s.*, m.brand, m.model, m.current_km as bike_current_km, u.full_name as owner_name
             from services s
             join motorcycles m on m.id = s.motorcycle_id
             join users u on u.id = s.user_id
             order by s.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select s.*, m.brand, m.model, m.current_km as bike_current_km, u.full_name as owner_name
             from services s
             join motorcycles m on m.id = s.motorcycle_id
             join users u on u.id = s.user_id
             where s.user_id = ?
             order by s.created_at desc`,
          )
          .all(user.id);

  return jsonResponse({ services: rows });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      motorcycle_id?: string;
      title?: string;
      category?: string;
      status?: string;
      due_km?: number;
      recorded_km?: number;
      cost?: number;
      service_date?: string;
      notes?: string;
    };

    const motorcycleId = body.motorcycle_id?.trim() ?? "";
    const db = getDb();
    const bike = db
      .prepare("select id, user_id, brand, model, current_km from motorcycles where id = ?")
      .get(motorcycleId) as
      | { id: string; user_id: string; brand: string; model: string; current_km: number }
      | undefined;

    if (!bike) {
      return jsonResponse(
        { error: "Moto no encontrada." },
        { status: 404 },
      );
    }
    if (bike.user_id !== user.id && user.role !== "admin") {
      return jsonResponse({ error: "Sin permiso." }, { status: 403 });
    }

    const title = body.title?.trim() || "Servicio general";
    const category = body.category?.trim() || "General";
    const status =
      body.status === "Al día" ||
      body.status === "Revisión cercana" ||
      body.status === "Vencido" ||
      body.status === "Completado"
        ? body.status
        : "Completado";

    const recordedKm = Math.max(0, Number(body.recorded_km) || 0);
    const dueKm = Math.max(0, Number(body.due_km) || recordedKm);
    const cost = Math.max(0, Number(body.cost) || 0);
    const serviceDate =
      body.service_date?.trim() || new Date().toISOString().split("T")[0];
    const notes = body.notes?.trim() ?? "";
    const id = `srv-${crypto.randomUUID()}`;
    const now = new Date().toISOString();

    db.prepare(
      `insert into services (id, user_id, motorcycle_id, title, category, status, due_km, recorded_km, cost, service_date, notes, created_at)
       values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    ).run(
      id,
      bike.user_id,
      bike.id,
      title,
      category,
      status,
      dueKm,
      recordedKm,
      cost,
      serviceDate,
      notes,
      now,
    );

    if (recordedKm > bike.current_km) {
      db.prepare(
        "update motorcycles set current_km = ?, updated_at = ? where id = ?",
      ).run(recordedKm, now, bike.id);
    }

    if (status === "Vencido" || status === "Revisión cercana") {
      db.prepare(
        "update motorcycles set status = ?, updated_at = ? where id = ?",
      ).run(status, now, bike.id);

      const isOverdue = status === "Vencido";
      db.prepare(
        `insert into notifications (id, user_id, motorcycle_id, title, description, type, is_read, created_at)
         values (?, ?, ?, ?, ?, ?, 0, ?)`,
      ).run(
        `notif-${crypto.randomUUID()}`,
        bike.user_id,
        bike.id,
        isOverdue ? `¡${title} vencido!` : `${title} próximo`,
        isOverdue
          ? `Tu ${bike.brand} ${bike.model} requiere atención en ${title}.`
          : `Próximo mantenimiento (${title}) programado a los ${dueKm} km.`,
        isOverdue ? "alert" : "warning",
        now,
      );
    }

    const service = db.prepare("select * from services where id = ?").get(id);
    return jsonResponse({ service }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al registrar servicio." },
      { status: 400 },
    );
  }
}
