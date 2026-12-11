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
  const documents = db
    .prepare(
      `select d.*, m.brand, m.model
       from bike_documents d
       left join motorcycles m on m.id = d.motorcycle_id
       where d.user_id = ?
       order by d.expires_on asc`,
    )
    .all(user.id);

  return jsonResponse({ documents });
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as {
      motorcycle_id?: string | null;
      doc_type?: string;
      doc_number?: string;
      expires_on?: string;
      notes?: string;
    };

    const docType = body.doc_type?.trim() || "SOAT";
    const expiresOn = body.expires_on?.trim() || "";
    if (!expiresOn) {
      return jsonResponse(
        { error: "La fecha de vencimiento es obligatoria." },
        { status: 400 },
      );
    }

    const id = `doc-${crypto.randomUUID()}`;
    const now = new Date().toISOString();
    const db = getDb();

    db.prepare(
      `insert into bike_documents (id, user_id, motorcycle_id, doc_type, doc_number, expires_on, notes, created_at)
       values (?, ?, ?, ?, ?, ?, ?, ?)`,
    ).run(
      id,
      user.id,
      body.motorcycle_id || null,
      docType,
      body.doc_number?.trim() ?? "",
      expiresOn,
      body.notes?.trim() ?? "",
      now,
    );

    // Alerta automática si vence en <= 15 días o ya venció
    const expDate = new Date(expiresOn);
    if (!Number.isNaN(expDate.getTime())) {
      const daysLeft = Math.ceil((expDate.getTime() - Date.now()) / 86400000);
      if (daysLeft <= 15) {
        db.prepare(
          `insert into notifications (id, user_id, motorcycle_id, title, description, type, is_read, created_at)
           values (?, ?, ?, ?, ?, ?, 0, ?)`,
        ).run(
          `notif-${crypto.randomUUID()}`,
          user.id,
          body.motorcycle_id || null,
          daysLeft < 0
            ? `Documento vencido: ${docType}`
            : `${docType} próximo a vencer`,
          daysLeft < 0
            ? `Tu ${docType} venció el ${expiresOn}.`
            : `Tu ${docType} vence en ${daysLeft} días (${expiresOn}).`,
          daysLeft < 0 ? "alert" : "warning",
          now,
        );
      }
    }

    const document = db
      .prepare("select * from bike_documents where id = ?")
      .get(id);
    return jsonResponse({ document }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "Error al guardar documento." },
      { status: 400 },
    );
  }
}
