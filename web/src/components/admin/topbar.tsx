"use client";

import { Icon } from "../icon";

type TopbarProps = {
  onMenu: () => void;
};

export function Topbar({ onMenu }: TopbarProps) {
  return (
    <header className="sticky top-0 z-20 flex h-16 items-center gap-3 border-b border-line bg-base/80 px-4 backdrop-blur-lg sm:px-6">
      <button
        type="button"
        onClick={onMenu}
        aria-label="Abrir menú"
        className="text-muted transition-colors hover:text-ink lg:hidden"
      >
        <Icon name="menu" className="h-5 w-5" />
      </button>

      <div className="relative hidden flex-1 sm:block sm:max-w-sm">
        <Icon
          name="search"
          className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-dim"
        />
        <input
          placeholder="Buscar usuarios, motos, talleres…"
          className="w-full rounded-xl border border-line bg-base-2 py-2.5 pl-9 pr-3 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
        />
      </div>

      <div className="ml-auto flex items-center gap-2">
        <button
          type="button"
          aria-label="Notificaciones"
          className="relative flex h-9 w-9 items-center justify-center rounded-xl border border-line text-muted transition-colors hover:border-brand/50 hover:text-ink"
        >
          <Icon name="bell" className="h-4.5 w-4.5" />
          <span className="absolute right-2 top-2 h-1.5 w-1.5 rounded-full bg-brand" />
        </button>
        <button
          type="button"
          aria-label="Ajustes"
          className="flex h-9 w-9 items-center justify-center rounded-xl border border-line text-muted transition-colors hover:border-brand/50 hover:text-ink"
        >
          <Icon name="settings" className="h-4.5 w-4.5" />
        </button>
        <span className="ml-1 flex h-9 w-9 items-center justify-center rounded-full bg-brand-gradient text-sm font-bold text-[#160b00]">
          AD
        </span>
      </div>
    </header>
  );
}
