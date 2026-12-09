import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { workshops, type AdminWorkshop } from "@/lib/admin-data";

const columns: Column<AdminWorkshop>[] = [
  { key: "name", header: "Taller", subKey: "city" },
  { key: "specialty", header: "Especialidad" },
  { key: "rating", header: "Calificación", format: "rating" },
  { key: "parts", header: "Refacciones", align: "center", format: "bool" },
  { key: "status", header: "Estado", format: "badge" },
];

export default function TalleresPage() {
  const verificados = workshops.filter(
    (workshop) => workshop.status === "Verificado",
  ).length;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Talleres"
        subtitle={`${workshops.length} talleres · ${verificados} verificados`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Nuevo taller
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={workshops}
        columns={columns}
        searchKeys={["name", "city", "specialty", "status"]}
        placeholder="Buscar por taller, ciudad o especialidad…"
      />
    </div>
  );
}
