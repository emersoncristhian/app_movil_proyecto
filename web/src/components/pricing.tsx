"use client";

import { useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

export function Pricing() {
  const [yearly, setYearly] = useState(false);

  return (
    <section id="precios" className="mx-auto max-w-6xl px-5 py-20">
      <SectionHeading
        eyebrow="Precios"
        title="Planes para cada motociclista"
        subtitle="Empieza gratis. Sube a Pro cuando necesites más motos y funciones."
      />

      <div className="mt-8 flex flex-wrap items-center justify-center gap-3">
        <span
          className={`text-sm ${!yearly ? "font-semibold text-ink" : "text-dim"}`}
        >
          Mensual
        </span>
        <button
          type="button"
          role="switch"
          aria-checked={yearly}
          aria-label="Cambiar a facturación anual"
          onClick={() => setYearly((value) => !value)}
          className="relative h-7 w-12 rounded-full border border-line bg-panel"
        >
          <span
            className={`absolute top-0.5 h-5 w-5 rounded-full bg-brand-gradient transition-all duration-300 ${
              yearly ? "left-6" : "left-0.5"
            }`}
          />
        </button>
        <span
          className={`text-sm ${yearly ? "font-semibold text-ink" : "text-dim"}`}
        >
          Anual
        </span>
        <span className="rounded-full border border-brand/40 bg-brand/10 px-2.5 py-1 text-[11px] font-bold text-brand">
          Ahorra 2 meses
        </span>
      </div>

      <div className="mt-12 grid gap-6 lg:grid-cols-3">
        {site.plans.map((plan) => {
          const price = yearly ? plan.yearly : plan.monthly;
          const period =
            plan.monthly === 0 ? "para siempre" : yearly ? "/año" : "/mes";

          return (
            <Reveal key={plan.name} className="h-full">
              <div
                className={`relative flex h-full flex-col rounded-3xl border p-7 ${
                  plan.highlighted
                    ? "glow-brand border-brand/60 bg-panel"
                    : "border-line bg-panel/70"
                }`}
              >
                {plan.highlighted && (
                  <span className="absolute -top-3 left-7 rounded-full bg-brand-gradient px-3 py-1 text-[11px] font-bold text-[#160b00]">
                    Más popular
                  </span>
                )}

                <h3 className="text-lg font-bold">{plan.name}</h3>
                <p className="mt-1 text-sm text-muted">{plan.tagline}</p>

                <div className="mt-6 flex items-end gap-1.5">
                  <span className="text-4xl font-bold">
                    ${price.toLocaleString("es-MX")}
                  </span>
                  <span className="mb-1 text-sm text-dim">{period}</span>
                </div>

                <ul className="mt-7 space-y-3">
                  {plan.features.map((feature) => (
                    <li
                      key={feature}
                      className="flex items-start gap-3 text-sm text-muted"
                    >
                      <Icon
                        name="check"
                        className="mt-0.5 h-4 w-4 shrink-0 text-brand"
                      />
                      {feature}
                    </li>
                  ))}
                </ul>

                <a
                  href="#descargar"
                  className={`mt-8 block rounded-xl px-5 py-3 text-center text-sm font-bold transition-colors ${
                    plan.highlighted
                      ? "bg-brand-gradient text-[#160b00]"
                      : "border border-line bg-base text-ink hover:border-brand/50"
                  }`}
                >
                  {plan.cta}
                </a>
              </div>
            </Reveal>
          );
        })}
      </div>
    </section>
  );
}
