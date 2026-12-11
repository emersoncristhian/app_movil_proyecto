import crypto from "node:crypto";
import type { NextRequest } from "next/server";
import { corsOptionsResponse, jsonResponse } from "@/lib/auth";
import { getDb } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST(request: NextRequest) {
  try {
    const body = (await request.json()) as { email?: string };
    const email = body.email?.trim().toLowerCase() ?? "";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return jsonResponse(
        { error: "Ingresa un correo electrónico válido." },
        { status: 400 },
      );
    }

    const db = getDb();
    db.prepare(
      `insert or ignore into newsletter_subscribers (id, email) values (?, ?)`,
    ).run(`sub-${crypto.randomUUID()}`, email);

    return jsonResponse({ ok: true, email }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "No se pudo registrar la suscripción." },
      { status: 400 },
    );
  }
}
