import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { parts, type AdminPart } from "@/lib/admin-data";

const columns: Column<AdminPart>[] = [
  { key: "name", header: "Repuesto", subKey: "category" },
  { key: "compatibility", header: "Compatibilidad" },
  { key: "priceFrom", header: "Desde", align: "right", format: "money" },
  { key: "priceTo", header: "Hasta", align: "right", format: "money" },
  { key: "stock", header: "Stock", format: "badge" },
];

export default function RepuestosPage() {
  const categories = new Set(parts.map((part) => part.category)).size;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Repuestos"
        subtitle={`${parts.length} repuestos · ${categories} categorías · compatibilidad universal`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Nuevo repuesto
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={parts}
        columns={columns}
        searchKeys={["name", "category", "compatibility", "stock"]}
        placeholder="Buscar por repuesto o categoría…"
      />
    </div>
  );
}
