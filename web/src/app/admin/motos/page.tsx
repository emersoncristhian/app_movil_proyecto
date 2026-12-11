import { MotosClient } from "@/components/admin/motos-client";
import { getAdminBikes } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function MotosPage() {
  const bikes = await getAdminBikes();
  return <MotosClient bikes={bikes} />;
}
