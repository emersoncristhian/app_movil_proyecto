"use client";

import { useEffect, useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";
import { SectionHeading } from "./section-heading";

export function HowItWorks() {
  const [active, setActive] = useState(0);
  const [paused, setPaused] = useState(false);

  useEffect(() => {
    if (paused) return;
    const id = setInterval(
      () => setActive((current) => (current + 1) % site.steps.length),
      3600,
    );
    return () => clearInterval(id);
  }, [paused]);

  return (
    <section id="como-funciona" className="mx-auto max-w-6xl px-5 py-20">
      <SectionHeading
        eyebrow="Cómo funciona"
        title="Listo en cuatro pasos"
        subtitle="Sin instalaciones complejas ni conocimientos técnicos. Solo tú, tu moto y la app."
      />

      <div
        className="mt-12 grid gap-4 md:grid-cols-2 lg:grid-cols-4"
        onMouseEnter={() => setPaused(true)}
        onMouseLeave={() => setPaused(false)}
      >
        {site.steps.map((step, index) => {
          const isActive = index === active;
          return (
            <button
              key={step.n}
              type="button"
              onClick={() => setActive(index)}
              className={`rounded-2xl border p-6 text-left transition-colors ${
                isActive
                  ? "border-brand/50 bg-panel"
                  : "border-line bg-panel/60 hover:border-dim/50"
              }`}
            >
              <div className="flex items-center justify-between">
                <span className="text-gradient text-2xl font-bold">
                  {step.n}
                </span>
                {index < site.steps.length - 1 && (
                  <Icon
                    name="arrow"
                    className="hidden h-4 w-4 text-line lg:block"
                  />
                )}
              </div>

              <h3 className="mt-4 text-base font-bold">{step.title}</h3>
              <p className="mt-2 text-sm leading-relaxed text-muted">
                {step.desc}
              </p>

              <div className="mt-5 h-1 overflow-hidden rounded-full bg-line">
                <span
                  className={`block h-full bg-brand-gradient transition-all duration-700 ${
                    index <= active ? "w-full" : "w-0"
                  }`}
                />
              </div>
            </button>
          );
        })}
      </div>
    </section>
  );
}
