import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { services, type AdminService } from "@/lib/admin-data";

const columns: Column<AdminService>[] = [
  { key: "bike", header: "Moto", subKey: "owner" },
  { key: "type", header: "Servicio" },
  { key: "date", header: "Fecha" },
  { key: "km", header: "Km", align: "right", format: "km" },
  { key: "cost", header: "Costo", align: "right", format: "money" },
  { key: "status", header: "Estado", format: "badge" },
];

export default function ServiciosPage() {
  const pendientes = services.filter((service) => service.status === "Pendiente").length;
  const total = services.reduce((sum, service) => sum + service.cost, 0);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Servicios"
        subtitle={`${services.length} registros · ${pendientes} pendientes · $${total.toLocaleString("es-MX")} facturado`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Registrar servicio
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={services}
        columns={columns}
        searchKeys={["bike", "owner", "type", "status"]}
        placeholder="Buscar por moto, servicio o cliente…"
      />
    </div>
  );
}
