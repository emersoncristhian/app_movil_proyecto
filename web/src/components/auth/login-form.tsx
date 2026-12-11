"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Icon } from "@/components/icon";

type LoginFormProps = {
  nextPath?: string;
};

export function LoginForm({ nextPath = "/admin" }: LoginFormProps) {
  const router = useRouter();
  const [mode, setMode] = useState<"login" | "register">("login");
  const [fullName, setFullName] = useState("");
  const [accountType, setAccountType] = useState<"Motociclista" | "Taller">("Motociclista");
  const [email, setEmail] = useState("admin@motokm.app");
  const [password, setPassword] = useState("admin123");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(event: React.FormEvent) {
    event.preventDefault();
    setError(null);

    if (!email.trim() || !password) {
      setError("Ingresa tu correo y contraseña.");
      return;
    }

    if (mode === "register" && !fullName.trim()) {
      setError("Ingresa tu nombre completo.");
      return;
    }

    setLoading(true);
    try {
      const endpoint =
        mode === "login" ? "/api/auth/login" : "/api/auth/register";
      const payload =
        mode === "login"
          ? { email: email.trim(), password }
          : {
              full_name: fullName.trim(),
              email: email.trim(),
              password,
              account_type: accountType,
            };

      const res = await fetch(endpoint, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const data = (await res.json()) as { error?: string };

      if (!res.ok) {
        setError(data.error || "No se pudo autenticar.");
        return;
      }

      router.push(nextPath);
      router.refresh();
    } catch {
      setError("Error de conexión con el servidor.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="rounded-3xl border border-line bg-panel p-8">
      <div className="flex items-center justify-between gap-2">
        <h1 className="text-2xl font-bold tracking-tight">
          {mode === "login" ? "Acceso al panel" : "Crear cuenta"}
        </h1>
        <button
          type="button"
          onClick={() => {
            setError(null);
            if (mode === "login") {
              setEmail("");
              setPassword("");
              setMode("register");
            } else {
              setEmail("admin@motokm.app");
              setPassword("admin123");
              setMode("login");
            }
          }}
          className="text-xs font-semibold text-brand hover:underline"
        >
          {mode === "login" ? "Registrarme" : "Ya tengo cuenta"}
        </button>
      </div>
      <p className="mt-1.5 text-sm text-muted">
        {mode === "login"
          ? "Inicia sesión con tu cuenta de MotoKm."
          : "Crea una cuenta nueva en la base de datos local."}
      </p>

      {error && (
        <div className="mt-5 rounded-xl border border-red-400/30 bg-red-400/10 p-3 text-xs text-red-300">
          {error}
        </div>
      )}

      <form onSubmit={handleSubmit} className="mt-6 space-y-4">
        {mode === "register" && (
          <>
            <div>
              <label
                htmlFor="fullName"
                className="mb-1.5 block text-xs font-bold uppercase tracking-wider text-dim"
              >
                Nombre completo
              </label>
              <div className="relative">
                <Icon
                  name="users"
                  className="pointer-events-none absolute left-3.5 top-1/2 h-4.5 w-4.5 -translate-y-1/2 text-dim"
                />
                <input
                  id="fullName"
                  type="text"
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  placeholder="Carlos Ramírez"
                  className="w-full rounded-xl border border-line bg-base py-3 pl-11 pr-4 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
                />
              </div>
            </div>
            <div>
              <label
                htmlFor="accountType"
                className="mb-1.5 block text-xs font-bold uppercase tracking-wider text-dim"
              >
                Tipo de cuenta
              </label>
              <select
                id="accountType"
                value={accountType}
                onChange={(e) =>
                  setAccountType(e.target.value as "Motociclista" | "Taller")
                }
                className="w-full rounded-xl border border-line bg-base px-4 py-3 text-sm outline-none transition-colors focus:border-brand/60"
              >
                <option value="Motociclista">Motociclista</option>
                <option value="Taller">Taller aliado</option>
              </select>
            </div>
          </>
        )}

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
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="tu@correo.com"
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
              required
              minLength={6}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
              className="w-full rounded-xl border border-line bg-base py-3 pl-11 pr-4 text-sm outline-none transition-colors placeholder:text-dim focus:border-brand/60"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={loading}
          className="glow-brand flex w-full items-center justify-center gap-2 rounded-xl bg-brand-gradient py-3.5 text-sm font-bold text-[#160b00] transition-opacity disabled:opacity-60"
        >
          {loading
            ? "Procesando..."
            : mode === "login"
              ? "Entrar al panel"
              : "Crear cuenta"}
          <Icon name="arrow" className="h-4 w-4" />
        </button>
      </form>

      <div className="mt-6 rounded-xl border border-line bg-base-2 p-3 text-center text-xs text-dim">
        <div>
          Admin: <span className="text-muted">admin@motokm.app</span> /{" "}
          <span className="text-muted">admin123</span>
        </div>
        <div className="mt-1">
          Motociclista: <span className="text-muted">carlos.r@mail.com</span> /{" "}
          <span className="text-muted">moto1234</span>
        </div>
      </div>
    </div>
  );
}
