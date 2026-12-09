import { Icon } from "../icon";

type StatCardProps = {
  label: string;
  value: string;
  delta: string;
  positive?: boolean;
  icon: string;
};

export function StatCard({
  label,
  value,
  delta,
  positive = true,
  icon,
}: StatCardProps) {
  return (
    <div className="rounded-2xl border border-line bg-panel p-5">
      <div className="flex items-start justify-between">
        <span className="text-xs font-bold uppercase tracking-wider text-dim">
          {label}
        </span>
        <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand/12 text-brand">
          <Icon name={icon} className="h-5 w-5" />
        </span>
      </div>
      <div className="mt-4 text-2xl font-bold tracking-tight">{value}</div>
      <div
        className={`mt-1 text-xs font-medium ${
          positive ? "text-emerald-400" : "text-red-400"
        }`}
      >
        {delta}
      </div>
    </div>
  );
}
