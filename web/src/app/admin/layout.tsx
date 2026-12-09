import type { Metadata } from "next";
import { AdminShell } from "@/components/admin/admin-shell";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: `Panel · ${site.name}`,
  description: "Panel de administración de MotoKm.",
};

export default function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return <AdminShell>{children}</AdminShell>;
}
