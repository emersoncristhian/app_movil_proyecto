"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import type { AdminBike } from "@/lib/admin-data";

const columns: Column<AdminBike>[] = [
  { key: "brand", header: "Moto", subKey: "model" },
  { key: "year", header: "Año", align: "center", format: "number" },
  { key: "plate", header: "Placa" },
  { key: "owner", header: "Propietario" },
  { key: "km", header: "Kilometraje", align: "right", format: "km" },
  { key: "status", header: "Estado", format: "badge" },
];

export function MotosClient({ bikes }: { bikes: AdminBike[] }) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [brand, setBrand] = useState("");
  const [model, setModel] = useState("");
  const [year, setYear] = useState("2024");
  const [plate, setPlate] = useState("");
  const [km, setKm] = useState("0");
  const [saving, setSaving] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const brands = new Set(bikes.map((bike) => bike.brand)).size;

  async function addKm(bike: AdminBike, delta: number) {
    setBusyId(bike.id);
    try {
      await fetch(`/api/bikes/${bike.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ current_km: bike.km + delta }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deleteBike(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/bikes/${id}`, { method: "DELETE" });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function handleAddBike(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!brand.trim() || !model.trim()) {
      setError("Marca y modelo son obligatorios.");
      return;
    }

    setSaving(true);
    try {
      const res = await fetch("/api/bikes", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          brand: brand.trim(),
          model: model.trim(),
          year: Number.parseInt(year, 10) || 2024,
          plate: plate.trim() || "S/P",
          current_km: Number.parseInt(km, 10) || 0,
        }),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo guardar la moto.");
        return;
      }

      setBrand("");
      setModel("");
      setPlate("");
      setKm("0");
      setOpen(false);
      router.refresh();
    } catch {
      setError("Error de conexión al guardar moto.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Motos"
        subtitle={`${bikes.length} motos registradas · ${brands} marcas`}
      >
        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name={open ? "x" : "plus"} className="h-4 w-4" />
            {open ? "Cancelar" : "Agregar moto"}
          </span>
        </button>
      </PageHeader>

      {open && (
        <form
          onSubmit={handleAddBike}
          className="rounded-2xl border border-line bg-panel p-5 space-y-4"
        >
          <h2 className="text-base font-bold">Registrar nueva moto</h2>
          {error && (
            <p className="rounded-lg border border-red-400/30 bg-red-400/10 p-2.5 text-xs text-red-300">
              {error}
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-5">
            <input
              placeholder="Marca (ej. Yamaha)"
              value={brand}
              onChange={(e) => setBrand(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Modelo (ej. R6)"
              value={model}
              onChange={(e) => setModel(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              placeholder="Año"
              value={year}
              onChange={(e) => setYear(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Placa"
              value={plate}
              onChange={(e) => setPlate(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              placeholder="Kilometraje"
              value={km}
              onChange={(e) => setKm(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
          </div>
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00] disabled:opacity-60"
            >
              {saving ? "Guardando..." : "Guardar moto"}
            </button>
          </div>
        </form>
      )}

      <DataTable
        rows={bikes}
        columns={columns}
        searchKeys={["brand", "model", "plate", "owner"]}
        placeholder="Buscar por marca, modelo, placa…"
        filterKey="status"
        filterOptions={["Al día", "Revisión cercana", "Vencido"]}
        renderActions={(row) => (
          <>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => addKm(row, 500)}
              className="rounded-lg border border-line px-2.5 py-1 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink disabled:opacity-50"
            >
              +500 km
            </button>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => deleteBike(row.id)}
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
