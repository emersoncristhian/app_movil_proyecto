import type { Metadata } from "next";
import Link from "next/link";
import { LoginForm } from "@/components/auth/login-form";
import { Icon } from "@/components/icon";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: `Iniciar sesión · ${site.name}`,
};

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const params = await searchParams;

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

        <LoginForm nextPath={params.next || "/admin"} />

        <p className="mt-6 text-center text-sm text-dim">
          <Link href="/" className="transition-colors hover:text-ink">
            ← Volver a la página principal
          </Link>
        </p>
      </div>
    </main>
  );
}
