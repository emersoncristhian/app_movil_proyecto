import { ServiciosClient } from "@/components/admin/servicios-client";
import { getAdminBikes, getAdminServices } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function ServiciosPage() {
  const [services, bikes] = await Promise.all([
    getAdminServices(),
    getAdminBikes(),
  ]);
  return <ServiciosClient services={services} bikes={bikes} />;
}
