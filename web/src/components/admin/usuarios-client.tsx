"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import type { AdminUser } from "@/lib/admin-data";

const columns: Column<AdminUser>[] = [
  { key: "name", header: "Nombre", subKey: "email" },
  { key: "type", header: "Tipo", format: "badge" },
  { key: "motos", header: "Motos", align: "center", format: "number" },
  { key: "since", header: "Registro" },
  { key: "status", header: "Estado", format: "badge" },
];

export function UsuariosClient({
  users,
  isAdmin,
}: {
  users: AdminUser[];
  isAdmin: boolean;
}) {
  const router = useRouter();
  const [busyId, setBusyId] = useState<string | null>(null);

  const motociclistas = users.filter((u) => u.type === "Motociclista").length;
  const talleres = users.filter((u) => u.type === "Taller").length;

  async function toggleStatus(user: AdminUser) {
    setBusyId(user.id);
    try {
      const next = user.status === "Activo" ? "Inactivo" : "Activo";
      await fetch(`/api/users/${user.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: next }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Usuarios"
        subtitle={`${users.length} cuentas · ${motociclistas} motociclistas · ${talleres} talleres`}
      />

      <DataTable
        rows={users}
        columns={columns}
        searchKeys={["name", "email", "type", "status"]}
        placeholder="Buscar por nombre o correo…"
        filterKey="status"
        filterOptions={["Activo", "Inactivo"]}
        renderActions={
          isAdmin
            ? (row) => (
                <button
                  type="button"
                  disabled={busyId === row.id}
                  onClick={() => toggleStatus(row)}
                  className="rounded-lg border border-line px-2.5 py-1 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink disabled:opacity-50"
                >
                  {row.status === "Activo" ? "Desactivar" : "Activar"}
                </button>
              )
            : undefined
        }
      />
    </div>
  );
}
