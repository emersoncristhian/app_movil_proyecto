import { site } from "@/lib/site";
import { Icon } from "./icon";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

export function Testimonials() {
  return (
    <section className="mx-auto max-w-6xl px-5 py-20">
      <SectionHeading
        eyebrow="Testimonios"
        title="Miles de motos ya están al día"
        subtitle="Motociclistas, motoclubs y talleres que dejaron atrás la libreta."
      />

      <div className="mt-12 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        {site.testimonials.map((item, index) => (
          <Reveal key={item.name} delay={(index % 3) * 90} className="h-full">
            <figure className="flex h-full flex-col rounded-2xl border border-line bg-panel p-6">
              <div className="flex gap-0.5">
                {Array.from({ length: 5 }).map((_, star) => (
                  <Icon
                    key={star}
                    name="star"
                    filled
                    className={`h-4 w-4 ${
                      star < item.rating ? "text-brand" : "text-line"
                    }`}
                  />
                ))}
              </div>

              <blockquote className="mt-4 flex-1 text-sm leading-relaxed text-muted">
                &ldquo;{item.quote}&rdquo;
              </blockquote>

              <figcaption className="mt-6 flex items-center gap-3 border-t border-line/60 pt-5">
                <span className="flex h-10 w-10 items-center justify-center rounded-full border border-brand/40 bg-brand/10 text-sm font-bold text-brand">
                  {item.initials}
                </span>
                <span>
                  <span className="block text-sm font-bold">{item.name}</span>
                  <span className="block text-xs text-dim">
                    {item.role} · {item.city}
                  </span>
                </span>
              </figcaption>
            </figure>
          </Reveal>
        ))}
      </div>
    </section>
  );
}
