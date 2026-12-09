import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { bikes, type AdminBike } from "@/lib/admin-data";

const columns: Column<AdminBike>[] = [
  { key: "brand", header: "Moto", subKey: "model" },
  { key: "year", header: "Año", align: "center", format: "number" },
  { key: "plate", header: "Placa" },
  { key: "owner", header: "Propietario" },
  { key: "km", header: "Kilometraje", align: "right", format: "km" },
  { key: "status", header: "Estado", format: "badge" },
];

export default function MotosPage() {
  const brands = new Set(bikes.map((bike) => bike.brand)).size;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Motos"
        subtitle={`${bikes.length} motos registradas · ${brands} marcas`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Agregar moto
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={bikes}
        columns={columns}
        searchKeys={["brand", "model", "plate", "owner"]}
        placeholder="Buscar por marca, modelo, placa…"
      />
    </div>
  );
}
