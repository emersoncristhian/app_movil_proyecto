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
    if (!email) {
      return jsonResponse(
        { error: "Ingresa tu correo electrónico." },
        { status: 400 },
      );
    }

    const db = getDb();
    const user = db
      .prepare("select id, full_name, email from users where lower(email) = ?")
      .get(email) as { id: string; full_name: string; email: string } | undefined;

    if (!user) {
      return jsonResponse({
        ok: true,
        message: "Si el correo existe, recibirás un código de recuperación.",
      });
    }

    const code = String(crypto.randomInt(100000, 999999));
    const expiresAt = new Date(Date.now() + 15 * 60 * 1000).toISOString();

    db.prepare("update password_resets set used = 1 where user_id = ?").run(
      user.id,
    );
    db.prepare(
      `insert into password_resets (id, user_id, code, expires_at, used)
       values (?, ?, ?, ?, 0)`,
    ).run(`rst-${crypto.randomUUID()}`, user.id, code, expiresAt);

    const resendKey = process.env.RESEND_API_KEY;
    const emailFrom = process.env.EMAIL_FROM || "MotoKm <noreply@motokm.app>";

    if (resendKey) {
      await fetch("https://api.resend.com/emails", {
        method: "POST",
        headers: {
          Authorization: `Bearer ${resendKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          from: emailFrom,
          to: [user.email],
          subject: "Código de recuperación MotoKm",
          text: `Hola ${user.full_name}, tu código de recuperación es: ${code} (válido por 15 minutos).`,
        }),
      });

      return jsonResponse({
        ok: true,
        message: "Código enviado a tu correo electrónico.",
      });
    }

    const isDev = process.env.NODE_ENV !== "production";
    console.info(`[MotoKm Password Reset] ${user.email} -> código: ${code}`);

    return jsonResponse({
      ok: true,
      message: isDev
        ? "Código generado (modo local sin SMTP)."
        : "Código generado. Configura RESEND_API_KEY para enviarlo por correo.",
      ...(isDev ? { dev_code: code } : {}),
    });
  } catch {
    return jsonResponse(
      { error: "No se pudo procesar la solicitud." },
      { status: 400 },
    );
  }
}
