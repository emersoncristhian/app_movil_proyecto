"use client";

import { useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";
import { PhoneFrame } from "./phone-frame";
import { SectionHeading } from "./section-heading";

export function ModulesExplorer() {
  const [active, setActive] = useState(0);
  const module = site.modules[active];

  return (
    <section id="modulos" className="border-y border-line/60 bg-base-2/40">
      <div className="mx-auto max-w-6xl px-5 py-20">
        <SectionHeading
          eyebrow="Módulos"
          title="Explora todo lo que puedes hacer"
          subtitle="Cinco módulos pensados para acompañarte desde el primer kilómetro hasta la próxima refacción."
        />

        <div className="mt-10 flex gap-2 overflow-x-auto pb-2">
          {site.modules.map((item, index) => {
            const isActive = index === active;
            return (
              <button
                key={item.n}
                type="button"
                onClick={() => setActive(index)}
                className={`flex shrink-0 items-center gap-2 rounded-xl border px-4 py-2.5 text-sm font-semibold transition-colors ${
                  isActive
                    ? "border-brand/60 bg-brand/12 text-brand"
                    : "border-line bg-panel text-muted hover:border-dim/60 hover:text-ink"
                }`}
              >
                <span className="text-[11px] font-bold opacity-70">
                  {item.n}
                </span>
                {item.title}
              </button>
            );
          })}
        </div>

        <div
          key={active}
          className="animate-fade-in mt-10 grid gap-12 lg:grid-cols-2 lg:items-center"
        >
          <div>
            <h3 className="text-2xl font-bold sm:text-3xl">{module.title}</h3>
            <p className="mt-3 text-base leading-relaxed text-muted">
              {module.desc}
            </p>

            <ul className="mt-7 space-y-3.5">
              {module.points.map((point) => (
                <li key={point} className="flex items-start gap-3">
                  <Icon
                    name="checkCircle"
                    className="mt-0.5 h-5 w-5 shrink-0 text-brand"
                  />
                  <span className="text-sm text-muted">{point}</span>
                </li>
              ))}
            </ul>

            <a
              href="#descargar"
              className="mt-8 inline-flex items-center gap-2 text-sm font-bold text-brand transition-colors hover:text-brand-light"
            >
              Ver en la app
              <Icon name="arrow" className="h-4 w-4" />
            </a>
          </div>

          <div className="flex justify-center lg:justify-end">
            <PhoneFrame
              src={module.screen}
              alt={`Módulo: ${module.title}`}
              className="w-full max-w-[280px]"
            />
          </div>
        </div>
      </div>
    </section>
  );
}
