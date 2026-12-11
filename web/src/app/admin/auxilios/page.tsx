import { AuxiliosClient } from "@/components/admin/auxilios-client";
import { getAdminSosRequests } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function AuxiliosPage() {
  const requests = await getAdminSosRequests();
  return <AuxiliosClient requests={requests} />;
}
