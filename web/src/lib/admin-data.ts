export type AdminUser = {
  id: string;
  name: string;
  email: string;
  type: "Motociclista" | "Taller";
  motos: number;
  since: string;
  status: "Activo" | "Inactivo";
};

export type AdminBike = {
  id: string;
  brand: string;
  model: string;
  year: number;
  plate: string;
  owner: string;
  km: number;
  status: "Al día" | "Revisión cercana" | "Vencido";
};

export type AdminService = {
  id: string;
  bike: string;
  owner: string;
  type: string;
  date: string;
  km: number;
  cost: number;
  status: "Completado" | "Pendiente";
};

export type AdminWorkshop = {
  id: string;
  name: string;
  city: string;
  specialty: string;
  rating: number;
  parts: boolean;
  status: "Verificado" | "Pendiente";
};

export type AdminPart = {
  id: string;
  name: string;
  category: string;
  compatibility: string;
  priceFrom: number;
  priceTo: number;
  stock: "En stock" | "Bajo pedido";
};

export type AdminQuote = {
  id: string;
  part: string;
  client: string;
  stores: number;
  best: number;
  date: string;
  status: "Nueva" | "Enviada" | "Cerrada";
};

export const kpis = [
  {
    label: "Usuarios",
    value: "12,480",
    delta: "+8.2% este mes",
    positive: true,
    icon: "users",
  },
  {
    label: "Motos registradas",
    value: "18,932",
    delta: "+6.4% este mes",
    positive: true,
    icon: "bike",
  },
  {
    label: "Servicios del mes",
    value: "4,105",
    delta: "+12.1% este mes",
    positive: true,
    icon: "history",
  },
  {
    label: "Cotizaciones",
    value: "1,842",
    delta: "-2.3% este mes",
    positive: false,
    icon: "tag",
  },
];

export const monthlyRegistrations = [
  { month: "Ene", value: 420 },
  { month: "Feb", value: 510 },
  { month: "Mar", value: 480 },
  { month: "Abr", value: 640 },
  { month: "May", value: 720 },
  { month: "Jun", value: 690 },
  { month: "Jul", value: 810 },
  { month: "Ago", value: 760 },
  { month: "Sep", value: 880 },
  { month: "Oct", value: 940 },
  { month: "Nov", value: 890 },
  { month: "Dic", value: 1020 },
];

export const activity = [
  {
    id: "a1",
    title: "Nuevo usuario registrado",
    detail: "Ana Sofía Torres · Motoclub Querétaro",
    time: "hace 4 min",
    icon: "users",
  },
  {
    id: "a2",
    title: "Cotización respondida",
    detail: "MotoCenter HP respondió a Carlos Ramírez",
    time: "hace 22 min",
    icon: "tag",
  },
  {
    id: "a3",
    title: "Servicio registrado",
    detail: "Cambio de aceite · Yamaha R6 · 18,450 km",
    time: "hace 1 h",
    icon: "history",
  },
  {
    id: "a4",
    title: "Nuevo taller verificado",
    detail: "Repuestos El Rayo · Tijuana",
    time: "hace 3 h",
    icon: "pin",
  },
  {
    id: "a5",
    title: "Alerta enviada",
    detail: "320 motos con revisión cercana",
    time: "hace 5 h",
    icon: "bell",
  },
];

export const topWorkshops = [
  { name: "MotoCenter HP", city: "Monterrey", rating: 4.8, quotes: 312 },
  { name: "Concesionario oficial", city: "CDMX", rating: 4.9, quotes: 268 },
  { name: "Repuestos El Rayo", city: "Tijuana", rating: 4.5, quotes: 241 },
  { name: "Taller Rápido MX", city: "Guadalajara", rating: 4.6, quotes: 198 },
];

export const users: AdminUser[] = [
  { id: "u1", name: "Carlos Ramírez", email: "carlos.r@mail.com", type: "Motociclista", motos: 3, since: "12 ene 2026", status: "Activo" },
  { id: "u2", name: "Karla Méndez", email: "karla.m@mail.com", type: "Motociclista", motos: 2, since: "3 feb 2026", status: "Activo" },
  { id: "u3", name: "MotoCenter HP", email: "contacto@motocenterhp.mx", type: "Taller", motos: 0, since: "28 feb 2026", status: "Activo" },
  { id: "u4", name: "Jorge Ríos", email: "jorge.rios@mail.com", type: "Motociclista", motos: 4, since: "9 mar 2026", status: "Activo" },
  { id: "u5", name: "Repuestos El Rayo", email: "ventas@elrayo.mx", type: "Taller", motos: 0, since: "15 mar 2026", status: "Activo" },
  { id: "u6", name: "Luis Hernández", email: "luis.h@mail.com", type: "Motociclista", motos: 1, since: "2 abr 2026", status: "Inactivo" },
  { id: "u7", name: "Ana Sofía Torres", email: "ana.torres@mail.com", type: "Motociclista", motos: 2, since: "18 abr 2026", status: "Activo" },
];

export const bikes: AdminBike[] = [
  { id: "b1", brand: "Yamaha", model: "R6", year: 2021, plate: "4F2H-8K", owner: "Carlos Ramírez", km: 18450, status: "Revisión cercana" },
  { id: "b2", brand: "Bajaj", model: "Pulsar NS200", year: 2023, plate: "7G8L-2M", owner: "Carlos Ramírez", km: 6120, status: "Al día" },
  { id: "b3", brand: "KTM", model: "Duke 200", year: 2020, plate: "2J5N-9P", owner: "Carlos Ramírez", km: 32780, status: "Vencido" },
  { id: "b4", brand: "Honda", model: "CB 190R", year: 2022, plate: "9K3D-1T", owner: "Karla Méndez", km: 24900, status: "Al día" },
  { id: "b5", brand: "Italika", model: "FT150", year: 2024, plate: "5B7C-3V", owner: "Luis Hernández", km: 3180, status: "Al día" },
  { id: "b6", brand: "Suzuki", model: "Gixxer 250", year: 2021, plate: "8M2P-6R", owner: "Jorge Ríos", km: 41260, status: "Revisión cercana" },
];

export const services: AdminService[] = [
  { id: "s1", bike: "Yamaha R6", owner: "Carlos Ramírez", type: "Cambio de aceite", date: "15 mar 2026", km: 18000, cost: 850, status: "Completado" },
  { id: "s2", bike: "Pulsar NS200", owner: "Carlos Ramírez", type: "Pastillas de freno", date: "2 mar 2026", km: 6000, cost: 1200, status: "Completado" },
  { id: "s3", bike: "Yamaha R6", owner: "Carlos Ramírez", type: "Bujías iridium", date: "28 feb 2026", km: 17500, cost: 480, status: "Completado" },
  { id: "s4", bike: "Suzuki Gixxer 250", owner: "Jorge Ríos", type: "Ajuste de cadena", date: "5 abr 2026", km: 41000, cost: 300, status: "Pendiente" },
  { id: "s5", bike: "Honda CB 190R", owner: "Karla Méndez", type: "Servicio completo", date: "11 abr 2026", km: 24500, cost: 1450, status: "Completado" },
];

export const workshops: AdminWorkshop[] = [
  { id: "w1", name: "MotoCenter HP", city: "Monterrey", specialty: "Mecánica general", rating: 4.8, parts: true, status: "Verificado" },
  { id: "w2", name: "Concesionario oficial", city: "CDMX", specialty: "Servicio autorizado", rating: 4.9, parts: true, status: "Verificado" },
  { id: "w3", name: "Repuestos El Rayo", city: "Tijuana", specialty: "Refacciones", rating: 4.5, parts: true, status: "Verificado" },
  { id: "w4", name: "Taller Rápido MX", city: "Guadalajara", specialty: "Eléctrica", rating: 4.6, parts: false, status: "Pendiente" },
  { id: "w5", name: "Lavado & Detailing Pro", city: "Puebla", specialty: "Lavado", rating: 4.3, parts: false, status: "Pendiente" },
];

export const parts: AdminPart[] = [
  { id: "p1", name: "Pastillas de freno delanteras", category: "Frenos", compatibility: "Universal", priceFrom: 1850, priceTo: 2400, stock: "En stock" },
  { id: "p2", name: "Filtro de aceite", category: "Filtración", compatibility: "Universal", priceFrom: 320, priceTo: 450, stock: "En stock" },
  { id: "p3", name: "Bujías iridium", category: "Motor", compatibility: "Universal", priceFrom: 480, priceTo: 640, stock: "En stock" },
  { id: "p4", name: "Kit de arrastre", category: "Transmisión", compatibility: "Universal", priceFrom: 980, priceTo: 1450, stock: "Bajo pedido" },
  { id: "p5", name: "Aceite 10W-40 sintético", category: "Motor", compatibility: "Universal", priceFrom: 420, priceTo: 560, stock: "En stock" },
];

export const quotes: AdminQuote[] = [
  { id: "q1", part: "Pastillas de freno delanteras", client: "Carlos Ramírez", stores: 3, best: 1850, date: "12 abr 2026", status: "Nueva" },
  { id: "q2", part: "Filtro de aceite", client: "Karla Méndez", stores: 2, best: 320, date: "11 abr 2026", status: "Enviada" },
  { id: "q3", part: "Kit de arrastre", client: "Jorge Ríos", stores: 3, best: 980, date: "9 abr 2026", status: "Cerrada" },
  { id: "q4", part: "Bujías iridium", client: "Luis Hernández", stores: 2, best: 480, date: "7 abr 2026", status: "Enviada" },
  { id: "q5", part: "Aceite 10W-40 sintético", client: "Ana Sofía Torres", stores: 3, best: 420, date: "5 abr 2026", status: "Nueva" },
];
