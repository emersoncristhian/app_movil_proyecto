import type { NextRequest } from "next/server";
import { corsOptionsResponse, jsonResponse } from "@/lib/auth";
import { getDb } from "@/lib/db";

export async function OPTIONS() {
  return corsOptionsResponse();
}

type NominatimAddress = {
  city?: string;
  town?: string;
  village?: string;
  county?: string;
  province?: string;
  state_district?: string;
  state?: string;
  region?: string;
  country?: string;
  country_code?: string;
  road?: string;
};

type NominatimItem = {
  place_id: number;
  osm_type?: string;
  osm_id?: number;
  lat: string;
  lon: string;
  name?: string;
  display_name: string;
  category?: string;
  type?: string;
  address?: NominatimAddress;
  extratags?: {
    phone?: string;
    "contact:phone"?: string;
    opening_hours?: string;
  };
};

type DiscoveredWorkshop = {
  id: string;
  name: string;
  city: string;
  category: string;
  address: string;
  phone: string;
  rating: number;
  has_parts: boolean;
  open_now: boolean;
  lat: number | null;
  lng: number | null;
  source: "motokm" | "osm" | "google";
};

const OSM_HEADERS = {
  "User-Agent": "MotoKmApp/1.0 (local-dev)",
  "Accept-Language": "es,en",
};

async function reverseGeocode(
  lat: number,
  lng: number,
): Promise<{
  province: string;
  state: string;
  country: string;
  countryCode: string;
  label: string;
}> {
  try {
    const res = await fetch(
      `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lng}&addressdetails=1`,
      { headers: OSM_HEADERS, signal: AbortSignal.timeout(7000) },
    );
    if (!res.ok) {
      return { province: "", state: "", country: "", countryCode: "", label: "" };
    }
    const data = (await res.json()) as { address?: NominatimAddress };
    const addr = data.address ?? {};
    const province =
      addr.province ||
      addr.county ||
      addr.city ||
      addr.town ||
      addr.state_district ||
      "";
    const state = addr.state || addr.region || "";
    const country = addr.country || "";
    const countryCode = addr.country_code || "";
    const parts = [province, state, country].filter(
      (p, idx, arr) => Boolean(p) && arr.indexOf(p) === idx,
    );
    return {
      province,
      state,
      country,
      countryCode,
      label: parts.join(", "),
    };
  } catch {
    return { province: "", state: "", country: "", countryCode: "", label: "" };
  }
}

async function searchNominatim(
  query: string,
  lat: number | null,
  lng: number | null,
  countryCode: string,
  limit = 20,
  options?: { bounded?: boolean; delta?: number },
): Promise<DiscoveredWorkshop[]> {
  try {
    const params = new URLSearchParams({
      format: "jsonv2",
      q: query,
      addressdetails: "1",
      extratags: "1",
      limit: String(limit),
    });
    if (countryCode) {
      params.set("countrycodes", countryCode);
    }
    if (lat !== null && lng !== null) {
      const delta = options?.delta ?? 0.9;
      params.set(
        "viewbox",
        `${lng - delta},${lat + delta},${lng + delta},${lat - delta}`,
      );
      if (options?.bounded) {
        params.set("bounded", "1");
      }
    }

    const res = await fetch(
      `https://nominatim.openstreetmap.org/search?${params.toString()}`,
      { headers: OSM_HEADERS, signal: AbortSignal.timeout(8000) },
    );
    if (!res.ok) return [];
    const items = (await res.json()) as NominatimItem[];

    return items
      .map((item): DiscoveredWorkshop | null => {
        const parsedLat = Number.parseFloat(item.lat);
        const parsedLng = Number.parseFloat(item.lon);
        if (!Number.isFinite(parsedLat) || !Number.isFinite(parsedLng)) {
          return null;
        }
        const addr = item.address ?? {};
        const name =
          item.name?.trim() ||
          item.display_name.split(",")[0]?.trim() ||
          "Taller mecánico";
        const city =
          addr.city ||
          addr.town ||
          addr.village ||
          addr.province ||
          addr.state ||
          "";
        const address = addr.road
          ? addr.road
          : item.display_name.split(",").slice(1, 4).join(",").trim();
        const phone =
          item.extratags?.phone || item.extratags?.["contact:phone"] || "";
        const lower = `${name} ${item.type ?? ""} ${item.category ?? ""}`.toLowerCase();
        const hasParts =
          lower.includes("repuesto") ||
          lower.includes("refaccion") ||
          lower.includes("moto") ||
          item.category === "shop";

        return {
          id: `osm-${item.osm_id ?? item.place_id}`,
          name,
          city,
          category:
            lower.includes("moto")
              ? "Taller y repuestos de motos"
              : "Taller mecánico",
          address,
          phone,
          rating: 4.5,
          has_parts: hasParts,
          open_now: true,
          lat: parsedLat,
          lng: parsedLng,
          source: "osm",
        };
      })
      .filter((w): w is DiscoveredWorkshop => w !== null);
  } catch {
    return [];
  }
}

async function searchGooglePlaces(
  query: string,
  lat: number | null,
  lng: number | null,
): Promise<DiscoveredWorkshop[]> {
  const apiKey = process.env.GOOGLE_PLACES_API_KEY?.trim();
  if (!apiKey) return [];

  try {
    const params = new URLSearchParams({
      query,
      key: apiKey,
      language: "es",
    });
    if (lat !== null && lng !== null) {
      params.set("location", `${lat},${lng}`);
      params.set("radius", "35000");
    }
    const res = await fetch(
      `https://maps.googleapis.com/maps/api/place/textsearch/json?${params.toString()}`,
      { signal: AbortSignal.timeout(6000) },
    );
    if (!res.ok) return [];
    const data = (await res.json()) as {
      results?: Array<{
        place_id: string;
        name: string;
        formatted_address?: string;
        rating?: number;
        opening_hours?: { open_now?: boolean };
        geometry?: { location?: { lat: number; lng: number } };
      }>;
    };

    return (data.results ?? [])
      .filter((r) => r.geometry?.location)
      .map((r) => ({
        id: `g-${r.place_id}`,
        name: r.name,
        city: "",
        category: "Taller mecánico",
        address: r.formatted_address ?? "",
        phone: "",
        rating: r.rating ?? 4.5,
        has_parts: r.name.toLowerCase().includes("repuest"),
        open_now: r.opening_hours?.open_now ?? true,
        lat: r.geometry!.location!.lat,
        lng: r.geometry!.location!.lng,
        source: "google",
      }));
  } catch {
    return [];
  }
}

export async function GET(request: NextRequest) {
  const { searchParams } = request.nextUrl;
  const latParam = Number.parseFloat(searchParams.get("lat") ?? "");
  const lngParam = Number.parseFloat(searchParams.get("lng") ?? "");
  const q = (searchParams.get("q") ?? "").trim();

  const hasCoords = Number.isFinite(latParam) && Number.isFinite(lngParam);
  const lat = hasCoords ? latParam : null;
  const lng = hasCoords ? lngParam : null;

  const db = getDb();
  const localRows = db
    .prepare(
      "select * from workshops where status = 'Verificado' order by rating desc, created_at desc",
    )
    .all() as {
    id: string;
    name: string;
    city: string;
    category: string;
    address: string;
    phone: string;
    rating: number;
    has_parts: number;
    open_now: number;
    lat: number | null;
    lng: number | null;
  }[];

  const localWorkshops: DiscoveredWorkshop[] = localRows.map((w) => ({
    id: w.id,
    name: w.name,
    city: w.city || "",
    category: w.category,
    address: w.address,
    phone: w.phone || "",
    rating: Number(w.rating) || 4.5,
    has_parts: Boolean(w.has_parts),
    open_now: Boolean(w.open_now),
    lat: w.lat,
    lng: w.lng,
    source: "motokm",
  }));

  const geo =
    lat !== null && lng !== null
      ? await reverseGeocode(lat, lng)
      : { province: "", state: "", country: "", countryCode: "", label: "" };

  const regionTokens = [geo.province, geo.state, geo.country]
    .filter((p, idx, arr) => Boolean(p) && arr.indexOf(p) === idx)
    .join(" ");

  let osmWorkshops: DiscoveredWorkshop[] = [];
  if (q.length >= 2) {
    const queries: Array<{ q: string; bounded?: boolean; delta?: number }> = [
      { q: regionTokens ? `${q} ${geo.state || geo.province}` : q },
      { q: `taller ${q} ${geo.country}`.trim() },
      { q, bounded: true, delta: 1.2 },
    ];
    const results = await Promise.all(
      queries.map((item) =>
        searchNominatim(item.q, lat, lng, geo.countryCode, 15, {
          bounded: item.bounded,
          delta: item.delta,
        }),
      ),
    );
    osmWorkshops = results.flat();
  } else if (hasCoords) {
    const scope = geo.state || geo.province || "";
    const boundedQueries: Array<{ q: string; bounded: boolean; delta: number }> = [
      { q: "car_repair", bounded: true, delta: 0.75 },
      { q: "motorcycle_repair", bounded: true, delta: 0.75 },
      { q: "motorcycle", bounded: true, delta: 0.75 },
      { q: "car_parts", bounded: true, delta: 0.75 },
      { q: "tyres", bounded: true, delta: 0.75 },
      { q: "motos", bounded: true, delta: 0.75 },
      { q: `taller mecanico ${scope} ${geo.country}`.trim(), bounded: false, delta: 0.9 },
      { q: `taller motos ${scope} ${geo.country}`.trim(), bounded: false, delta: 0.9 },
    ];
    const results = await Promise.all(
      boundedQueries.map((item) =>
        searchNominatim(item.q, lat, lng, geo.countryCode, 20, {
          bounded: item.bounded,
          delta: item.delta,
        }),
      ),
    );
    osmWorkshops = results.flat();
  }

  const googlePromise =
    q.length >= 2 || hasCoords
      ? searchGooglePlaces(
          q.length >= 2
            ? `taller motos ${q} ${geo.province || geo.state}`.trim()
            : `taller mecanico motos ${geo.province || geo.state}`.trim(),
          lat,
          lng,
        )
      : Promise.resolve([]);

  const googleWorkshops = await googlePromise;

  // Deduplicar por id y proximidad/nombre
  const seen = new Set<string>();
  const combined: DiscoveredWorkshop[] = [];
  for (const w of [...localWorkshops, ...googleWorkshops, ...osmWorkshops]) {
    if (q.length >= 2) {
      const ql = q.toLowerCase();
      const matchesLocal =
        w.name.toLowerCase().includes(ql) ||
        w.city.toLowerCase().includes(ql) ||
        w.address.toLowerCase().includes(ql) ||
        w.category.toLowerCase().includes(ql);
      if (w.source === "motokm" && !matchesLocal) continue;
    }

    const key = `${w.id}`;
    const nameCoordKey = `${w.name.toLowerCase()}|${w.lat?.toFixed(3) ?? ""}|${w.lng?.toFixed(3) ?? ""}`;
    if (seen.has(key) || seen.has(nameCoordKey)) continue;
    seen.add(key);
    seen.add(nameCoordKey);
    combined.push(w);
  }

  // Si hay GPS y talleres de la provincia en OSM, ocultar los talleres seed lejanos (>500 km)
  let result = combined;
  if (lat !== null && lng !== null && osmWorkshops.length > 0 && q.length < 2) {
    const toRad = (deg: number) => (deg * Math.PI) / 180;
    const distKm = (aLat: number, aLng: number, bLat: number, bLng: number) => {
      const r = 6371;
      const dLat = toRad(bLat - aLat);
      const dLng = toRad(bLng - aLng);
      const h =
        Math.sin(dLat / 2) ** 2 +
        Math.cos(toRad(aLat)) * Math.cos(toRad(bLat)) * Math.sin(dLng / 2) ** 2;
      return 2 * r * Math.asin(Math.sqrt(h));
    };

    const filtered = combined.filter((w) => {
      if (w.source === "osm" || w.lat === null || w.lng === null) return true;
      const isSeeded = w.id === "ws-1" || w.id === "ws-2" || w.id === "ws-3";
      if (!isSeeded) return true;
      return distKm(lat, lng, w.lat, w.lng) <= 500;
    });
    if (filtered.length > 0) {
      result = filtered;
    }
  }

  return jsonResponse({
    location: geo,
    workshops: result,
  });
}
