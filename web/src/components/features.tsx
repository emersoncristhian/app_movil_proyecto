import { site } from "@/lib/site";
import { Icon } from "./icon";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

export function Features() {
  return (
    <section id="funciones" className="mx-auto max-w-6xl px-5 py-20">
      <SectionHeading
        eyebrow="Funciones"
        title="Todo lo que tu moto necesita"
        subtitle="Desde el kilometraje diario hasta la cotización de repuestos, en una sola app."
      />

      <div className="mt-12 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        {site.features.map((feature, index) => (
          <Reveal
            key={feature.title}
            delay={(index % 3) * 90}
            className="h-full"
          >
            <article className="group flex h-full flex-col rounded-2xl border border-line bg-panel p-6 transition-colors hover:border-brand/50">
              <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand/12 text-brand transition-transform group-hover:scale-110">
                <Icon name={feature.icon} className="h-5 w-5" />
              </span>
              <h3 className="mt-5 text-lg font-bold">{feature.title}</h3>
              <p className="mt-2 text-sm leading-relaxed text-muted">
                {feature.desc}
              </p>
            </article>
          </Reveal>
        ))}
      </div>
    </section>
  );
}
