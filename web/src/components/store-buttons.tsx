const APPLE =
  "M17.05 20.28c-.98.95-2.05.8-3.08.35-1.09-.46-2.09-.48-3.24 0-1.44.62-2.2.44-3.06-.35C2.79 15.25 3.51 7.59 9.05 7.31c1.35.07 2.29.74 3.08.8.79-.06 1.82-.79 3.28-.8 1.57.06 2.75.64 3.71 1.9-3.13 1.88-2.36 5.62.62 6.87-.6 1.42-1.35 2.83-2.69 4.2zM12.03 7.25c-.15-2.23 1.66-4.07 3.74-4.25.29 2.58-2.34 4.5-3.74 4.25z";

const PLAY =
  "M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .61-.92zM14.85 13.06l2.302 2.302-11.05 6.379 8.748-8.681zm5.31-2.25c.596.347.96.83.96 1.19s-.364.843-.96 1.19l-2.29 1.322-2.53-2.512 2.53-2.512 2.29 1.322zM5.943 1.482 16.85 8.78l-2.302 2.302-8.605-9.6z";

type StoreButtonsProps = {
  className?: string;
};

export function StoreButtons({ className = "" }: StoreButtonsProps) {
  return (
    <div className={`flex flex-wrap gap-3 ${className}`}>
      <a
        href="#descargar"
        className="flex items-center gap-3 rounded-2xl border border-line bg-panel px-4 py-3 transition-colors hover:border-brand/60"
      >
        <svg viewBox="0 0 24 24" className="h-6 w-6 fill-ink">
          <path d={APPLE} />
        </svg>
        <span className="flex flex-col leading-tight">
          <span className="text-[10px] uppercase tracking-wider text-dim">
            Descárgalo en el
          </span>
          <span className="text-sm font-semibold">App Store</span>
        </span>
      </a>

      <a
        href="#descargar"
        className="flex items-center gap-3 rounded-2xl border border-line bg-panel px-4 py-3 transition-colors hover:border-brand/60"
      >
        <svg viewBox="0 0 24 24" className="h-6 w-6 fill-ink">
          <path d={PLAY} />
        </svg>
        <span className="flex flex-col leading-tight">
          <span className="text-[10px] uppercase tracking-wider text-dim">
            Disponible en
          </span>
          <span className="text-sm font-semibold">Google Play</span>
        </span>
      </a>
    </div>
  );
}
