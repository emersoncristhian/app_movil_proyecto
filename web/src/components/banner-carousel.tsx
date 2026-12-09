"use client";

import Image from "next/image";
import { useCallback, useEffect, useState } from "react";
import { site } from "@/lib/site";
import { Icon } from "./icon";

export function BannerCarousel() {
  const banners = site.banners;
  const total = banners.length;
  const [index, setIndex] = useState(0);
  const [paused, setPaused] = useState(false);

  const go = useCallback(
    (step: number) => setIndex((current) => (current + step + total) % total),
    [total],
  );

  useEffect(() => {
    if (paused) return;
    const id = setInterval(() => {
      setIndex((current) => (current + 1) % total);
    }, 2500);
    return () => clearInterval(id);
  }, [paused, total]);

  return (
    <section className="mx-auto max-w-7xl px-5 pt-6 sm:pt-10">
      <div
        className="group relative overflow-hidden rounded-3xl border border-line bg-panel"
        onMouseEnter={() => setPaused(true)}
        onMouseLeave={() => setPaused(false)}
      >
        <div
          className="flex transition-transform duration-700 ease-[cubic-bezier(0.22,1,0.36,1)]"
          style={{ transform: `translateX(-${index * 100}%)` }}
        >
          {banners.map((banner, i) => (
            <div key={banner.src} className="relative min-w-full">
              <div className="relative h-[320px] w-full sm:h-[440px] lg:h-[500px]">
                <Image
                  src={banner.src}
                  alt={banner.title}
                  fill
                  sizes="100vw"
                  priority={i === 0}
                  className="object-cover"
                />
              </div>

              <div className="absolute inset-0 bg-gradient-to-t from-base via-base/55 to-transparent" />
              <div className="absolute inset-0 bg-gradient-to-r from-base/95 via-base/45 to-transparent" />

              <div className="absolute inset-x-0 bottom-0 p-6 sm:p-10">
                <div className="max-w-xl">
                  <span className="inline-flex items-center gap-1.5 rounded-full border border-brand/40 bg-brand/12 px-3 py-1 text-xs font-semibold text-brand">
                    {banner.tag}
                  </span>
                  <h3 className="mt-3 text-2xl font-bold leading-tight tracking-tight sm:text-4xl">
                    {banner.title}
                  </h3>
                  <p className="mt-2 max-w-lg text-sm leading-relaxed text-muted sm:mt-3 sm:text-base">
                    {banner.desc}
                  </p>
                  <a
                    href={banner.href}
                    className="mt-5 inline-flex items-center gap-2 rounded-xl bg-brand-gradient px-5 py-3 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.04]"
                  >
                    {banner.cta}
                    <Icon name="arrow" className="h-4 w-4" />
                  </a>
                </div>
              </div>
            </div>
          ))}
        </div>

        <button
          type="button"
          onClick={() => go(-1)}
          aria-label="Anterior"
          className="absolute left-3 top-1/2 flex h-10 w-10 -translate-y-1/2 items-center justify-center rounded-full border border-line bg-base/70 text-ink opacity-0 backdrop-blur-md transition hover:border-brand/60 hover:text-brand group-hover:opacity-100 sm:left-5"
        >
          <Icon name="chevron" className="h-5 w-5 rotate-90" />
        </button>
        <button
          type="button"
          onClick={() => go(1)}
          aria-label="Siguiente"
          className="absolute right-3 top-1/2 flex h-10 w-10 -translate-y-1/2 items-center justify-center rounded-full border border-line bg-base/70 text-ink opacity-0 backdrop-blur-md transition hover:border-brand/60 hover:text-brand group-hover:opacity-100 sm:right-5"
        >
          <Icon name="chevron" className="h-5 w-5 -rotate-90" />
        </button>

        <div className="absolute bottom-4 right-5 flex items-center gap-2 sm:bottom-6 sm:right-8">
          {banners.map((banner, i) => (
            <button
              key={banner.src}
              type="button"
              onClick={() => setIndex(i)}
              aria-label={`Ir a la diapositiva ${i + 1}`}
              aria-current={i === index}
              className={`h-1.5 rounded-full transition-all duration-300 ${
                i === index ? "w-7 bg-brand" : "w-2.5 bg-white/40 hover:bg-white/70"
              }`}
            />
          ))}
        </div>
      </div>
    </section>
  );
}
