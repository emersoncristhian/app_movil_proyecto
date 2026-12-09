import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import { users, type AdminUser } from "@/lib/admin-data";

const columns: Column<AdminUser>[] = [
  { key: "name", header: "Nombre", subKey: "email" },
  { key: "type", header: "Tipo", format: "badge" },
  { key: "motos", header: "Motos", align: "center", format: "number" },
  { key: "since", header: "Registro" },
  { key: "status", header: "Estado", format: "badge" },
];

export default function UsuariosPage() {
  const motociclistas = users.filter((user) => user.type === "Motociclista").length;
  const talleres = users.filter((user) => user.type === "Taller").length;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Usuarios"
        subtitle={`${users.length} cuentas · ${motociclistas} motociclistas · ${talleres} talleres`}
      >
        <button
          type="button"
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name="plus" className="h-4 w-4" />
            Nuevo usuario
          </span>
        </button>
      </PageHeader>

      <DataTable
        rows={users}
        columns={columns}
        searchKeys={["name", "email", "type", "status"]}
        placeholder="Buscar por nombre o correo…"
      />
    </div>
  );
}
