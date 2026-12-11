import { RepuestosClient } from "@/components/admin/repuestos-client";
import { getAdminParts } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function RepuestosPage() {
  const parts = await getAdminParts();
  return <RepuestosClient parts={parts} />;
}
