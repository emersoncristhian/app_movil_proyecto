type BarChartProps = {
  data: { month: string; value: number }[];
};

export function BarChart({ data }: BarChartProps) {
  const max = Math.max(1, ...data.map((item) => item.value));

  return (
    <div className="flex h-56 items-end gap-2 sm:gap-3">
      {data.map((item, index) => (
        <div key={item.month} className="flex flex-1 flex-col items-center gap-2">
          <div className="relative flex h-44 w-full items-end overflow-hidden rounded-lg bg-base-2">
            <div
              className="animate-grow w-full origin-bottom rounded-lg bg-brand-gradient"
              style={{
                height: `${(item.value / max) * 100}%`,
                animationDelay: `${index * 60}ms`,
              }}
              title={`${item.month}: ${item.value}`}
            />
          </div>
          <span className="text-[11px] text-dim">{item.month}</span>
        </div>
      ))}
    </div>
  );
}
