import { UsuariosClient } from "@/components/admin/usuarios-client";
import { getAdminUsers } from "@/lib/admin-queries";
import { getCurrentUser } from "@/lib/auth";

export const dynamic = "force-dynamic";

export default async function UsuariosPage() {
  const [users, current] = await Promise.all([
    getAdminUsers(),
    getCurrentUser(),
  ]);
  return <UsuariosClient users={users} isAdmin={current?.role === "admin"} />;
}
