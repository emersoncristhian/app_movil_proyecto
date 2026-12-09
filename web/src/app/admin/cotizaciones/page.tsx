import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { quotes, type AdminQuote } from "@/lib/admin-data";

const columns: Column<AdminQuote>[] = [
  { key: "part", header: "Repuesto", subKey: "client" },
  { key: "stores", header: "Tiendas", align: "center", format: "number" },
  { key: "best", header: "Mejor precio", align: "right", format: "money" },
  { key: "date", header: "Fecha" },
  { key: "status", header: "Estado", format: "badge" },
];

export default function CotizacionesPage() {
  const nuevas = quotes.filter((quote) => quote.status === "Nueva").length;
  const ahorro = quotes.reduce((sum, quote) => sum + quote.best, 0);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Cotizaciones"
        subtitle={`${quotes.length} cotizaciones · ${nuevas} nuevas · $${ahorro.toLocaleString("es-MX")} en mejores precios`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Nueva cotización
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={quotes}
        columns={columns}
        searchKeys={["part", "client", "status"]}
        placeholder="Buscar por repuesto o cliente…"
      />
    </div>
  );
}
