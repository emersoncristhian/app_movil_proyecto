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
};

export function DataTable<T extends { id: string }>({
  columns,
  rows,
  searchKeys,
  placeholder = "Buscar…",
}: DataTableProps<T>) {
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return rows;
    return rows.filter((row) =>
      searchKeys.some((key) =>
        String((row as Record<string, unknown>)[key] ?? "")
          .toLowerCase()
          .includes(q),
      ),
    );
  }, [query, rows, searchKeys]);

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
          <button
            type="button"
            className="inline-flex items-center gap-1.5 rounded-lg border border-line px-3 py-2 text-xs font-semibold text-muted transition-colors hover:border-brand/50 hover:text-ink"
          >
            <Icon name="filter" className="h-3.5 w-3.5" />
            Filtros
          </button>
        </div>
      </div>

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
              </tr>
            ))}
            {filtered.length === 0 && (
              <tr>
                <td
                  colSpan={columns.length}
                  className="px-4 py-10 text-center text-sm text-dim"
                >
                  Sin resultados para «{query}».
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
