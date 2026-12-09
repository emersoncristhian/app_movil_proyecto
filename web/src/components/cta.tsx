import { site } from "@/lib/site";
import { StoreButtons } from "./store-buttons";

export function Cta() {
  return (
    <section id="descargar" className="mx-auto max-w-6xl px-5 pb-24">
      <div className="glow-brand relative overflow-hidden rounded-3xl border border-brand/40 bg-panel px-6 py-14 text-center sm:px-12">
        <div className="pointer-events-none absolute inset-0 bg-[radial-gradient(60%_120%_at_50%_-20%,rgba(255,122,26,0.28),transparent_70%)]" />
        <div className="relative">
          <h2 className="text-3xl font-bold tracking-tight sm:text-4xl">
            Empieza a cuidar tu moto hoy
          </h2>
          <p className="mx-auto mt-4 max-w-xl text-base text-muted">
            Descarga {site.name} gratis y ten el control total de tu
            mantenimiento, sin importar la marca ni el modelo.
          </p>
          <StoreButtons className="mt-8 justify-center" />
        </div>
      </div>
    </section>
  );
}
