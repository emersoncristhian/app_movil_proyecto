import { site } from "@/lib/site";
import { Icon } from "./icon";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

export function Resources() {
  return (
    <section id="recursos" className="border-y border-line/60 bg-base-2/40">
      <div className="mx-auto max-w-6xl px-5 py-20">
        <SectionHeading
          eyebrow="Recursos"
          title="Guías para cuidar mejor tu moto"
          subtitle="Contenido práctico escrito para motociclistas, no para mecánicos."
        />

        <div className="mt-12 grid gap-5 md:grid-cols-3">
          {site.resources.map((resource, index) => (
            <Reveal key={resource.title} delay={index * 90} className="h-full">
              <article className="group flex h-full flex-col rounded-2xl border border-line bg-panel p-6 transition-colors hover:border-brand/50">
                <div className="flex items-center justify-between">
                  <span className="rounded-full border border-brand/40 bg-brand/10 px-3 py-1 text-[11px] font-bold text-brand">
                    {resource.tag}
                  </span>
                  <span className="flex items-center gap-1.5 text-xs text-dim">
                    <Icon name="clock" className="h-3.5 w-3.5" />
                    {resource.readTime}
                  </span>
                </div>

                <h3 className="mt-5 text-lg font-bold leading-snug transition-colors group-hover:text-brand">
                  {resource.title}
                </h3>
                <p className="mt-2 flex-1 text-sm leading-relaxed text-muted">
                  {resource.desc}
                </p>

                <span className="mt-5 inline-flex items-center gap-2 text-sm font-semibold text-brand">
                  Leer guía
                  <Icon name="arrow" className="h-4 w-4" />
                </span>
              </article>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}
