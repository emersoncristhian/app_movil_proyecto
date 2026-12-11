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

export async function GET() {
  const db = getDb();
  const workshops = db
    .prepare(
      "select * from workshops where status = 'Verificado' order by rating desc, created_at desc",
    )
    .all();
  return jsonResponse({ workshops });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      name?: string;
      city?: string;
      category?: string;
      address?: string;
      phone?: string;
      has_parts?: boolean;
      lat?: number | null;
      lng?: number | null;
    };

    const name = body.name?.trim() ?? "";
    const address = body.address?.trim() ?? "";
    if (!name || !address) {
      return jsonResponse(
        { error: "Nombre y dirección son obligatorios." },
        { status: 400 },
      );
    }

    const lat =
      typeof body.lat === "number" && Number.isFinite(body.lat)
        ? body.lat
        : null;
    const lng =
      typeof body.lng === "number" && Number.isFinite(body.lng)
        ? body.lng
        : null;

    const id = `ws-${crypto.randomUUID()}`;
    const db = getDb();
    db.prepare(
      `insert into workshops (id, name, city, category, address, phone, rating, has_parts, open_now, status, lat, lng)
       values (?, ?, ?, ?, ?, ?, 4.7, ?, 1, 'Verificado', ?, ?)`,
    ).run(
      id,
      name,
      body.city?.trim() ?? "",
      body.category?.trim() || "Mecánica general",
      address,
      body.phone?.trim() ?? "",
      body.has_parts ? 1 : 0,
      lat,
      lng,
    );

    const workshop = db
      .prepare("select * from workshops where id = ?")
      .get(id);
    return jsonResponse({ workshop }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al guardar taller." },
      { status: 400 },
    );
  }
}
