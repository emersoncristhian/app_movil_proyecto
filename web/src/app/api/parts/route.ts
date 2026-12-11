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
  const parts = db
    .prepare("select * from spare_parts order by created_at desc")
    .all() as {
    id: string;
    name: string;
    category: string;
    compatibility: string;
    stock: string;
    created_at: string;
  }[];

  const offers = db
    .prepare("select * from store_offers order by price asc")
    .all() as {
    id: string;
    part_id: string;
    store_name: string;
    price: number;
    distance: string;
    in_stock: number;
    rating: number;
  }[];

  const offersByPart = new Map<string, typeof offers>();
  for (const offer of offers) {
    const list = offersByPart.get(offer.part_id) ?? [];
    list.push(offer);
    offersByPart.set(offer.part_id, list);
  }

  const result = parts.map((part) => ({
    ...part,
    store_offers: (offersByPart.get(part.id) ?? []).map((o) => ({
      ...o,
      in_stock: Boolean(o.in_stock),
    })),
  }));

  return jsonResponse({ parts: result });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      name?: string;
      category?: string;
      compatibility?: string;
      stock?: string;
      store_name?: string;
      price?: number;
    };

    const name = body.name?.trim() ?? "";
    if (!name) {
      return jsonResponse(
        { error: "El nombre del repuesto es obligatorio." },
        { status: 400 },
      );
    }

    const db = getDb();
    const partId = `part-${crypto.randomUUID()}`;
    const stock = body.stock === "Bajo pedido" ? "Bajo pedido" : "En stock";

    db.prepare(
      `insert into spare_parts (id, name, category, compatibility, stock)
       values (?, ?, ?, ?, ?)`,
    ).run(
      partId,
      name,
      body.category?.trim() || "Frenos",
      body.compatibility?.trim() || "Universal",
      stock,
    );

    const storeName = body.store_name?.trim();
    const price = Number(body.price) || 0;
    if (storeName && price > 0) {
      db.prepare(
        `insert into store_offers (id, part_id, store_name, price, distance, in_stock, rating)
         values (?, ?, ?, ?, '1.5 km', ?, 4.8)`,
      ).run(
        `off-${crypto.randomUUID()}`,
        partId,
        storeName,
        price,
        stock === "En stock" ? 1 : 0,
      );
    }

    const part = db
      .prepare("select * from spare_parts where id = ?")
      .get(partId);
    return jsonResponse({ part }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al guardar repuesto." },
      { status: 400 },
    );
  }
}
