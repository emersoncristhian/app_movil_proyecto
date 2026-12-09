const styles: Record<string, string> = {
  Activo: "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  "Al día": "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  Completado: "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  "En stock": "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  Verificado: "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  Cerrada: "border-emerald-400/40 bg-emerald-400/12 text-emerald-400",
  "Revisión cercana": "border-amber-400/40 bg-amber-400/12 text-amber-400",
  Pendiente: "border-amber-400/40 bg-amber-400/12 text-amber-400",
  "Bajo pedido": "border-amber-400/40 bg-amber-400/12 text-amber-400",
  Enviada: "border-amber-400/40 bg-amber-400/12 text-amber-400",
  Vencido: "border-red-400/40 bg-red-400/12 text-red-400",
  Inactivo: "border-red-400/40 bg-red-400/12 text-red-400",
  Nueva: "border-sky-400/40 bg-sky-400/12 text-sky-400",
  Motociclista: "border-sky-400/40 bg-sky-400/12 text-sky-400",
  Taller: "border-violet-400/40 bg-violet-400/12 text-violet-400",
};

const fallback = "border-line bg-line/40 text-muted";

export function StatusBadge({ value }: { value: string }) {
  return (
    <span
      className={`inline-flex whitespace-nowrap rounded-full border px-2.5 py-1 text-xs font-semibold ${
        styles[value] ?? fallback
      }`}
    >
      {value}
    </span>
  );
}
