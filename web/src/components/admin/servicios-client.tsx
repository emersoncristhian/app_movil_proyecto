"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import type { AdminBike, AdminService } from "@/lib/admin-data";

const columns: Column<AdminService>[] = [
  { key: "bike", header: "Moto", subKey: "owner" },
  { key: "type", header: "Servicio" },
  { key: "date", header: "Fecha" },
  { key: "km", header: "Km", align: "right", format: "km" },
  { key: "cost", header: "Costo", align: "right", format: "money" },
  { key: "status", header: "Estado", format: "badge" },
];

export function ServiciosClient({
  services,
  bikes,
}: {
  services: AdminService[];
  bikes: AdminBike[];
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [bikeId, setBikeId] = useState(bikes[0]?.id ?? "");
  const [title, setTitle] = useState("Cambio de aceite");
  const [category, setCategory] = useState("Aceite");
  const [status, setStatus] = useState<"Completado" | "Revisión cercana" | "Vencido">("Completado");
  const [km, setKm] = useState(String(bikes[0]?.km ?? 0));
  const [cost, setCost] = useState("850");
  const [notes, setNotes] = useState("");
  const [saving, setSaving] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const pendientes = services.filter((s) => s.status === "Pendiente").length;
  const total = services.reduce((sum, s) => sum + s.cost, 0);

  async function completeService(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/services/${id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "Completado" }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deleteService(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/services/${id}`, { method: "DELETE" });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function handleSaveService(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!bikeId) {
      setError("Primero registra una moto para asociar el servicio.");
      return;
    }

    setSaving(true);
    try {
      const recordedKm = Number.parseInt(km, 10) || 0;
      const parsedCost = Number.parseFloat(cost) || 0;

      const res = await fetch("/api/services", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          motorcycle_id: bikeId,
          title: title.trim() || "Servicio general",
          category,
          status,
          due_km: recordedKm,
          recorded_km: recordedKm,
          cost: parsedCost,
          notes: notes.trim(),
        }),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo registrar el servicio.");
        return;
      }

      setNotes("");
      setOpen(false);
      router.refresh();
    } catch {
      setError("Error de conexión al registrar servicio.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Servicios"
        subtitle={`${services.length} registros · ${pendientes} pendientes · $${total.toLocaleString("es-MX")} facturado`}
      >
        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name={open ? "x" : "plus"} className="h-4 w-4" />
            {open ? "Cancelar" : "Registrar servicio"}
          </span>
        </button>
      </PageHeader>

      {open && (
        <form
          onSubmit={handleSaveService}
          className="space-y-4 rounded-2xl border border-line bg-panel p-5"
        >
          <h2 className="text-base font-bold">Nuevo servicio</h2>
          {error && (
            <p className="rounded-lg border border-red-400/30 bg-red-400/10 p-2.5 text-xs text-red-300">
              {error}
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-5">
            <select
              value={bikeId}
              onChange={(e) => setBikeId(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              {bikes.length === 0 ? (
                <option value="">Sin motos disponibles</option>
              ) : (
                bikes.map((b) => (
                  <option key={b.id} value={b.id}>
                    {b.brand} {b.model} ({b.plate})
                  </option>
                ))
              )}
            </select>
            <input
              placeholder="Servicio (ej. Cambio de aceite)"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <select
              value={category}
              onChange={(e) => setCategory(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              <option value="Aceite">Aceite</option>
              <option value="Frenos">Frenos</option>
              <option value="Bujías">Bujías</option>
              <option value="Otros">Otros</option>
            </select>
            <select
              value={status}
              onChange={(e) =>
                setStatus(
                  e.target.value as
                    | "Completado"
                    | "Revisión cercana"
                    | "Vencido",
                )
              }
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              <option value="Completado">Completado</option>
              <option value="Revisión cercana">Revisión cercana</option>
              <option value="Vencido">Vencido</option>
            </select>
            <div className="grid grid-cols-2 gap-2">
              <input
                type="number"
                placeholder="Km"
                value={km}
                onChange={(e) => setKm(e.target.value)}
                className="rounded-xl border border-line bg-base px-3 py-2.5 text-sm outline-none focus:border-brand/60"
              />
              <input
                type="number"
                step="0.01"
                placeholder="Costo"
                value={cost}
                onChange={(e) => setCost(e.target.value)}
                className="rounded-xl border border-line bg-base px-3 py-2.5 text-sm outline-none focus:border-brand/60"
              />
            </div>
          </div>
          <input
            placeholder="Notas adicionales (opcional)"
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            className="w-full rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
          />
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00] disabled:opacity-60"
            >
              {saving ? "Guardando..." : "Guardar servicio"}
            </button>
          </div>
        </form>
      )}

      <DataTable
        rows={services}
        columns={columns}
        searchKeys={["bike", "owner", "type", "status"]}
        placeholder="Buscar por moto, servicio o cliente…"
        filterKey="status"
        filterOptions={["Completado", "Pendiente"]}
        renderActions={(row) => (
          <>
            {row.status === "Pendiente" && (
              <button
                type="button"
                disabled={busyId === row.id}
                onClick={() => completeService(row.id)}
                className="rounded-lg border border-emerald-400/40 px-2.5 py-1 text-xs font-semibold text-emerald-300 transition-colors hover:bg-emerald-400/10 disabled:opacity-50"
              >
                Completar
              </button>
            )}
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => deleteService(row.id)}
              className="rounded-lg border border-red-400/30 px-2.5 py-1 text-xs font-semibold text-red-300 transition-colors hover:bg-red-400/10 disabled:opacity-50"
            >
              Eliminar
            </button>
          </>
        )}
      />
    </div>
  );
}
