"use client";

import { useEffect, useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";
import { PhoneFrame } from "./phone-frame";
import { StoreButtons } from "./store-buttons";

const screens = [
  { src: "/screens/03-home-alertas.svg", label: "Alertas" },
  { src: "/screens/04-garage-listado.svg", label: "Garage" },
  { src: "/screens/09-mapa-talleres.svg", label: "Talleres" },
  { src: "/screens/12-precios-tiendas.svg", label: "Repuestos" },
];

export function Hero() {
  const [active, setActive] = useState(0);
  const [paused, setPaused] = useState(false);

  useEffect(() => {
    if (paused) return;
    const id = setInterval(
      () => setActive((current) => (current + 1) % screens.length),
      4200,
    );
    return () => clearInterval(id);
  }, [paused]);

  return (
    <section id="top" className="relative overflow-hidden">
      <div className="animate-pulse-glow pointer-events-none absolute -top-40 right-[-10%] h-[520px] w-[520px] rounded-full bg-[radial-gradient(circle,rgba(255,122,26,0.22),transparent_70%)]" />
      <div className="pointer-events-none absolute bottom-[-25%] left-[-15%] h-[520px] w-[520px] rounded-full bg-[radial-gradient(circle,rgba(59,130,246,0.16),transparent_70%)]" />

      <div className="relative mx-auto grid max-w-6xl items-center gap-14 px-5 py-16 md:py-24 lg:grid-cols-2">
        <div>
          <span className="inline-flex items-center gap-2 rounded-full border border-brand/40 bg-brand/10 px-3 py-1 text-xs font-bold uppercase tracking-[0.18em] text-brand">
            <Icon name="sparkle" className="h-3.5 w-3.5" />
            Mantenimiento inteligente
          </span>

          <h1 className="mt-5 text-4xl font-bold leading-[1.05] tracking-tight sm:text-5xl lg:text-6xl">
            El mantenimiento de <span className="text-gradient">tu moto</span>,
            bajo control.
          </h1>

          <p className="mt-5 max-w-xl text-base leading-relaxed text-muted sm:text-lg">
            {site.description}
          </p>

          <StoreButtons className="mt-8" />

          <div className="mt-10 grid max-w-lg grid-cols-3 gap-4 border-t border-line pt-6">
            {site.heroStats.map((stat) => (
              <div key={stat.label}>
                <div className="text-gradient text-2xl font-bold">
                  {stat.value}
                </div>
                <div className="mt-1 text-xs leading-snug text-dim">
                  {stat.label}
                </div>
              </div>
            ))}
          </div>
        </div>

        <div
          className="relative flex justify-center lg:justify-end"
          onMouseEnter={() => setPaused(true)}
          onMouseLeave={() => setPaused(false)}
        >
          <PhoneFrame className="relative z-10 w-[280px] sm:w-[320px]">
            {screens.map((screen, index) => (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                key={screen.src}
                src={screen.src}
                alt={`Pantalla ${screen.label}`}
                width={390}
                height={844}
                className={`absolute inset-0 h-full w-full object-cover transition-opacity duration-700 ${
                  index === active ? "opacity-100" : "opacity-0"
                }`}
              />
            ))}
          </PhoneFrame>

          <div className="animate-float absolute -left-2 top-16 z-20 hidden rounded-2xl border border-line bg-panel/95 px-4 py-3 backdrop-blur sm:block">
            <div className="text-[10px] font-bold uppercase tracking-wider text-dim">
              Próximo servicio
            </div>
            <div className="mt-0.5 text-sm font-bold text-ink">
              Aceite en 320 km
            </div>
          </div>

          <div
            className="animate-float absolute -right-2 bottom-24 z-20 hidden rounded-2xl border border-line bg-panel/95 px-4 py-3 backdrop-blur sm:block"
            style={{ animationDelay: "1.5s" }}
          >
            <div className="text-[10px] font-bold uppercase tracking-wider text-dim">
              Estado
            </div>
            <div className="mt-0.5 flex items-center gap-1.5 text-sm font-bold text-brand">
              <span className="h-2 w-2 rounded-full bg-brand" />
              Revisión cercana
            </div>
          </div>

          <div className="mt-6 flex justify-center gap-2 lg:absolute lg:-bottom-8 lg:left-1/2 lg:-translate-x-1/2">
            {screens.map((screen, index) => (
              <button
                key={screen.label}
                type="button"
                onClick={() => setActive(index)}
                aria-label={`Ver ${screen.label}`}
                className={`h-2 rounded-full transition-all ${
                  index === active
                    ? "w-6 bg-brand-gradient"
                    : "w-2 bg-line hover:bg-dim"
                }`}
              />
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
