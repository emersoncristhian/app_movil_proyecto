import { site } from "@/lib/site";

export function Brands() {
  const list = [...site.brands, ...site.brands];

  return (
    <section className="border-y border-line/60 bg-base-2/60">
      <div className="mx-auto max-w-6xl px-5 py-10">
        <p className="text-center text-xs font-bold uppercase tracking-[0.24em] text-dim">
          Sirve para todas las marcas y modelos
        </p>

        <div className="mask-fade-x relative mt-6 overflow-hidden">
          <div className="animate-marquee flex w-max gap-2.5">
            {list.map((brand, index) => (
              <span
                key={`${brand}-${index}`}
                className="whitespace-nowrap rounded-full border border-line bg-panel/70 px-4 py-2 text-sm text-muted"
              >
                {brand}
              </span>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
