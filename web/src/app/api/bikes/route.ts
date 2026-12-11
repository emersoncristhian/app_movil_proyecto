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
            `select m.*, u.full_name as owner_name, u.email as owner_email
             from motorcycles m join users u on u.id = m.user_id
             order by m.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select m.*, u.full_name as owner_name, u.email as owner_email
             from motorcycles m join users u on u.id = m.user_id
             where m.user_id = ?
             order by m.created_at desc`,
          )
          .all(user.id);

  return jsonResponse({ bikes: rows });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      brand?: string;
      model?: string;
      year?: number;
      plate?: string;
      current_km?: number;
      photo_url?: string | null;
    };

    const brand = body.brand?.trim() ?? "";
    const model = body.model?.trim() ?? "";
    if (!brand || !model) {
      return jsonResponse(
        { error: "Marca y modelo son obligatorios." },
        { status: 400 },
      );
    }

    const year = Number(body.year) || 2024;
    const plate = body.plate?.trim() || "S/P";
    const currentKm = Math.max(0, Number(body.current_km) || 0);
    const photoUrl = body.photo_url?.trim() || null;
    const id = `bike-${crypto.randomUUID()}`;
    const now = new Date().toISOString();

    const db = getDb();
    db.prepare(
      `insert into motorcycles (id, user_id, brand, model, year, plate, current_km, status, photo_url, created_at, updated_at)
       values (?, ?, ?, ?, ?, ?, ?, 'Al día', ?, ?, ?)`,
    ).run(id, user.id, brand, model, year, plate, currentKm, photoUrl, now, now);

    const bike = db
      .prepare("select * from motorcycles where id = ?")
      .get(id);

    return jsonResponse({ bike }, { status: 201 });
  } catch {
    return jsonResponse({ error: "Error al guardar moto." }, { status: 400 });
  }
}
