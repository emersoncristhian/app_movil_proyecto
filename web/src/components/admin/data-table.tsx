"use client";

import { useMemo, useState } from "react";
import { Icon } from "../icon";
import { StatusBadge } from "./status-badge";

export type Column<T> = {
  key: string;
  header: string;
  align?: "left" | "right" | "center";
  format?: "text" | "badge" | "money" | "km" | "number" | "rating" | "bool";
  subKey?: string;
};

type DataTableProps<T> = {
  columns: Column<T>[];
  rows: T[];
  searchKeys: (keyof T & string)[];
  placeholder?: string;
  renderActions?: (row: T) => React.ReactNode;
  filterKey?: keyof T & string;
  filterOptions?: string[];
};

export function DataTable<T extends { id: string }>({
  columns,
  rows,
  searchKeys,
  placeholder = "Buscar…",
  renderActions,
  filterKey,
  filterOptions,
}: DataTableProps<T>) {
  const [query, setQuery] = useState("");
  const [showFilters, setShowFilters] = useState(false);
  const [selectedFilter, setSelectedFilter] = useState("Todos");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return rows.filter((row) => {
      if (filterKey && selectedFilter !== "Todos") {
        const val = String((row as Record<string, unknown>)[filterKey] ?? "");
        if (val !== selectedFilter) return false;
      }
      if (!q) return true;
      return searchKeys.some((key) =>
        String((row as Record<string, unknown>)[key] ?? "")
          .toLowerCase()
          .includes(q),
      );
    });
  }, [query, rows, searchKeys, filterKey, selectedFilter]);

  function cell(row: T, column: Column<T>) {
    const raw = (row as Record<string, unknown>)[column.key];

    switch (column.format) {
      case "badge":
        return <StatusBadge value={String(raw)} />;
      case "money":
        return `$${Number(raw).toLocaleString("es-MX")}`;
      case "km":
        return `${Number(raw).toLocaleString("es-MX")} km`;
      case "number":
        return Number(raw).toLocaleString("es-MX");
      case "rating":
        return (
          <span className="inline-flex items-center gap-1 font-semibold text-amber-400">
            <Icon name="star" filled className="h-4 w-4" />
            {Number(raw).toFixed(1)}
          </span>
        );
      case "bool":
        return raw ? (
          <Icon name="check" className="h-4 w-4 text-emerald-400" />
        ) : (
          <Icon name="x" className="h-4 w-4 text-dim" />
        );
      default:
        return (
          <div>
            <div className="font-medium text-ink">{String(raw ?? "—")}</div>
            {column.subKey && (
              <div className="mt-0.5 text-xs text-dim">
                {String((row as Record<string, unknown>)[column.subKey] ?? "")}
              </div>
            )}
          </div>
        );
    }
  }

  const alignClass = (align?: Column<T>["align"]) =>
    align === "right"
      ? "text-right"
      : align === "center"
        ? "text-center"
        : "text-left";

  return (
    <div className="overflow-hidden rounded-2xl border border-line bg-panel">
      <div className="flex flex-col gap-3 border-b border-line p-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="relative w-full sm:max-w-xs">
          <Icon
            name="search"
            className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-dim"
          />
          <input
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            placeholder={placeholder}
            className="w-full rounded-lg border border-line bg-base py-2.5 pl-9 pr-3 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
          />
        </div>
        <div className="flex items-center gap-3">
          <span className="text-xs text-dim">
            {filtered.length} de {rows.length} registros
          </span>
          {filterKey && filterOptions && filterOptions.length > 0 && (
            <button
              type="button"
              onClick={() => setShowFilters((v) => !v)}
              className={`inline-flex items-center gap-1.5 rounded-lg border px-3 py-2 text-xs font-semibold transition-colors ${
                showFilters || selectedFilter !== "Todos"
                  ? "border-brand/60 bg-brand/10 text-brand"
                  : "border-line text-muted hover:border-brand/50 hover:text-ink"
              }`}
            >
              <Icon name="filter" className="h-3.5 w-3.5" />
              {selectedFilter === "Todos" ? "Filtros" : selectedFilter}
            </button>
          )}
        </div>
      </div>

      {showFilters && filterKey && filterOptions && (
        <div className="flex flex-wrap gap-2 border-b border-line bg-base-2/40 px-4 py-3">
          {["Todos", ...filterOptions].map((opt) => (
            <button
              key={opt}
              type="button"
              onClick={() => setSelectedFilter(opt)}
              className={`rounded-full px-3 py-1 text-xs font-semibold transition-colors ${
                selectedFilter === opt
                  ? "bg-brand-gradient text-[#160b00]"
                  : "border border-line bg-base text-muted hover:text-ink"
              }`}
            >
              {opt}
            </button>
          ))}
        </div>
      )}

      <div className="overflow-x-auto">
        <table className="w-full min-w-[640px] border-collapse text-sm">
          <thead>
            <tr className="border-b border-line text-xs uppercase tracking-wider text-dim">
              {columns.map((column) => (
                <th
                  key={column.key}
                  className={`px-4 py-3 font-semibold ${alignClass(column.align)}`}
                >
                  {column.header}
                </th>
              ))}
              {renderActions && (
                <th className="px-4 py-3 text-right font-semibold">Acciones</th>
              )}
            </tr>
          </thead>
          <tbody>
            {filtered.map((row) => (
              <tr
                key={row.id}
                className="border-b border-line/60 transition-colors last:border-0 hover:bg-base-2/60"
              >
                {columns.map((column) => (
                  <td
                    key={column.key}
                    className={`px-4 py-3 text-muted ${alignClass(column.align)}`}
                  >
                    {cell(row, column)}
                  </td>
                ))}
                {renderActions && (
                  <td className="px-4 py-3 text-right">
                    <div className="inline-flex items-center justify-end gap-2">
                      {renderActions(row)}
                    </div>
                  </td>
                )}
              </tr>
            ))}
            {filtered.length === 0 && (
              <tr>
                <td
                  colSpan={columns.length + (renderActions ? 1 : 0)}
                  className="px-4 py-10 text-center text-sm text-dim"
                >
                  Sin resultados.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
