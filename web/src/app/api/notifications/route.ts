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
  const notifications = db
    .prepare(
      "select * from notifications where user_id = ? order by created_at desc",
    )
    .all(user.id);

  return jsonResponse({ notifications });
}

export async function PATCH(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as { id?: string; all?: boolean };
    const db = getDb();

    if (body.all) {
      db.prepare("update notifications set is_read = 1 where user_id = ?").run(
        user.id,
      );
    } else if (body.id) {
      db.prepare(
        "update notifications set is_read = 1 where id = ? and user_id = ?",
      ).run(body.id, user.id);
    }

    return jsonResponse({ ok: true });
  } catch {
    return jsonResponse(
      { error: "Error al actualizar notificaciones." },
      { status: 400 },
    );
  }
}
