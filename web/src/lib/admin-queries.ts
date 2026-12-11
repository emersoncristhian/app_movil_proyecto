import type {
  AdminBike,
  AdminPart,
  AdminQuote,
  AdminService,
  AdminUser,
  AdminWorkshop,
} from "@/lib/admin-data";
import { getCurrentUser, isPartnerOrAdmin } from "./auth";
import { getDb } from "./db";

export type AdminSos = {
  id: string;
  client: string;
  bike: string;
  issue: string;
  location: string;
  lat: number | null;
  lng: number | null;
  date: string;
  status: "Abierta" | "En camino" | "Resuelta";
};

function formatShortDate(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return iso;
  return date.toLocaleDateString("es-MX", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });
}

function formatRelativeTime(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "";
  const diffMin = Math.max(0, Math.floor((Date.now() - date.getTime()) / 60000));
  if (diffMin < 1) return "ahora";
  if (diffMin < 60) return `hace ${diffMin} min`;
  const diffHrs = Math.floor(diffMin / 60);
  if (diffHrs < 24) return `hace ${diffHrs} h`;
  const diffDays = Math.floor(diffHrs / 24);
  return `hace ${diffDays} d`;
}

export async function getAdminUsers(): Promise<AdminUser[]> {
  const currentUser = await getCurrentUser();
  if (!currentUser) return [];

  const db = getDb();
  const rows = (
    currentUser.role === "admin"
      ? db
          .prepare(
            `select u.id, u.full_name, u.email, u.account_type, u.status, u.created_at,
                    (select count(*) from motorcycles m where m.user_id = u.id) as motos
             from users u order by u.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select u.id, u.full_name, u.email, u.account_type, u.status, u.created_at,
                    (select count(*) from motorcycles m where m.user_id = u.id) as motos
             from users u where u.id = ?`,
          )
          .all(currentUser.id)
  ) as {
    id: string;
    full_name: string;
    email: string;
    account_type: "Motociclista" | "Taller";
    status: "Activo" | "Inactivo";
    created_at: string;
    motos: number;
  }[];

  return rows.map((u) => ({
    id: u.id,
    name: u.full_name,
    email: u.email,
    type: u.account_type,
    motos: u.motos,
    since: formatShortDate(u.created_at),
    status: u.status,
  }));
}

export async function getAdminBikes(): Promise<AdminBike[]> {
  const currentUser = await getCurrentUser();
  if (!currentUser) return [];

  const db = getDb();
  const rows = (
    currentUser.role === "admin"
      ? db
          .prepare(
            `select m.id, m.brand, m.model, m.year, m.plate, m.current_km, m.status, u.full_name as owner
             from motorcycles m join users u on u.id = m.user_id
             order by m.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select m.id, m.brand, m.model, m.year, m.plate, m.current_km, m.status, u.full_name as owner
             from motorcycles m join users u on u.id = m.user_id
             where m.user_id = ? order by m.created_at desc`,
          )
          .all(currentUser.id)
  ) as {
    id: string;
    brand: string;
    model: string;
    year: number;
    plate: string;
    current_km: number;
    status: "Al día" | "Revisión cercana" | "Vencido";
    owner: string;
  }[];

  return rows.map((b) => ({
    id: b.id,
    brand: b.brand,
    model: b.model,
    year: b.year,
    plate: b.plate,
    owner: b.owner,
    km: b.current_km,
    status: b.status,
  }));
}

export async function getAdminServices(): Promise<AdminService[]> {
  const currentUser = await getCurrentUser();
  if (!currentUser) return [];

  const db = getDb();
  const rows = (
    currentUser.role === "admin"
      ? db
          .prepare(
            `select s.id, s.title, s.service_date, s.recorded_km, s.cost, s.status,
                    m.brand || ' ' || m.model as bike, u.full_name as owner
             from services s
             join motorcycles m on m.id = s.motorcycle_id
             join users u on u.id = s.user_id
             order by s.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select s.id, s.title, s.service_date, s.recorded_km, s.cost, s.status,
                    m.brand || ' ' || m.model as bike, u.full_name as owner
             from services s
             join motorcycles m on m.id = s.motorcycle_id
             join users u on u.id = s.user_id
             where s.user_id = ? order by s.created_at desc`,
          )
          .all(currentUser.id)
  ) as {
    id: string;
    title: string;
    service_date: string;
    recorded_km: number;
    cost: number;
    status: string;
    bike: string;
    owner: string;
  }[];

  return rows.map((s) => ({
    id: s.id,
    bike: s.bike,
    owner: s.owner,
    type: s.title,
    date: formatShortDate(s.service_date),
    km: s.recorded_km,
    cost: Number(s.cost) || 0,
    status: s.status === "Completado" ? "Completado" : "Pendiente",
  }));
}

export async function getAdminWorkshops(): Promise<AdminWorkshop[]> {
  const db = getDb();
  const rows = db
    .prepare(
      "select id, name, city, category, rating, has_parts, status from workshops order by created_at desc",
    )
    .all() as {
    id: string;
    name: string;
    city: string;
    category: string;
    rating: number;
    has_parts: number;
    status: "Verificado" | "Pendiente";
  }[];

  return rows.map((w) => ({
    id: w.id,
    name: w.name,
    city: w.city || "Sin ciudad",
    specialty: w.category,
    rating: Number(w.rating) || 4.5,
    parts: Boolean(w.has_parts),
    status: w.status,
  }));
}

export async function getAdminParts(): Promise<AdminPart[]> {
  const db = getDb();
  const parts = db
    .prepare(
      "select id, name, category, compatibility, stock from spare_parts order by created_at desc",
    )
    .all() as {
    id: string;
    name: string;
    category: string;
    compatibility: string;
    stock: "En stock" | "Bajo pedido";
  }[];

  const offers = db
    .prepare("select part_id, price from store_offers")
    .all() as { part_id: string; price: number }[];

  const pricesByPart = new Map<string, number[]>();
  for (const offer of offers) {
    const arr = pricesByPart.get(offer.part_id) ?? [];
    arr.push(Number(offer.price));
    pricesByPart.set(offer.part_id, arr);
  }

  return parts.map((p) => {
    const prices = pricesByPart.get(p.id) ?? [];
    return {
      id: p.id,
      name: p.name,
      category: p.category,
      compatibility: p.compatibility,
      priceFrom: prices.length > 0 ? Math.min(...prices) : 0,
      priceTo: prices.length > 0 ? Math.max(...prices) : 0,
      stock: p.stock,
    };
  });
}

export async function getAdminSosRequests(): Promise<AdminSos[]> {
  const currentUser = await getCurrentUser();
  if (!currentUser) return [];

  const db = getDb();
  const rows = (
    isPartnerOrAdmin(currentUser)
      ? db
          .prepare(
            `select s.id, s.bike_label, s.issue_type, s.location_label, s.lat, s.lng, s.status, s.created_at, u.full_name as client
             from sos_requests s join users u on u.id = s.user_id
             order by s.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select s.id, s.bike_label, s.issue_type, s.location_label, s.lat, s.lng, s.status, s.created_at, u.full_name as client
             from sos_requests s join users u on u.id = s.user_id
             where s.user_id = ? order by s.created_at desc`,
          )
          .all(currentUser.id)
  ) as {
    id: string;
    bike_label: string;
    issue_type: string;
    location_label: string;
    lat: number | null;
    lng: number | null;
    status: "Abierta" | "En camino" | "Resuelta";
    created_at: string;
    client: string;
  }[];

  return rows.map((s) => ({
    id: s.id,
    client: s.client,
    bike: s.bike_label || "Sin especificar",
    issue: s.issue_type,
    location:
      s.location_label ||
      (s.lat !== null && s.lng !== null
        ? `${s.lat.toFixed(4)}, ${s.lng.toFixed(4)}`
        : "Sin GPS"),
    lat: s.lat,
    lng: s.lng,
    date: formatShortDate(s.created_at),
    status: s.status,
  }));
}

export async function getAdminQuotes(): Promise<AdminQuote[]> {
  const currentUser = await getCurrentUser();
  if (!currentUser) return [];

  const db = getDb();
  const rows = (
    isPartnerOrAdmin(currentUser)
      ? db
          .prepare(
            `select q.id, q.part_name, q.stores_count, q.best_price, q.status, q.created_at, u.full_name as client
             from quotes q join users u on u.id = q.user_id
             order by q.created_at desc`,
          )
          .all()
      : db
          .prepare(
            `select q.id, q.part_name, q.stores_count, q.best_price, q.status, q.created_at, u.full_name as client
             from quotes q join users u on u.id = q.user_id
             where q.user_id = ? order by q.created_at desc`,
          )
          .all(currentUser.id)
  ) as {
    id: string;
    part_name: string;
    stores_count: number;
    best_price: number;
    status: "Nueva" | "Enviada" | "Cerrada";
    created_at: string;
    client: string;
  }[];

  return rows.map((q) => ({
    id: q.id,
    part: q.part_name,
    client: q.client,
    stores: q.stores_count,
    best: Number(q.best_price) || 0,
    date: formatShortDate(q.created_at),
    status: q.status,
  }));
}

const MONTH_LABELS = [
  "Ene",
  "Feb",
  "Mar",
  "Abr",
  "May",
  "Jun",
  "Jul",
  "Ago",
  "Sep",
  "Oct",
  "Nov",
  "Dic",
];

export async function getDashboardData() {
  const currentUser = await getCurrentUser();
  const db = getDb();
  const isAdmin = currentUser?.role === "admin";
  const userId = currentUser?.id ?? "";

  const usersCount = (
    isAdmin
      ? (db.prepare("select count(*) as c from users").get() as { c: number }).c
      : 1
  );

  const bikesList = (
    isAdmin
      ? db.prepare("select id, status, created_at from motorcycles").all()
      : db
          .prepare(
            "select id, status, created_at from motorcycles where user_id = ?",
          )
          .all(userId)
  ) as { id: string; status: string; created_at: string }[];

  const servicesList = (
    isAdmin
      ? db
          .prepare(
            `select s.id, s.title, s.recorded_km, s.status, s.created_at, m.brand, m.model
             from services s join motorcycles m on m.id = s.motorcycle_id
             order by s.created_at desc limit 5`,
          )
          .all()
      : db
          .prepare(
            `select s.id, s.title, s.recorded_km, s.status, s.created_at, m.brand, m.model
             from services s join motorcycles m on m.id = s.motorcycle_id
             where s.user_id = ? order by s.created_at desc limit 5`,
          )
          .all(userId)
  ) as {
    id: string;
    title: string;
    recorded_km: number;
    status: string;
    created_at: string;
    brand: string;
    model: string;
  }[];

  const totalServicesCount = (
    isAdmin
      ? (db.prepare("select count(*) as c from services").get() as { c: number })
          .c
      : (
          db
            .prepare("select count(*) as c from services where user_id = ?")
            .get(userId) as { c: number }
        ).c
  );

  const quotesCount = (
    isAdmin
      ? (db.prepare("select count(*) as c from quotes").get() as { c: number })
          .c
      : (
          db
            .prepare("select count(*) as c from quotes where user_id = ?")
            .get(userId) as { c: number }
        ).c
  );

  const topWorkshops = db
    .prepare(
      "select name, city, rating from workshops order by rating desc limit 4",
    )
    .all() as { name: string; city: string; rating: number }[];

  const monthlyCounts = new Array<number>(12).fill(0);
  for (const bike of bikesList) {
    const dt = new Date(bike.created_at);
    if (!Number.isNaN(dt.getTime())) {
      monthlyCounts[dt.getMonth()] += 1;
    }
  }

  const statusOrder = ["Al día", "Revisión cercana", "Vencido"] as const;
  const alerts = statusOrder.map((status) => ({
    status,
    count: bikesList.filter((b) => b.status === status).length,
  }));

  const pendingAlertsCount = bikesList.filter(
    (b) => b.status === "Revisión cercana" || b.status === "Vencido",
  ).length;

  return {
    kpis: [
      {
        label: "Usuarios",
        value: usersCount.toLocaleString("es-MX"),
        delta: "SQLite local",
        positive: true,
        icon: "users",
      },
      {
        label: "Motos registradas",
        value: bikesList.length.toLocaleString("es-MX"),
        delta: "SQLite local",
        positive: true,
        icon: "bike",
      },
      {
        label: "Servicios",
        value: totalServicesCount.toLocaleString("es-MX"),
        delta: "SQLite local",
        positive: true,
        icon: "history",
      },
      {
        label: "Cotizaciones",
        value: quotesCount.toLocaleString("es-MX"),
        delta: "SQLite local",
        positive: true,
        icon: "tag",
      },
    ],
    monthlyRegistrations: MONTH_LABELS.map((month, idx) => ({
      month,
      value: monthlyCounts[idx],
    })),
    alerts,
    totalBikes: bikesList.length,
    pendingAlertsCount,
    activity: servicesList.map((s) => ({
      id: s.id,
      title: `Servicio: ${s.title}`,
      detail: `${s.brand} ${s.model} · ${Number(s.recorded_km).toLocaleString("es-MX")} km · ${s.status}`,
      time: formatRelativeTime(s.created_at),
      icon: "history",
    })),
    topWorkshops: topWorkshops.map((w) => ({
      name: w.name,
      city: w.city || "Sin ciudad",
      rating: Number(w.rating) || 4.5,
    })),
  };
}
