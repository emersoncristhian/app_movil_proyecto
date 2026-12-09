import { site } from "@/lib/site";
import { Icon } from "./icon";
import { StoreButtons } from "./store-buttons";

export function SiteFooter() {
  return (
    <footer className="border-t border-line/60 bg-base-2/50">
      <div className="mx-auto max-w-6xl px-5 py-14">
        <div className="grid gap-10 lg:grid-cols-[1.4fr_1fr_1fr_1fr]">
          <div>
            <div className="flex items-center gap-2.5">
              <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-gradient text-[#160b00]">
                <Icon name="bike" className="h-5 w-5" />
              </span>
              <span className="text-lg font-bold">{site.name}</span>
            </div>
            <p className="mt-4 max-w-xs text-sm leading-relaxed text-dim">
              {site.tagline}. Compatible con cualquier marca y modelo de
              motocicleta.
            </p>
            <StoreButtons className="mt-6" />
          </div>

          {site.footerColumns.map((column) => (
            <div key={column.title}>
              <h3 className="text-sm font-bold uppercase tracking-wider">
                {column.title}
              </h3>
              <ul className="mt-4 space-y-2.5">
                {column.links.map((link) => (
                  <li key={link.label}>
                    <a
                      href={link.href}
                      className="text-sm text-muted transition-colors hover:text-brand"
                    >
                      {link.label}
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>

        <div className="mt-12 flex flex-col gap-4 border-t border-line/60 pt-6 sm:flex-row sm:items-center sm:justify-between">
          <p className="text-xs text-dim">
            © {new Date().getFullYear()} {site.name}. Todos los derechos
            reservados.
          </p>
          <div className="flex gap-5 text-xs text-dim">
            <a href="#" className="transition-colors hover:text-ink">
              Aviso de privacidad
            </a>
            <a href="#" className="transition-colors hover:text-ink">
              Términos y condiciones
            </a>
            <a href="#" className="transition-colors hover:text-ink">
              Cookies
            </a>
            <a href="/admin" className="font-semibold text-muted transition-colors hover:text-brand">
              Panel
            </a>
          </div>
        </div>
      </div>
    </footer>
  );
}
