import { site } from "@/lib/site";
import { Icon } from "./icon";
import { Reveal } from "./reveal";
import { SectionHeading } from "./section-heading";

function Cell({ value }: { value: string | boolean }) {
  if (value === true) {
    return <Icon name="checkCircle" className="mx-auto h-5 w-5 text-brand" />;
  }
  if (value === false) {
    return <Icon name="x" className="mx-auto h-4 w-4 text-dim" />;
  }
  return <span className="text-xs text-muted">{value}</span>;
}

export function Comparison() {
  return (
    <section className="border-y border-line/60 bg-base-2/40">
      <div className="mx-auto max-w-4xl px-5 py-20">
        <SectionHeading
          eyebrow="Comparativa"
          title="MotoKm vs. la libreta de siempre"
          subtitle="Lo que antes se te olvidaba, ahora se te avisa solo."
        />

        <Reveal className="mt-12">
          <div className="overflow-hidden rounded-2xl border border-line bg-panel">
            <table className="w-full border-collapse text-sm">
              <thead>
                <tr className="border-b border-line">
                  <th className="px-4 py-4 text-left font-semibold text-muted sm:px-5">
                    &nbsp;
                  </th>
                  <th className="px-3 py-4 text-center font-bold text-brand sm:px-5">
                    MotoKm
                  </th>
                  <th className="px-3 py-4 text-center font-semibold text-dim sm:px-5">
                    Libreta
                  </th>
                </tr>
              </thead>
              <tbody>
                {site.comparison.map((row) => (
                  <tr
                    key={row.label}
                    className="border-b border-line/60 last:border-0"
                  >
                    <td className="px-4 py-4 text-muted sm:px-5">
                      {row.label}
                    </td>
                    <td className="px-3 py-4 text-center sm:px-5">
                      <Cell value={row.motokm} />
                    </td>
                    <td className="px-3 py-4 text-center sm:px-5">
                      <Cell value={row.libreta} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Reveal>
      </div>
    </section>
  );
}
