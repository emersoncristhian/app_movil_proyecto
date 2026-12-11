"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import type { AdminWorkshop } from "@/lib/admin-data";

const columns: Column<AdminWorkshop>[] = [
  { key: "name", header: "Taller", subKey: "city" },
  { key: "specialty", header: "Especialidad" },
  { key: "rating", header: "Calificación", format: "rating" },
  { key: "parts", header: "Refacciones", align: "center", format: "bool" },
  { key: "status", header: "Estado", format: "badge" },
];

export function TalleresClient({ workshops }: { workshops: AdminWorkshop[] }) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [name, setName] = useState("");
  const [city, setCity] = useState("");
  const [category, setCategory] = useState("Mecánica general");
  const [address, setAddress] = useState("");
  const [phone, setPhone] = useState("");
  const [lat, setLat] = useState("");
  const [lng, setLng] = useState("");
  const [hasParts, setHasParts] = useState(true);
  const [saving, setSaving] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const verificados = workshops.filter((w) => w.status === "Verificado").length;

  async function toggleStatus(ws: AdminWorkshop) {
    setBusyId(ws.id);
    try {
      const next = ws.status === "Verificado" ? "Pendiente" : "Verificado";
      await fetch(`/api/workshops/${ws.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: next }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deleteWorkshop(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/workshops/${id}`, { method: "DELETE" });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  function fillMyGps() {
    if (!navigator.geolocation) {
      setError("Tu navegador no soporta geolocalización.");
      return;
    }
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        setLat(pos.coords.latitude.toFixed(6));
        setLng(pos.coords.longitude.toFixed(6));
      },
      () => {
        setError("No se pudo obtener tu ubicación GPS.");
      },
    );
  }

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!name.trim() || !address.trim()) {
      setError("Nombre y dirección son obligatorios.");
      return;
    }

    const parsedLat = Number.parseFloat(lat);
    const parsedLng = Number.parseFloat(lng);

    setSaving(true);
    try {
      const res = await fetch("/api/workshops", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: name.trim(),
          city: city.trim(),
          category: category.trim() || "Mecánica general",
          address: address.trim(),
          phone: phone.trim(),
          has_parts: hasParts,
          lat: Number.isFinite(parsedLat) ? parsedLat : null,
          lng: Number.isFinite(parsedLng) ? parsedLng : null,
        }),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo guardar taller.");
        return;
      }

      setName("");
      setCity("");
      setAddress("");
      setPhone("");
      setLat("");
      setLng("");
      setOpen(false);
      router.refresh();
    } catch {
      setError("Error de conexión al guardar taller.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Talleres"
        subtitle={`${workshops.length} talleres · ${verificados} verificados`}
      >
        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name={open ? "x" : "plus"} className="h-4 w-4" />
            {open ? "Cancelar" : "Nuevo taller"}
          </span>
        </button>
      </PageHeader>

      {open && (
        <form
          onSubmit={handleSave}
          className="space-y-4 rounded-2xl border border-line bg-panel p-5"
        >
          <h2 className="text-base font-bold">Registrar taller</h2>
          {error && (
            <p className="rounded-lg border border-red-400/30 bg-red-400/10 p-2.5 text-xs text-red-300">
              {error}
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            <input
              placeholder="Nombre del taller"
              value={name}
              onChange={(e) => setName(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Ciudad"
              value={city}
              onChange={(e) => setCity(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Especialidad (ej. Mecánica general)"
              value={category}
              onChange={(e) => setCategory(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Dirección"
              value={address}
              onChange={(e) => setAddress(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Teléfono"
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <label className="flex items-center gap-2.5 rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm text-muted">
              <input
                type="checkbox"
                checked={hasParts}
                onChange={(e) => setHasParts(e.target.checked)}
                className="h-4 w-4 accent-[#ff8a0a]"
              />
              Vende repuestos
            </label>
            <input
              type="number"
              step="any"
              placeholder="Latitud (ej. -14.908)"
              value={lat}
              onChange={(e) => setLat(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              step="any"
              placeholder="Longitud (ej. -70.131)"
              value={lng}
              onChange={(e) => setLng(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <button
              type="button"
              onClick={fillMyGps}
              className="rounded-xl border border-brand/40 bg-brand/10 px-3.5 py-2.5 text-sm font-semibold text-brand transition-colors hover:bg-brand/20"
            >
              Usar mi GPS actual
            </button>
          </div>
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00] disabled:opacity-60"
            >
              {saving ? "Guardando..." : "Guardar taller"}
            </button>
          </div>
        </form>
      )}

      <DataTable
        rows={workshops}
        columns={columns}
        searchKeys={["name", "city", "specialty", "status"]}
        placeholder="Buscar por taller, ciudad o especialidad…"
        filterKey="status"
        filterOptions={["Verificado", "Pendiente"]}
        renderActions={(row) => (
          <>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => toggleStatus(row)}
              className="rounded-lg border border-line px-2.5 py-1 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink disabled:opacity-50"
            >
              {row.status === "Verificado" ? "Pausar" : "Verificar"}
            </button>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => deleteWorkshop(row.id)}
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
