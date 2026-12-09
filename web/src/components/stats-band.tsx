import { site } from "@/lib/site";
import { Counter } from "./counter";
import { Reveal } from "./reveal";

export function StatsBand() {
  return (
    <section className="mx-auto max-w-6xl px-5 py-16">
      <Reveal>
        <div className="grid gap-8 rounded-3xl border border-line bg-panel p-8 sm:grid-cols-2 sm:p-10 lg:grid-cols-4">
          {site.statsBand.map((stat) => (
            <div key={stat.label} className="text-center">
              <div className="text-gradient text-4xl font-bold">
                <Counter
                  value={stat.value}
                  decimals={stat.decimals}
                  prefix={stat.prefix}
                  suffix={stat.suffix}
                />
              </div>
              <div className="mt-2 text-sm text-muted">{stat.label}</div>
            </div>
          ))}
        </div>
      </Reveal>
    </section>
  );
}
