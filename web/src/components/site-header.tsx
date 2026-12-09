"use client";

import { useEffect, useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";

export function SiteHeader() {
  const [scrolled, setScrolled] = useState(false);
  const [open, setOpen] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 10);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    document.body.style.overflow = open ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [open]);

  return (
    <header
      className={`sticky top-0 z-50 border-b transition-colors duration-300 ${
        scrolled
          ? "border-line/70 bg-base/85 backdrop-blur-xl"
          : "border-transparent"
      }`}
    >
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-5">
        <a href="#top" className="flex items-center gap-2.5">
          <span className="glow-brand flex h-9 w-9 items-center justify-center rounded-xl bg-brand-gradient text-[#160b00]">
            <Icon name="bike" className="h-5 w-5" />
          </span>
          <span className="text-lg font-bold tracking-tight">{site.name}</span>
        </a>

        <nav className="hidden items-center gap-7 lg:flex">
          {site.nav.map((item) => (
            <a
              key={item.href}
              href={item.href}
              className="text-sm text-muted transition-colors hover:text-ink"
            >
              {item.label}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-3">
          <a
            href="#descargar"
            className="glow-brand hidden rounded-xl bg-brand-gradient px-4 py-2 text-sm font-bold text-[#160b00] transition-transform hover:-translate-y-0.5 sm:inline-flex"
          >
            Descargar
          </a>
          <button
            type="button"
            onClick={() => setOpen(true)}
            aria-label="Abrir menú"
            className="flex h-10 w-10 items-center justify-center rounded-xl border border-line bg-panel text-ink lg:hidden"
          >
            <Icon name="menu" className="h-5 w-5" />
          </button>
        </div>
      </div>

      {open && (
        <div className="animate-fade-in fixed inset-0 z-50 bg-base/95 backdrop-blur-xl lg:hidden">
          <div className="flex h-16 items-center justify-between px-5">
            <span className="flex items-center gap-2.5">
              <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-gradient text-[#160b00]">
                <Icon name="bike" className="h-5 w-5" />
              </span>
              <span className="text-lg font-bold">{site.name}</span>
            </span>
            <button
              type="button"
              onClick={() => setOpen(false)}
              aria-label="Cerrar menú"
              className="flex h-10 w-10 items-center justify-center rounded-xl border border-line bg-panel"
            >
              <Icon name="x" className="h-5 w-5" />
            </button>
          </div>

          <nav className="flex flex-col gap-1 px-5 py-6">
            {site.nav.map((item) => (
              <a
                key={item.href}
                href={item.href}
                onClick={() => setOpen(false)}
                className="rounded-xl px-3 py-3 text-lg font-semibold text-muted transition-colors hover:bg-panel hover:text-ink"
              >
                {item.label}
              </a>
            ))}
            <a
              href="#descargar"
              onClick={() => setOpen(false)}
              className="glow-brand mt-4 rounded-xl bg-brand-gradient px-4 py-3 text-center text-base font-bold text-[#160b00]"
            >
              Descargar
            </a>
          </nav>
        </div>
      )}
    </header>
  );
}
