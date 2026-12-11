"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/admin/data-table";
import { PageHeader } from "@/components/admin/page-header";
import { Icon } from "@/components/icon";
import type { AdminPart, AdminQuote } from "@/lib/admin-data";

const columns: Column<AdminQuote>[] = [
  { key: "part", header: "Repuesto", subKey: "client" },
  { key: "stores", header: "Tiendas", align: "center", format: "number" },
  { key: "best", header: "Mejor precio", align: "right", format: "money" },
  { key: "date", header: "Fecha" },
  { key: "status", header: "Estado", format: "badge" },
];

export function CotizacionesClient({
  quotes,
  parts,
}: {
  quotes: AdminQuote[];
  parts: AdminPart[];
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [selectedPartId, setSelectedPartId] = useState(parts[0]?.id ?? "");
  const [customPartName, setCustomPartName] = useState("");
  const [bestPrice, setBestPrice] = useState(
    String(parts[0]?.priceFrom ?? 500),
  );
  const [storesCount, setStoresCount] = useState("1");
  const [saving, setSaving] = useState(false);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [replyingQuote, setReplyingQuote] = useState<AdminQuote | null>(null);
  const [replyPrice, setReplyPrice] = useState("");
  const [replyNotes, setReplyNotes] = useState("");
  const [error, setError] = useState<string | null>(null);

  const nuevas = quotes.filter((quote) => quote.status === "Nueva").length;
  const ahorro = quotes.reduce((sum, quote) => sum + quote.best, 0);

  async function advanceStatus(quote: AdminQuote) {
    setBusyId(quote.id);
    try {
      const next =
        quote.status === "Nueva"
          ? "Enviada"
          : quote.status === "Enviada"
            ? "Cerrada"
            : "Nueva";
      await fetch(`/api/quotes/${quote.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: next }),
      });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deleteQuote(id: string) {
    setBusyId(id);
    try {
      await fetch(`/api/quotes/${id}`, { method: "DELETE" });
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    setError(null);

    const chosenPart = parts.find((p) => p.id === selectedPartId);
    const partName = customPartName.trim() || chosenPart?.name || "";
    if (!partName) {
      setError("Selecciona o escribe un repuesto.");
      return;
    }

    setSaving(true);
    try {
      const res = await fetch("/api/quotes", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          part_id: chosenPart?.id ?? null,
          part_name: partName,
          stores_count: Number.parseInt(storesCount, 10) || 1,
          best_price: Number.parseFloat(bestPrice) || 0,
        }),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo crear la cotización.");
        return;
      }

      setCustomPartName("");
      setOpen(false);
      router.refresh();
    } catch {
      setError("Error de conexión al crear cotización.");
    } finally {
      setSaving(false);
    }
  }

  async function sendReply(e: React.FormEvent) {
    e.preventDefault();
    if (!replyingQuote) return;
    setBusyId(replyingQuote.id);
    try {
      await fetch(`/api/quotes/${replyingQuote.id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          status: "Enviada",
          response_price: Number.parseFloat(replyPrice) || replyingQuote.best,
          response_notes: replyNotes.trim(),
        }),
      });
      setReplyingQuote(null);
      setReplyPrice("");
      setReplyNotes("");
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Cotizaciones"
        subtitle={`${quotes.length} cotizaciones · ${nuevas} nuevas · $${ahorro.toLocaleString("es-MX")} en mejores precios`}
      >
        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          className="rounded-xl bg-brand-gradient px-4 py-2.5 text-sm font-bold text-[#160b00] transition-transform hover:scale-[1.03]"
        >
          <span className="inline-flex items-center gap-1.5">
            <Icon name={open ? "x" : "plus"} className="h-4 w-4" />
            {open ? "Cancelar" : "Nueva cotización"}
          </span>
        </button>
      </PageHeader>

      {open && (
        <form
          onSubmit={handleSave}
          className="space-y-4 rounded-2xl border border-line bg-panel p-5"
        >
          <h2 className="text-base font-bold">Registrar cotización</h2>
          {error && (
            <p className="rounded-lg border border-red-400/30 bg-red-400/10 p-2.5 text-xs text-red-300">
              {error}
            </p>
          )}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <select
              value={selectedPartId}
              onChange={(e) => {
                const id = e.target.value;
                setSelectedPartId(id);
                const found = parts.find((p) => p.id === id);
                if (found) setBestPrice(String(found.priceFrom));
              }}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            >
              <option value="">Repuesto personalizado…</option>
              {parts.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.name}
                </option>
              ))}
            </select>
            <input
              placeholder="O escribe nombre del repuesto"
              value={customPartName}
              onChange={(e) => setCustomPartName(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              placeholder="Tiendas"
              value={storesCount}
              onChange={(e) => setStoresCount(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              type="number"
              step="0.01"
              placeholder="Mejor precio MXN"
              value={bestPrice}
              onChange={(e) => setBestPrice(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
          </div>
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00] disabled:opacity-60"
            >
              {saving ? "Guardando..." : "Guardar cotización"}
            </button>
          </div>
        </form>
      )}

      {replyingQuote && (
        <form
          onSubmit={sendReply}
          className="space-y-4 rounded-2xl border border-brand/40 bg-panel p-5"
        >
          <div className="flex items-center justify-between">
            <h2 className="text-base font-bold">
              Responder cotización: {replyingQuote.part} ({replyingQuote.client})
            </h2>
            <button
              type="button"
              onClick={() => setReplyingQuote(null)}
              className="text-xs text-muted hover:text-ink"
            >
              Cerrar
            </button>
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <input
              type="number"
              step="0.01"
              placeholder="Precio cotizado MXN"
              value={replyPrice}
              onChange={(e) => setReplyPrice(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
            <input
              placeholder="Tiempo de entrega / notas para el cliente"
              value={replyNotes}
              onChange={(e) => setReplyNotes(e.target.value)}
              className="rounded-xl border border-line bg-base px-3.5 py-2.5 text-sm outline-none focus:border-brand/60"
            />
          </div>
          <div className="flex justify-end">
            <button
              type="submit"
              disabled={busyId === replyingQuote.id}
              className="rounded-xl bg-brand-gradient px-5 py-2.5 text-sm font-bold text-[#160b00]"
            >
              Enviar respuesta al cliente
            </button>
          </div>
        </form>
      )}

      <DataTable
        rows={quotes}
        columns={columns}
        searchKeys={["part", "client", "status"]}
        placeholder="Buscar por repuesto o cliente…"
        filterKey="status"
        filterOptions={["Nueva", "Enviada", "Cerrada"]}
        renderActions={(row) => (
          <>
            <button
              type="button"
              onClick={() => {
                setReplyingQuote(row);
                setReplyPrice(String(row.best));
                setReplyNotes("");
              }}
              className="rounded-lg border border-brand/40 px-2.5 py-1 text-xs font-semibold text-brand transition-colors hover:bg-brand/10"
            >
              Responder
            </button>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => advanceStatus(row)}
              className="rounded-lg border border-line px-2.5 py-1 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink disabled:opacity-50"
            >
              Avanzar estado
            </button>
            <button
              type="button"
              disabled={busyId === row.id}
              onClick={() => deleteQuote(row.id)}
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
