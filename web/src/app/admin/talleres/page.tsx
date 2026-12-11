import { TalleresClient } from "@/components/admin/talleres-client";
import { getAdminWorkshops } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function TalleresPage() {
  const workshops = await getAdminWorkshops();
  return <TalleresClient workshops={workshops} />;
}
