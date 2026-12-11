"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import type { AdminPart } from "@/lib/admin-data";

const columns: Column<AdminPart>[] = [
  { key: "name", header: "Repuesto", subKey: "category" },
  { key: "compatibility", header: "Compatibilidad" },
  { key: "priceFrom", header: "Desde", align: "right", format: "money" },
  { key: "priceTo", header: "Hasta", align: "right", format: "money" },
  { key: "stock", header: "Stock", format: "badge" },
];

export function RepuestosClient({ parts }: { parts: AdminPart[] }) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [name, setName] = useState("");
  const [category, setCategory] = useState("Frenos");
  const [compatibility, setCompatibility] = useState("Universal multimarca");
  const [stock, setStock] = useState<"En stock" | "Bajo pedido">("En stock");
  const [storeName, setStoreName] = useState("MotoStore Central");
  const [price, setPrice] = useState("450");
  const [saving, setSaving] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const categories = new Set(parts.map((part) => part.category)).size;

  async function toggleStock(part: AdminPart) {
    setBusyId(part.id);
    try {
      const next = part.stock === "En stock" ? "Bajo pedido" : "En stock";
      await fetch(`/api/parts/${part.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ stock: next }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deletePart(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/parts/${id}`, { method: "DELETE" });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!name.trim()) {
      setError("El nombre del repuesto es obligatorio.");
      return;
    }

    setSaving(true);
    try {
      const res = await fetch("/api/parts", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: name.trim(),
          category,
          compatibility: compatibility.trim() || "Universal",
          stock,
          store_name: storeName.trim(),
          price: Number.parseFloat(price) || 0,
        }),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo crear el repuesto.");
        return;
      }

      setName("");
      setOpen(false);
      router.refresh();
    } catch {
      setError("Error de conexión al guardar repuesto.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Repuestos"
        subtitle={`${parts.length} repuestos · ${categories} categorías`}
      >
        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name={open ? "x" : "plus"} className="h-4 w-4" />
            {open ? "Cancelar" : "Nuevo repuesto"}
          </span>
        </button>
      </PageHeader>

      {open && (
        <form
          onSubmit={handleSave}
          className="space-y-4 rounded-2xl border border-line bg-panel p-5"
        >
          <h2 className="text-base font-bold">Registrar repuesto y oferta inicial</h2>
          {error && (
            <p className="rounded-lg border border-red-400/30 bg-red-400/10 p-2.5 text-xs text-red-300">
              {error}
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            <input
              placeholder="Nombre del repuesto"
              value={name}
              onChange={(e) => setName(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <select
              value={category}
              onChange={(e) => setCategory(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              <option value="Frenos">Frenos</option>
              <option value="Motor">Motor</option>
              <option value="Transmisión">Transmisión</option>
              <option value="Eléctrico">Eléctrico</option>
            </select>
            <input
              placeholder="Compatibilidad"
              value={compatibility}
              onChange={(e) => setCompatibility(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <select
              value={stock}
              onChange={(e) =>
                setStock(e.target.value as "En stock" | "Bajo pedido")
              }
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              <option value="En stock">En stock</option>
              <option value="Bajo pedido">Bajo pedido</option>
            </select>
            <input
              placeholder="Tienda inicial"
              value={storeName}
              onChange={(e) => setStoreName(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              step="0.01"
              placeholder="Precio MXN"
              value={price}
              onChange={(e) => setPrice(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
          </div>
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00] disabled:opacity-60"
            >
              {saving ? "Guardando..." : "Guardar repuesto"}
            </button>
          </div>
        </form>
      )}

      <DataTable
        rows={parts}
        columns={columns}
        searchKeys={["name", "category", "compatibility", "stock"]}
        placeholder="Buscar por repuesto o categoría…"
        filterKey="stock"
        filterOptions={["En stock", "Bajo pedido"]}
        renderActions={(row) => (
          <>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => toggleStock(row)}
              className="rounded-lg border border-line px-2.5 py-1 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink disabled:opacity-50"
            >
              Cambiar stock
            </button>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => deletePart(row.id)}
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
