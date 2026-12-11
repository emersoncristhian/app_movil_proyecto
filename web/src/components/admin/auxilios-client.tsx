"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import type { AdminSos } from "@/lib/admin-queries";

const columns: Column<AdminSos>[] = [
  { key: "issue", header: "Falla reportada", subKey: "bike" },
  { key: "client", header: "Motociclista" },
  { key: "location", header: "Ubicación GPS" },
  { key: "date", header: "Fecha" },
  { key: "status", header: "Estado", format: "badge" },
];

export function AuxiliosClient({ requests }: { requests: AdminSos[] }) {
  const router = useRouter();
  const [busyId, setBusyId] = useState<string | null>(null);

  const abiertas = requests.filter((r) => r.status === "Abierta").length;

  async function setStatus(id: string, status: "En camino" | "Resuelta") {
    setBusyId(id);
    try {
      await fetch(`/api/sos/${id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Auxilios SOS en ruta"
        subtitle={`${requests.length} solicitudes · ${abiertas} abiertas`}
      />

      <DataTable
        rows={requests}
        columns={columns}
        searchKeys={["issue", "client", "bike", "location", "status"]}
        placeholder="Buscar por falla, cliente o moto…"
        filterKey="status"
        filterOptions={["Abierta", "En camino", "Resuelta"]}
        renderActions={(row) => (
          <>
            {row.lat !== null && row.lng !== null && (
              <a
                href={`https://www.google.com/maps?q=${row.lat},${row.lng}`}
                target="_blank"
                rel="noreferrer"
                className="rounded-lg border border-brand/40 px-2.5 py-1 text-xs font-semibold text-brand transition-colors hover:bg-brand/10"
              >
                Ver mapa
              </a>
            )}
            {row.status === "Abierta" && (
              <button
                type="button"
                disabled={busyId === row.id}
                onClick={() => setStatus(row.id, "En camino")}
                className="rounded-lg border border-amber-400/40 px-2.5 py-1 text-xs font-semibold text-amber-300 transition-colors hover:bg-amber-400/10 disabled:opacity-50"
              >
                En camino
              </button>
            )}
            {row.status !== "Resuelta" && (
              <button
                type="button"
                disabled={busyId === row.id}
                onClick={() => setStatus(row.id, "Resuelta")}
                className="rounded-lg border border-emerald-400/40 px-2.5 py-1 text-xs font-semibold text-emerald-300 transition-colors hover:bg-emerald-400/10 disabled:opacity-50"
              >
                Resolver
              </button>
            )}
          </>
        )}
      />
    </div>
  );
}
