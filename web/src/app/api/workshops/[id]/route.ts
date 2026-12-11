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

export async function PATCH(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
) {
  const user = await getCurrentUser(request);
  if (!user || user.role !== "admin") {
    return jsonResponse({ error: "Requiere rol administrador." }, { status: 403 });
  }

  const { id } = await context.params;
  try {
    const body = (await request.json()) as {
      status?: string;
      open_now?: boolean;
      has_parts?: boolean;
    };

    const db = getDb();
    if (body.status === "Verificado" || body.status === "Pendiente") {
      db.prepare("update workshops set status = ? where id = ?").run(
        body.status,
        id,
      );
    }
    if (typeof body.open_now === "boolean") {
      db.prepare("update workshops set open_now = ? where id = ?").run(
        body.open_now ? 1 : 0,
        id,
      );
    }
    if (typeof body.has_parts === "boolean") {
      db.prepare("update workshops set has_parts = ? where id = ?").run(
        body.has_parts ? 1 : 0,
        id,
      );
    }

    const updated = db.prepare("select * from workshops where id = ?").get(id);
    if (!updated) {
      return jsonResponse({ error: "Taller no encontrado." }, { status: 404 });
    }
    return jsonResponse({ workshop: updated });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar taller." },
      { status: 400 },
    );
  }
}

export async function DELETE(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
) {
  const user = await getCurrentUser(request);
  if (!user || user.role !== "admin") {
    return jsonResponse({ error: "Requiere rol administrador." }, { status: 403 });
  }

  const { id } = await context.params;
  const db = getDb();
  db.prepare("delete from workshops where id = ?").run(id);
  return jsonResponse({ ok: true });
}
