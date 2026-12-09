import type { Metadata } from "next";
import Link from "next/link";
import { Icon } from "@/components/icon";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: `Iniciar sesión · ${site.name}`,
};

export default function LoginPage() {
  return (
    <main className="relative flex min-h-screen items-center justify-center overflow-hidden px-5 py-16">
      <div className="pointer-events-none absolute inset-0 bg-[radial-gradient(60%_50%_at_50%_0%,rgba(255,122,26,0.18),transparent_70%)]" />

      <div className="relative w-full max-w-md">
        <Link
          href="/"
          className="mx-auto mb-8 flex w-fit items-center gap-2.5"
        >
          <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-gradient text-[#160b00]">
            <Icon name="bike" className="h-5 w-5" />
          </span>
          <span className="text-xl font-bold">{site.name}</span>
        </Link>

        <div className="rounded-3xl border border-line bg-panel p-8">
          <h1 className="text-2xl font-bold tracking-tight">
            Acceso al panel
          </h1>
          <p className="mt-1.5 text-sm text-muted">
            Inicia sesión para administrar usuarios, talleres y repuestos.
          </p>

          <form className="mt-7 space-y-4">
            <div>
              <label
                htmlFor="email"
                className="mb-1.5 block text-xs font-bold uppercase tracking-wider text-dim"
              >
                Correo
              </label>
              <div className="relative">
                <Icon
                  name="mail"
                  className="pointer-events-none absolute left-3.5 top-1/2 h-4.5 w-4.5 -translate-y-1/2 text-dim"
                />
                <input
                  id="email"
                  type="email"
                  defaultValue="admin@motokm.app"
                  className="w-full rounded-xl border border-line bg-base py-3 pl-11 pr-4 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
                />
              </div>
            </div>

            <div>
              <label
                htmlFor="password"
                className="mb-1.5 block text-xs font-bold uppercase tracking-wider text-dim"
              >
                Contraseña
              </label>
              <div className="relative">
                <Icon
                  name="lock"
                  className="pointer-events-none absolute left-3.5 top-1/2 h-4.5 w-4.5 -translate-y-1/2 text-dim"
                />
                <input
                  id="password"
                  type="password"
                  defaultValue="demo1234"
                  className="w-full rounded-xl border border-line bg-base py-3 pl-11 pr-4 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
                />
              </div>
            </div>

            <div className="flex items-center justify-between text-sm">
              <label className="flex items-center gap-2 text-muted">
                <input
                  type="checkbox"
                  className="h-4 w-4 rounded border-line bg-base accent-[#ff8a0a]"
                />
                Recordarme
              </label>
              <a href="#" className="text-brand hover:underline">
                ¿Olvidaste tu contraseña?
              </a>
            </div>

            <Link
              href="/admin"
              className="glow-brand flex w-full items-center justify-center gap-2 rounded-xl bg-brand-gradient py-3.5 text-sm font-bold text-[#160b00]"
            >
              Entrar al panel
              <Icon name="arrow" className="h-4 w-4" />
            </Link>
          </form>

          <p className="mt-6 rounded-xl border border-line bg-base-2 p-3 text-center text-xs text-dim">
            Demo: cualquier correo y contraseña dan acceso (sin autenticación
            real todavía).
          </p>
        </div>

        <p className="mt-6 text-center text-sm text-dim">
          <Link href="/" className="transition-colors hover:text-ink">
            ← Volver a la página principal
          </Link>
        </p>
      </div>
    </main>
  );
}
