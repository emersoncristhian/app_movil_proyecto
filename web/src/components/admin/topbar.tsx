"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Icon } from "../icon";
import { getInitials, type AdminShellUser } from "./admin-shell";

type TopbarProps = {
  onMenu: () => void;
  user: AdminShellUser;
};

export function Topbar({ onMenu, user }: TopbarProps) {
  const router = useRouter();
  const [search, setSearch] = useState("");

  function handleQuickSearch(e: React.FormEvent) {
    e.preventDefault();
    const q = search.trim().toLowerCase();
    if (!q) return;
    if (q.includes("taller")) {
      router.push("/admin/talleres");
    } else if (q.includes("repuesto") || q.includes("freno") || q.includes("aceite")) {
      router.push("/admin/repuestos");
    } else if (q.includes("usuario") || q.includes("@")) {
      router.push("/admin/usuarios");
    } else if (q.includes("serv")) {
      router.push("/admin/servicios");
    } else {
      router.push("/admin/motos");
    }
  }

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

      <form
        onSubmit={handleQuickSearch}
        className="relative hidden flex-1 sm:block sm:max-w-sm"
      >
        <Icon
          name="search"
          className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-dim"
        />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Ir a usuarios, motos, talleres…"
          className="w-full rounded-xl border border-line bg-base-2 py-2.5 pl-9 pr-3 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
        />
      </form>

      <div className="ml-auto flex items-center gap-2">
        <Link
          href="/admin/servicios"
          aria-label="Notificaciones y servicios"
          title="Ver servicios y alertas"
          className="relative flex h-9 w-9 items-center justify-center rounded-xl border border-line text-muted transition-colors hover:border-brand/50 hover:text-ink"
        >
          <Icon name="bell" className="h-4.5 w-4.5" />
          <span className="absolute right-2 top-2 h-1.5 w-1.5 rounded-full bg-brand" />
        </Link>
        <Link
          href="/admin/usuarios"
          aria-label="Usuarios"
          title="Administrar usuarios"
          className="flex h-9 w-9 items-center justify-center rounded-xl border border-line text-muted transition-colors hover:border-brand/50 hover:text-ink"
        >
          <Icon name="settings" className="h-4.5 w-4.5" />
        </Link>
        <span
          title={`${user.name} (${user.role})`}
          className="ml-1 flex h-9 w-9 items-center justify-center rounded-full bg-brand-gradient text-sm font-bold text-[#160b00]"
        >
          {getInitials(user.name)}
        </span>
      </div>
    </header>
  );
}
