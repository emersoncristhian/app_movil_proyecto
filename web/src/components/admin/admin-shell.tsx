"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Sidebar } from "./sidebar";
import { Topbar } from "./topbar";

export type AdminShellUser = {
  name: string;
  email: string;
  role: string;
};

export function getInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return "MK";
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
}

export function AdminShell({
  children,
  user,
}: {
  children: React.ReactNode;
  user: AdminShellUser;
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);

  useEffect(() => {
    const source = new EventSource("/api/events");
    source.addEventListener("update", () => {
      router.refresh();
    });
    return () => {
      source.close();
    };
  }, [router]);

  return (
    <div className="min-h-screen bg-base">
      <Sidebar open={open} onClose={() => setOpen(false)} user={user} />
      <div className="lg:pl-64">
        <Topbar onMenu={() => setOpen(true)} user={user} />
        <main className="mx-auto max-w-6xl px-4 py-6 sm:px-6 sm:py-8">
          {children}
        </main>
      </div>
    </div>
  );
}
