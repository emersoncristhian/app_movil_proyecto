import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { DatabaseSync } from "node:sqlite";

const DATA_DIR = path.join(process.cwd(), "data");
const DB_PATH = path.join(DATA_DIR, "motokm.db");

const globalForDb = globalThis as unknown as {
  __motokmDb?: DatabaseSync;
};

export function hashPassword(password: string): string {
  const salt = crypto.randomBytes(16).toString("hex");
  const derived = crypto.scryptSync(password, salt, 64).toString("hex");
  return `${salt}:${derived}`;
}

export function verifyPassword(password: string, stored: string): boolean {
  const [salt, originalHex] = stored.split(":");
  if (!salt || !originalHex) return false;
  const derived = crypto.scryptSync(password, salt, 64);
  const original = Buffer.from(originalHex, "hex");
  if (derived.length !== original.length) return false;
  return crypto.timingSafeEqual(derived, original);
}

function initSchema(db: DatabaseSync) {
  db.exec(`
    PRAGMA journal_mode = WAL;
    PRAGMA foreign_keys = ON;

    create table if not exists users (
      id text primary key,
      full_name text not null,
      email text not null unique,
      password_hash text not null,
      account_type text not null default 'Motociclista',
      role text not null default 'user',
      status text not null default 'Activo',
      created_at text not null default (datetime('now'))
    );

    create table if not exists motorcycles (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      brand text not null,
      model text not null,
      year integer not null,
      plate text not null,
      current_km integer not null default 0,
      status text not null default 'Al día',
      photo_url text,
      created_at text not null default (datetime('now')),
      updated_at text not null default (datetime('now'))
    );

    create table if not exists services (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      motorcycle_id text not null references motorcycles(id) on delete cascade,
      title text not null,
      category text not null default 'General',
      status text not null default 'Completado',
      due_km integer not null default 0,
      recorded_km integer not null default 0,
      cost real not null default 0,
      service_date text not null default (date('now')),
      notes text not null default '',
      created_at text not null default (datetime('now'))
    );

    create table if not exists notifications (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      motorcycle_id text references motorcycles(id) on delete set null,
      title text not null,
      description text not null,
      type text not null default 'info',
      is_read integer not null default 0,
      created_at text not null default (datetime('now'))
    );

    create table if not exists workshops (
      id text primary key,
      name text not null,
      city text not null default '',
      category text not null,
      address text not null,
      phone text not null default '',
      rating real not null default 4.5,
      has_parts integer not null default 0,
      open_now integer not null default 1,
      status text not null default 'Verificado',
      lat real,
      lng real,
      created_at text not null default (datetime('now'))
    );

    create table if not exists spare_parts (
      id text primary key,
      name text not null,
      category text not null,
      compatibility text not null,
      stock text not null default 'En stock',
      created_at text not null default (datetime('now'))
    );

    create table if not exists store_offers (
      id text primary key,
      part_id text not null references spare_parts(id) on delete cascade,
      store_name text not null,
      price real not null,
      distance text not null default '1.5 km',
      in_stock integer not null default 1,
      rating real not null default 4.5,
      created_at text not null default (datetime('now'))
    );

    create table if not exists quotes (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      part_id text references spare_parts(id) on delete set null,
      part_name text not null,
      stores_count integer not null default 1,
      best_price real not null default 0,
      status text not null default 'Nueva',
      response_price real,
      response_notes text not null default '',
      workshop_name text not null default '',
      created_at text not null default (datetime('now'))
    );

    create table if not exists sos_requests (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      motorcycle_id text references motorcycles(id) on delete set null,
      bike_label text not null default '',
      issue_type text not null,
      notes text not null default '',
      lat real,
      lng real,
      location_label text not null default '',
      status text not null default 'Abierta',
      responder_name text not null default '',
      created_at text not null default (datetime('now'))
    );

    create table if not exists bike_documents (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      motorcycle_id text references motorcycles(id) on delete set null,
      doc_type text not null,
      doc_number text not null default '',
      expires_on text not null,
      notes text not null default '',
      created_at text not null default (datetime('now'))
    );

    create table if not exists fuel_logs (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      motorcycle_id text not null references motorcycles(id) on delete cascade,
      odometer_km integer not null,
      liters real not null,
      total_cost real not null,
      full_tank integer not null default 1,
      fill_date text not null default (date('now')),
      notes text not null default '',
      created_at text not null default (datetime('now'))
    );

    create table if not exists newsletter_subscribers (
      id text primary key,
      email text not null unique,
      created_at text not null default (datetime('now'))
    );

    create table if not exists password_resets (
      id text primary key,
      user_id text not null references users(id) on delete cascade,
      code text not null,
      expires_at text not null,
      used integer not null default 0,
      created_at text not null default (datetime('now'))
    );
  `);
}

function seedIfEmpty(db: DatabaseSync) {
  const row = db.prepare("select count(*) as count from users").get() as {
    count: number;
  };
  if (row.count > 0) return;

  const adminId = "usr-admin-1";
  const carlosId = "usr-carlos-1";

  const insertUser = db.prepare(
    `insert into users (id, full_name, email, password_hash, account_type, role, status, created_at)
     values (?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  insertUser.run(
    adminId,
    "Admin MotoKm",
    "admin@motokm.app",
    hashPassword("admin123"),
    "Taller",
    "admin",
    "Activo",
    "2026-01-10T10:00:00.000Z",
  );
  insertUser.run(
    carlosId,
    "Carlos Ramírez",
    "carlos.r@mail.com",
    hashPassword("moto1234"),
    "Motociclista",
    "user",
    "Activo",
    "2026-01-12T10:00:00.000Z",
  );

  const insertBike = db.prepare(
    `insert into motorcycles (id, user_id, brand, model, year, plate, current_km, status, created_at, updated_at)
     values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  insertBike.run(
    "bike-1",
    carlosId,
    "Yamaha",
    "R6",
    2021,
    "4F2H-8K",
    18450,
    "Revisión cercana",
    "2026-01-15T12:00:00.000Z",
    new Date().toISOString(),
  );
  insertBike.run(
    "bike-2",
    carlosId,
    "Bajaj",
    "Pulsar NS200",
    2023,
    "7G8L-2M",
    6120,
    "Al día",
    "2026-02-05T12:00:00.000Z",
    new Date().toISOString(),
  );
  insertBike.run(
    "bike-3",
    carlosId,
    "KTM",
    "Duke 200",
    2020,
    "2J5N-9P",
    32780,
    "Vencido",
    "2026-03-01T12:00:00.000Z",
    new Date().toISOString(),
  );

  const insertService = db.prepare(
    `insert into services (id, user_id, motorcycle_id, title, category, status, due_km, recorded_km, cost, service_date, notes, created_at)
     values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  insertService.run(
    "srv-1",
    carlosId,
    "bike-1",
    "Pastillas de freno",
    "Frenos",
    "Vencido",
    18000,
    18000,
    1200,
    "2026-03-10",
    "Reemplazo pendiente por desgaste.",
    "2026-03-10T10:00:00.000Z",
  );
  insertService.run(
    "srv-2",
    carlosId,
    "bike-1",
    "Aceite y filtro",
    "Aceite",
    "Revisión cercana",
    18770,
    18450,
    850,
    "2026-03-18",
    "Cambio próximo cada 5,000 km.",
    "2026-03-18T10:00:00.000Z",
  );
  insertService.run(
    "srv-3",
    carlosId,
    "bike-1",
    "Cambio de aceite",
    "Aceite",
    "Completado",
    18000,
    18000,
    850,
    "2026-03-15",
    "Aceite 10W-40 sintético completo, filtro nuevo.",
    "2026-03-15T10:00:00.000Z",
  );
  insertService.run(
    "srv-4",
    carlosId,
    "bike-2",
    "Pastillas de freno delanteras",
    "Frenos",
    "Completado",
    6000,
    6000,
    1200,
    "2026-03-02",
    "Reemplazo de pastillas cerámicas delanteras.",
    "2026-03-02T10:00:00.000Z",
  );

  const insertNotif = db.prepare(
    `insert into notifications (id, user_id, motorcycle_id, title, description, type, is_read, created_at)
     values (?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  insertNotif.run(
    "notif-1",
    carlosId,
    "bike-1",
    "¡Servicio de frenos vencido!",
    "Las pastillas de tu Yamaha R6 superaron los 18,000 km.",
    "alert",
    0,
    new Date(Date.now() - 2 * 3600 * 1000).toISOString(),
  );
  insertNotif.run(
    "notif-2",
    carlosId,
    "bike-1",
    "Cambio de aceite próximo",
    "Faltan 320 km para el siguiente cambio de aceite.",
    "warning",
    0,
    new Date(Date.now() - 24 * 3600 * 1000).toISOString(),
  );

  const insertWorkshop = db.prepare(
    `insert into workshops (id, name, city, category, address, phone, rating, has_parts, open_now, status, lat, lng)
     values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
  );
  insertWorkshop.run(
    "ws-1",
    "MotoCenter HP",
    "Ciudad de México",
    "Mecánica general",
    "Av. Insurgentes Sur 1420",
    "+52 55 1234 5678",
    4.8,
    1,
    1,
    "Verificado",
    19.3665,
    -99.1816,
  );
  insertWorkshop.run(
    "ws-2",
    "Taller Especializado Yamaha",
    "Ciudad de México",
    "Concesionario y taller",
    "Calle Durango 88",
    "+52 55 9876 5432",
    4.9,
    1,
    1,
    "Verificado",
    19.4202,
    -99.1669,
  );
  insertWorkshop.run(
    "ws-3",
    "Refacciones & Frenos El Pistón",
    "Ciudad de México",
    "Solo refaccionaría",
    "Calzada de Tlalpan 504",
    "+52 55 4567 8901",
    4.6,
    1,
    0,
    "Verificado",
    19.3878,
    -99.1394,
  );

  const insertPart = db.prepare(
    `insert into spare_parts (id, name, category, compatibility, stock) values (?, ?, ?, ?, ?)`,
  );
  insertPart.run("part-1", "Pastillas de freno sinterizadas", "Frenos", "Yamaha R6 (2017-2023)", "En stock");
  insertPart.run("part-2", "Aceite 10W-40 4T Sintético 1L", "Motor", "Universal multimarca", "En stock");
  insertPart.run("part-3", "Bujía NGK Laser Iridium CR9EIA-9", "Motor", "Yamaha R6 / R1 / MT-09", "En stock");
  insertPart.run("part-4", "Cadena DID 525VX3 Gold 120L", "Transmisión", "Motos deportivas 600cc+", "Bajo pedido");

  const insertOffer = db.prepare(
    `insert into store_offers (id, part_id, store_name, price, distance, in_stock, rating) values (?, ?, ?, ?, ?, ?, ?)`,
  );
  insertOffer.run("off-1", "part-1", "MotoStore Insurgentes", 650, "1.2 km", 1, 4.9);
  insertOffer.run("off-2", "part-1", "Refacciones Express", 690, "2.5 km", 1, 4.7);
  insertOffer.run("off-3", "part-2", "Lubricentro Central", 280, "0.8 km", 1, 4.8);
  insertOffer.run("off-4", "part-2", "MotoCenter HP", 295, "1.2 km", 1, 4.9);
  insertOffer.run("off-5", "part-3", "Refaccionaria El Pistón", 240, "3.1 km", 1, 4.6);
  insertOffer.run("off-6", "part-4", "Racing Parts MX", 1850, "5.2 km", 1, 4.9);

  db.prepare(
    `insert into quotes (id, user_id, part_id, part_name, stores_count, best_price, status)
     values (?, ?, ?, ?, ?, ?, ?)`,
  ).run("q-1", carlosId, "part-1", "Pastillas de freno sinterizadas", 2, 650, "Nueva");

  const nextMonth = new Date(Date.now() + 12 * 86400 * 1000).toISOString().split("T")[0];
  const nextYear = new Date(Date.now() + 180 * 86400 * 1000).toISOString().split("T")[0];
  db.prepare(
    `insert into bike_documents (id, user_id, motorcycle_id, doc_type, doc_number, expires_on, notes)
     values (?, ?, ?, ?, ?, ?, ?)`,
  ).run("doc-1", carlosId, "bike-1", "SOAT", "SOAT-984512", nextMonth, "Póliza anual vigente");
  db.prepare(
    `insert into bike_documents (id, user_id, motorcycle_id, doc_type, doc_number, expires_on, notes)
     values (?, ?, ?, ?, ?, ?, ?)`,
  ).run("doc-2", carlosId, "bike-1", "Revisión Técnica", "CITV-44210", nextYear, "Aprobada sin observaciones");

  db.prepare(
    `insert into fuel_logs (id, user_id, motorcycle_id, odometer_km, liters, total_cost, full_tank, fill_date, notes)
     values (?, ?, ?, ?, ?, ?, 1, ?, ?)`,
  ).run("fuel-1", carlosId, "bike-1", 18150, 12.5, 240, "2026-12-01", "Gasolina 95 octanos");
  db.prepare(
    `insert into fuel_logs (id, user_id, motorcycle_id, odometer_km, liters, total_cost, full_tank, fill_date, notes)
     values (?, ?, ?, ?, ?, ?, 1, ?, ?)`,
  ).run("fuel-2", carlosId, "bike-1", 18450, 10.0, 195, "2026-12-08", "Tanque lleno en ruta");
}

export function recalculateBikeAlerts(
  db: DatabaseSync,
  bikeId: string,
  newKm: number,
) {
  const bike = db
    .prepare("select id, user_id, brand, model from motorcycles where id = ?")
    .get(bikeId) as
    | { id: string; user_id: string; brand: string; model: string }
    | undefined;
  if (!bike) return;

  const activeServices = db
    .prepare(
      "select id, title, due_km, status from services where motorcycle_id = ? and status != 'Completado'",
    )
    .all(bikeId) as {
    id: string;
    title: string;
    due_km: number;
    status: string;
  }[];

  const now = new Date().toISOString();
  let hasOverdue = false;
  let hasNear = false;

  for (const srv of activeServices) {
    if (srv.due_km <= 0) continue;
    let nextStatus = "Al día";
    if (newKm >= srv.due_km) {
      nextStatus = "Vencido";
      hasOverdue = true;
    } else if (srv.due_km - newKm <= 500) {
      nextStatus = "Revisión cercana";
      hasNear = true;
    }

    if (nextStatus !== srv.status) {
      db.prepare("update services set status = ? where id = ?").run(
        nextStatus,
        srv.id,
      );

      if (nextStatus === "Vencido" || nextStatus === "Revisión cercana") {
        const isOverdue = nextStatus === "Vencido";
        const diffKm = Math.abs(srv.due_km - newKm);
        db.prepare(
          `insert into notifications (id, user_id, motorcycle_id, title, description, type, is_read, created_at)
           values (?, ?, ?, ?, ?, ?, 0, ?)`,
        ).run(
          `notif-${crypto.randomUUID()}`,
          bike.user_id,
          bike.id,
          isOverdue ? `¡${srv.title} vencido!` : `${srv.title} próximo`,
          isOverdue
            ? `Tu ${bike.brand} ${bike.model} superó el servicio de ${srv.title} por ${diffKm} km.`
            : `Faltan ${diffKm} km para ${srv.title} en tu ${bike.brand} ${bike.model}.`,
          isOverdue ? "alert" : "warning",
          now,
        );
      }
    } else if (srv.status === "Vencido") {
      hasOverdue = true;
    } else if (srv.status === "Revisión cercana") {
      hasNear = true;
    }
  }

  const bikeStatus = hasOverdue
    ? "Vencido"
    : hasNear
      ? "Revisión cercana"
      : "Al día";

  db.prepare(
    "update motorcycles set status = ?, updated_at = ? where id = ?",
  ).run(bikeStatus, now, bikeId);
}

export function getDb(): DatabaseSync {
  if (globalForDb.__motokmDb) {
    return globalForDb.__motokmDb;
  }

  fs.mkdirSync(DATA_DIR, { recursive: true });
  const db = new DatabaseSync(DB_PATH);
  initSchema(db);
  migrateWorkshopsCoords(db);
  seedIfEmpty(db);
  globalForDb.__motokmDb = db;
  return db;
}

function migrateWorkshopsCoords(db: DatabaseSync) {
  const cols = db.prepare("pragma table_info(workshops)").all() as {
    name: string;
  }[];
  const names = new Set(cols.map((c) => c.name));
  if (!names.has("lat")) {
    db.exec("alter table workshops add column lat real");
  }
  if (!names.has("lng")) {
    db.exec("alter table workshops add column lng real");
  }
  db.prepare(
    "update workshops set lat = 19.3665, lng = -99.1816 where id = 'ws-1' and lat is null",
  ).run();
  db.prepare(
    "update workshops set lat = 19.4202, lng = -99.1669 where id = 'ws-2' and lat is null",
  ).run();
  db.prepare(
    "update workshops set lat = 19.3878, lng = -99.1394 where id = 'ws-3' and lat is null",
  ).run();

  const quoteCols = db.prepare("pragma table_info(quotes)").all() as {
    name: string;
  }[];
  const quoteNames = new Set(quoteCols.map((c) => c.name));
  if (!quoteNames.has("response_price")) {
    db.exec("alter table quotes add column response_price real");
  }
  if (!quoteNames.has("response_notes")) {
    db.exec("alter table quotes add column response_notes text not null default ''");
  }
  if (!quoteNames.has("workshop_name")) {
    db.exec("alter table quotes add column workshop_name text not null default ''");
  }
}
