import { site } from "@/lib/site";
import { PhoneFrame } from "./phone-frame";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

export function Screens() {
  return (
    <section id="pantallas" className="mx-auto max-w-6xl px-5 py-20">
      <SectionHeading
        eyebrow="Pantallas"
        title="Diseño pensado para el taller y la calle"
        subtitle="Interfaz oscura, clara y directa, optimizada para usarse hasta con las manos sucias."
      />

      <div className="mt-12 grid gap-x-6 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
        {site.screens.map((screen, index) => (
          <Reveal key={screen.src} delay={(index % 3) * 90}>
            <figure className="flex flex-col items-center text-center">
              <PhoneFrame
                src={screen.src}
                alt={`Pantalla: ${screen.title}`}
                className="w-full max-w-[260px]"
              />
              <figcaption className="mt-5">
                <div className="text-base font-bold">{screen.title}</div>
                <div className="mt-1 text-sm text-dim">{screen.desc}</div>
              </figcaption>
            </figure>
          </Reveal>
        ))}
      </div>
    </section>
  );
}
