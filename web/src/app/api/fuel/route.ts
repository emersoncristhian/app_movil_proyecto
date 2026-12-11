import crypto from "node:crypto";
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

export async function GET(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  const db = getDb();
  const fuelLogs = db
    .prepare(
      `select f.*, m.brand, m.model
       from fuel_logs f
       join motorcycles m on m.id = f.motorcycle_id
       where f.user_id = ?
       order by f.fill_date desc, f.odometer_km desc`,
    )
    .all(user.id);

  return jsonResponse({ fuel_logs: fuelLogs });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      motorcycle_id?: string;
      odometer_km?: number;
      liters?: number;
      total_cost?: number;
      full_tank?: boolean;
      fill_date?: string;
      notes?: string;
    };

    const motorcycleId = body.motorcycle_id?.trim() ?? "";
    const db = getDb();
    const bike = db
      .prepare("select id, user_id, current_km from motorcycles where id = ?")
      .get(motorcycleId) as
      | { id: string; user_id: string; current_km: number }
      | undefined;

    if (!bike || (bike.user_id !== user.id && user.role !== "admin")) {
      return jsonResponse({ error: "Moto no encontrada." }, { status: 404 });
    }

    const odometerKm = Math.max(0, Math.floor(Number(body.odometer_km) || 0));
    const liters = Math.max(0.1, Number(body.liters) || 0);
    const totalCost = Math.max(0, Number(body.total_cost) || 0);
    const fillDate =
      body.fill_date?.trim() || new Date().toISOString().split("T")[0];
    const id = `fuel-${crypto.randomUUID()}`;
    const now = new Date().toISOString();

    db.prepare(
      `insert into fuel_logs (id, user_id, motorcycle_id, odometer_km, liters, total_cost, full_tank, fill_date, notes, created_at)
       values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    ).run(
      id,
      bike.user_id,
      bike.id,
      odometerKm,
      liters,
      totalCost,
      body.full_tank === false ? 0 : 1,
      fillDate,
      body.notes?.trim() ?? "",
      now,
    );

    if (odometerKm > bike.current_km) {
      db.prepare(
        "update motorcycles set current_km = ?, updated_at = ? where id = ?",
      ).run(odometerKm, now, bike.id);
      recalculateBikeAlerts(db, bike.id, odometerKm);
    }

    const fuelLog = db.prepare("select * from fuel_logs where id = ?").get(id);
    return jsonResponse({ fuel_log: fuelLog }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al registrar recarga de combustible." },
      { status: 400 },
    );
  }
}
