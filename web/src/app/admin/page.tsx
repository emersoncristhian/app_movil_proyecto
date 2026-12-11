import Link from "next/link";
import { BarChart } from "@/components/admin/bar-chart";
import { PageHeader } from "@/components/admin/page-header";
import { StatCard } from "@/components/admin/stat-card";
import { Icon } from "@/components/icon";
import { getDashboardData } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

const primaryButton =
  "rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]";
const ghostButton =
  "inline-flex items-center gap-1.5 rounded-xl border border-line px-4 py-2.5 text-sm font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink";

const statusColor: Record<"Al día" | "Revisión cercana" | "Vencido", string> = {
  "Al día": "bg-emerald-400",
  "Revisión cercana": "bg-amber-400",
  Vencido: "bg-red-400",
};

export default async function AdminDashboard() {
  const {
    kpis,
    monthlyRegistrations,
    alerts,
    totalBikes,
    pendingAlertsCount,
    activity,
    topWorkshops,
  } = await getDashboardData();

  return (
    <div className="space-y-6">
      <PageHeader
        title="Panel"
        subtitle="Resumen general de la actividad en MotoKm"
      >
        <Link href="/admin/servicios" className={ghostButton}>
          <Icon name="history" className="h-4 w-4" />
          Ver servicios
        </Link>
        <Link href="/admin/motos" className={primaryButton}>
          Ver motos
        </Link>
      </PageHeader>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {kpis.map((kpi) => (
          <StatCard key={kpi.label} {...kpi} />
        ))}
      </div>

      <div className="grid gap-6 lg:grid-cols-[1.6fr_1fr]">
        <section className="rounded-2xl border border-line bg-panel p-5">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-base font-bold">Registros por mes</h2>
              <p className="text-xs text-dim">Motos registradas por mes</p>
            </div>
            <span className="inline-flex items-center gap-1.5 rounded-full border border-emerald-400/40 bg-emerald-400/12 px-3 py-1 text-xs font-semibold text-emerald-400">
              <Icon name="chart" className="h-3.5 w-3.5" />
              SQLite local
            </span>
          </div>
          <div className="mt-6">
            <BarChart data={monthlyRegistrations} />
          </div>
        </section>

        <section className="rounded-2xl border border-line bg-panel p-5">
          <h2 className="text-base font-bold">Alertas de mantenimiento</h2>
          <p className="text-xs text-dim">Estado de la flota registrada</p>

          <div className="mt-5 space-y-4">
            {alerts.map(({ status, count }) => {
              const pct =
                totalBikes > 0 ? Math.round((count / totalBikes) * 100) : 0;
              return (
                <div key={status}>
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-muted">{status}</span>
                    <span className="font-semibold">
                      {count} · {pct}%
                    </span>
                  </div>
                  <div className="mt-2 h-2 overflow-hidden rounded-full bg-base-2">
                    <div
                      className={`animate-grow h-full origin-left rounded-full ${statusColor[status]}`}
                      style={{ width: `${pct}%` }}
                    />
                  </div>
                </div>
              );
            })}
          </div>

          <div className="mt-6 rounded-xl border border-line bg-base-2 p-4">
            <p className="text-sm font-semibold">
              {pendingAlertsCount} motos con revisión cercana o vencida
            </p>
            <p className="mt-1 text-xs text-muted">
              Consulta el detalle en la sección de motos o servicios.
            </p>
            <Link
              href="/admin/motos"
              className="mt-3 inline-flex items-center gap-1.5 rounded-lg border border-brand/50 bg-brand/12 px-3 py-2 text-xs font-semibold text-brand transition-colors hover:bg-brand/20"
            >
              <Icon name="bike" className="h-3.5 w-3.5" />
              Revisar flota
            </Link>
          </div>
        </section>
      </div>

      <div className="grid gap-6 lg:grid-cols-[1.6fr_1fr]">
        <section className="rounded-2xl border border-line bg-panel p-5">
          <h2 className="text-base font-bold">Actividad reciente</h2>
          {activity.length === 0 ? (
            <p className="mt-4 text-sm text-dim">
              Aún no hay servicios registrados en la base de datos.
            </p>
          ) : (
            <ul className="mt-5 space-y-1">
              {activity.map((item) => (
                <li
                  key={item.id}
                  className="flex items-center gap-4 rounded-xl px-2 py-3 transition-colors hover:bg-base-2/60"
                >
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-brand/12 text-brand">
                    <Icon name={item.icon} className="h-4.5 w-4.5" />
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-sm font-semibold">
                      {item.title}
                    </div>
                    <div className="truncate text-xs text-dim">
                      {item.detail}
                    </div>
                  </div>
                  <span className="shrink-0 text-xs text-dim">{item.time}</span>
                </li>
              ))}
            </ul>
          )}
        </section>

        <section className="rounded-2xl border border-line bg-panel p-5">
          <h2 className="text-base font-bold">Talleres destacados</h2>
          <p className="text-xs text-dim">Talleres verificados en SQLite</p>

          {topWorkshops.length === 0 ? (
            <p className="mt-4 text-sm text-dim">
              No hay talleres cargados todavía.
            </p>
          ) : (
            <ul className="mt-5 space-y-3">
              {topWorkshops.map((workshop, index) => (
                <li
                  key={workshop.name}
                  className="flex items-center gap-3 rounded-xl border border-line bg-base-2 p-3"
                >
                  <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand-gradient text-sm font-bold text-[#160b00]">
                    {index + 1}
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="truncate text-sm font-semibold">
                      {workshop.name}
                    </div>
                    <div className="truncate text-xs text-dim">
                      {workshop.city}
                    </div>
                  </div>
                  <span className="inline-flex items-center gap-1 text-sm font-semibold text-amber-400">
                    <Icon name="star" filled className="h-3.5 w-3.5" />
                    {workshop.rating.toFixed(1)}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>
    </div>
  );
}
