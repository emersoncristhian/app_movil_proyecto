"use client";

import { useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";
import { SectionHeading } from "./section-heading";

export function Faq() {
  const [open, setOpen] = useState<number | null>(0);

  return (
    <section id="faq" className="mx-auto max-w-3xl px-5 py-20">
      <SectionHeading
        eyebrow="Preguntas"
        title="Preguntas frecuentes"
        subtitle="¿No encuentras tu respuesta? Escríbenos con el formulario de abajo."
      />

      <div className="mt-10 overflow-hidden rounded-2xl border border-line bg-panel">
        {site.faq.map((item, index) => {
          const isOpen = open === index;
          return (
            <div
              key={item.q}
              className="border-b border-line/60 last:border-0"
            >
              <button
                type="button"
                onClick={() => setOpen(isOpen ? null : index)}
                aria-expanded={isOpen}
                className="flex w-full items-center justify-between gap-4 px-5 py-5 text-left"
              >
                <span
                  className={`text-sm font-semibold transition-colors sm:text-base ${
                    isOpen ? "text-brand" : "text-ink"
                  }`}
                >
                  {item.q}
                </span>
                <span
                  className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-lg border transition-colors ${
                    isOpen
                      ? "border-brand/50 bg-brand/12 text-brand"
                      : "border-line text-muted"
                  }`}
                >
                  <Icon name={isOpen ? "minus" : "plus"} className="h-4 w-4" />
                </span>
              </button>

              <div
                className={`grid transition-all duration-300 ease-out ${
                  isOpen
                    ? "grid-rows-[1fr] opacity-100"
                    : "grid-rows-[0fr] opacity-0"
                }`}
              >
                <div className="overflow-hidden">
                  <p className="px-5 pb-5 text-sm leading-relaxed text-muted">
                    {item.a}
                  </p>
                </div>
              </div>
            </div>
          );
        })}
      </div>
    </section>
  );
}
