import { CotizacionesClient } from "@/components/admin/cotizaciones-client";
import { getAdminParts, getAdminQuotes } from "@/lib/admin-queries";

export const dynamic = "force-dynamic";

export default async function CotizacionesPage() {
  const [quotes, parts] = await Promise.all([
    getAdminQuotes(),
    getAdminParts(),
  ]);
  return <CotizacionesClient quotes={quotes} parts={parts} />;
}
