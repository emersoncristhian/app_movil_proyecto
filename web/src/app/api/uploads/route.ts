import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import type { NextRequest } from "next/server";
import {
  corsOptionsResponse,
  getCurrentUser,
  jsonResponse,
} from "@/lib/auth";

const UPLOADS_DIR = path.join(process.cwd(), "data", "uploads");
const MAX_BYTES = 5 * 1024 * 1024;

export async function OPTIONS() {
  return corsOptionsResponse();
}

export async function POST(request: NextRequest) {
  const user = await getCurrentUser(request);
  if (!user) {
    return jsonResponse({ error: "No autenticado." }, { status: 401 });
  }

  try {
    const body = (await request.json()) as { data_url?: string; dataUrl?: string };
    const dataUrl = (body.data_url ?? body.dataUrl ?? "").trim();
    const match = dataUrl.match(/^data:image\/(jpeg|jpg|png|webp);base64,(.+)$/i);
    if (!match) {
      return jsonResponse(
        { error: "Formato de imagen inválido (usa JPG, PNG o WebP)." },
        { status: 400 },
      );
    }

    const ext = match[1].toLowerCase() === "jpeg" ? "jpg" : match[1].toLowerCase();
    const buffer = Buffer.from(match[2], "base64");
    if (buffer.length === 0 || buffer.length > MAX_BYTES) {
      return jsonResponse(
        { error: "La imagen supera el límite de 5 MB." },
        { status: 400 },
      );
    }

    fs.mkdirSync(UPLOADS_DIR, { recursive: true });
    const filename = `bike-${crypto.randomUUID()}.${ext}`;
    fs.writeFileSync(path.join(UPLOADS_DIR, filename), buffer);

    return jsonResponse({ url: `/api/uploads/${filename}` }, { status: 201 });
  } catch {
    return jsonResponse(
      { error: "No se pudo guardar la imagen." },
      { status: 400 },
    );
  }
}
