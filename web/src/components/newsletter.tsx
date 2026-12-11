"use client";

import { useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";

export function Newsletter() {
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState<"idle" | "error" | "done">("idle");

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const valid = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
    if (!valid) {
      setStatus("error");
      return;
    }
    try {
      const res = await fetch("/api/newsletter", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email }),
      });
      setStatus(res.ok ? "done" : "error");
    } catch {
      setStatus("error");
    }
  }

  return (
    <section id="contacto" className="mx-auto max-w-6xl px-5 py-20">
      <div className="relative overflow-hidden rounded-3xl border border-line bg-panel p-8 sm:p-12">
        <div className="pointer-events-none absolute inset-0 bg-[radial-gradient(50%_120%_at_85%_0%,rgba(255,122,26,0.16),transparent_70%)]" />

        <div className="relative grid gap-10 lg:grid-cols-2 lg:items-center">
          <div>
            <span className="text-xs font-bold uppercase tracking-[0.24em] text-brand">
              Mantente al día
            </span>
            <h2 className="mt-3 text-3xl font-bold tracking-tight sm:text-4xl">
              Consejos y novedades en tu correo
            </h2>
            <p className="mt-4 max-w-lg text-muted">
              Recibe guías prácticas de mantenimiento y entérate de las nuevas
              funciones y talleres aliados de {site.name}.
            </p>
          </div>

          <div>
            {status === "done" ? (
              <div className="flex items-center gap-3 rounded-2xl border border-brand/40 bg-brand/10 px-5 py-4 text-brand">
                <Icon name="checkCircle" className="h-5 w-5 shrink-0" />
                <span className="text-sm font-semibold">
                  ¡Listo! Revisa tu correo para confirmar tu suscripción.
                </span>
              </div>
            ) : (
              <form
                onSubmit={handleSubmit}
                className="flex flex-col gap-3 sm:flex-row"
              >
                <div className="relative flex-1">
                  <Icon
                    name="mail"
                    className="pointer-events-none absolute left-3.5 top-1/2 h-5 w-5 -translate-y-1/2 text-brand"
                  />
                  <input
                    type="email"
                    value={email}
                    onChange={(event) => {
                      setEmail(event.target.value);
                      setStatus("idle");
                    }}
                    placeholder="tucorreo@ejemplo.com"
                    className={`w-full rounded-xl border bg-base py-3.5 pl-11 pr-4 text-sm outline-none transition-colors placeholder:text-dim ${
                      status === "error"
                        ? "border-red-500/70"
                        : "border-line focus:border-brand/60"
                    }`}
                  />
                </div>
                <button
                  type="submit"
                  className="glow-brand rounded-xl bg-brand-gradient px-6 py-3.5 text-sm font-bold text-[#160b00]"
                >
                  Suscribirme
                </button>
              </form>
            )}

            {status === "error" && (
              <p className="mt-2 text-xs text-red-400">
                Ingresa un correo electrónico válido.
              </p>
            )}
            <p className="mt-3 text-xs text-dim">
              Sin spam. Puedes darte de baja cuando quieras.
            </p>
          </div>
        </div>
      </div>
    </section>
  );
}
