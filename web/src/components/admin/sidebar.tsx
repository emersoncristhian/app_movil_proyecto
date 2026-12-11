"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { site } from "@/lib/site";
import { Icon } from "../icon";
import { getInitials, type AdminShellUser } from "./admin-shell";

const links = [
  { href: "/admin", label: "Panel", icon: "chart" },
  { href: "/admin/usuarios", label: "Usuarios", icon: "users" },
  { href: "/admin/motos", label: "Motos", icon: "bike" },
  { href: "/admin/servicios", label: "Servicios", icon: "history" },
  { href: "/admin/talleres", label: "Talleres", icon: "pin" },
  { href: "/admin/auxilios", label: "Auxilios SOS", icon: "bell" },
  { href: "/admin/repuestos", label: "Repuestos", icon: "tag" },
  { href: "/admin/cotizaciones", label: "Cotizaciones", icon: "wallet" },
];

type SidebarProps = {
  open: boolean;
  onClose: () => void;
  user: AdminShellUser;
};

export function Sidebar({ open, onClose, user }: SidebarProps) {
  const pathname = usePathname();
  const router = useRouter();

  async function handleLogout() {
    await fetch("/api/auth/logout", { method: "POST" });
    router.push("/login");
    router.refresh();
  }

  return (
    <>
      {open && (
        <button
          type="button"
          aria-label="Cerrar menú"
          onClick={onClose}
          className="fixed inset-0 z-30 bg-black/60 backdrop-blur-sm lg:hidden"
        />
      )}

      <aside
        className={`fixed inset-y-0 left-0 z-40 flex w-64 flex-col border-r border-line bg-base-2 transition-transform duration-300 lg:translate-x-0 ${
          open ? "translate-x-0" : "-translate-x-full"
        }`}
      >
        <div className="flex h-16 items-center justify-between border-b border-line px-5">
          <Link href="/admin" className="flex items-center gap-2.5">
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand-gradient text-[#160b00]">
              <Icon name="bike" className="h-4.5 w-4.5" />
            </span>
            <span className="text-base font-bold">{site.name}</span>
          </Link>
          <button
            type="button"
            onClick={onClose}
            aria-label="Cerrar menú"
            className="text-dim transition-colors hover:text-ink lg:hidden"
          >
            <Icon name="x" className="h-5 w-5" />
          </button>
        </div>

        <nav className="flex-1 space-y-1 overflow-y-auto p-3">
          <p className="px-3 pb-2 pt-2 text-[11px] font-bold uppercase tracking-wider text-dim">
            Administración
          </p>
          {links.map((link) => {
            const active =
              link.href === "/admin"
                ? pathname === "/admin"
                : pathname.startsWith(link.href);

            return (
              <Link
                key={link.href}
                href={link.href}
                onClick={onClose}
                className={`flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-colors ${
                  active
                    ? "bg-brand/12 text-brand"
                    : "text-muted hover:bg-line/40 hover:text-ink"
                }`}
              >
                <Icon name={link.icon} className="h-4.5 w-4.5" />
                {link.label}
              </Link>
            );
          })}

          <p className="px-3 pb-2 pt-5 text-[11px] font-bold uppercase tracking-wider text-dim">
            Sitio
          </p>
          <Link
            href="/"
            className="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-muted transition-colors hover:bg-line/40 hover:text-ink"
          >
            <Icon name="home" className="h-4.5 w-4.5" />
            Ver la web
          </Link>
        </nav>

        <div className="border-t border-line p-3">
          <div className="flex items-center gap-3 rounded-xl px-3 py-2.5">
            <span className="flex h-9 w-9 items-center justify-center rounded-full bg-brand-gradient text-sm font-bold text-[#160b00]">
              {getInitials(user.name)}
            </span>
            <div className="min-w-0 flex-1">
              <div className="truncate text-sm font-semibold">{user.name}</div>
              <div className="truncate text-xs text-dim">{user.email}</div>
            </div>
            <button
              type="button"
              onClick={handleLogout}
              aria-label="Cerrar sesión"
              title="Cerrar sesión"
              className="text-dim transition-colors hover:text-red-400"
            >
              <Icon name="logout" className="h-4.5 w-4.5" />
            </button>
          </div>
        </div>
      </aside>
    </>
  );
}
