export type Feature = {
  icon: string;
  title: string;
  desc: string;
};

export type Screen = {
  src: string;
  title: string;
  desc: string;
};

export type Module = {
  n: string;
  title: string;
  desc: string;
  screen: string;
  points: string[];
};

export type Step = {
  n: string;
  title: string;
  desc: string;
};

export type Stat = {
  value: number;
  decimals?: number;
  prefix?: string;
  suffix?: string;
  label: string;
};

export type Testimonial = {
  initials: string;
  name: string;
  role: string;
  city: string;
  quote: string;
  rating: number;
};

export type Plan = {
  name: string;
  tagline: string;
  monthly: number;
  yearly: number;
  cta: string;
  highlighted?: boolean;
  features: string[];
};

export type Faq = {
  q: string;
  a: string;
};

export type ComparisonRow = {
  label: string;
  motokm: string | boolean;
  libreta: string | boolean;
};

export type Resource = {
  tag: string;
  title: string;
  desc: string;
  readTime: string;
};

export type Banner = {
  src: string;
  tag: string;
  title: string;
  desc: string;
  cta: string;
  href: string;
};

export const site = {
  name: "MotoKm",
  tagline: "Tu moto al día, siempre",
  description:
    "Controla el kilometraje, recibe alertas de mantenimiento, encuentra talleres y cotiza repuestos. Funciona con cualquier marca y modelo de motocicleta.",

  nav: [
    { label: "Funciones", href: "#funciones" },
    { label: "Módulos", href: "#modulos" },
    { label: "Cómo funciona", href: "#como-funciona" },
    { label: "Precios", href: "#precios" },
    { label: "Preguntas", href: "#faq" },
  ],

  heroStats: [
    { value: "Todas", label: "Las marcas y modelos" },
    { value: "5", label: "Módulos integrados" },
    { value: "Gratis", label: "Para empezar" },
  ],

  banners: [
    {
      src: "/banners/banner-1.jpg",
      tag: "Mantenimiento",
      title: "Nunca más olvides un servicio",
      desc: "Alertas por kilometraje y fecha para cada moto de tu garage, con estados Al día, Revisión cercana y Vencido.",
      cta: "Ver funciones",
      href: "#funciones",
    },
    {
      src: "/banners/banner-2.jpg",
      tag: "Talleres",
      title: "El taller ideal, cerca de ti",
      desc: "Mecánicos, refaccionarías y concesionarios en el mapa con reseñas reales de otros motociclistas.",
      cta: "Explorar módulos",
      href: "#modulos",
    },
    {
      src: "/banners/banner-3.jpg",
      tag: "Repuestos",
      title: "Cotiza y ahorra en cada repuesto",
      desc: "Compara precios entre varias tiendas y elige la mejor oferta para cualquier marca y modelo.",
      cta: "Cómo funciona",
      href: "#como-funciona",
    },
    {
      src: "/banners/banner-4.jpg",
      tag: "Historial",
      title: "Todo el historial, siempre contigo",
      desc: "Cada cambio de aceite, frenos, bujías y servicio queda registrado con fecha, kilometraje y costo.",
      cta: "Ver pantallas",
      href: "#pantallas",
    },
    {
      src: "/banners/banner-5.jpg",
      tag: "Multi-marca",
      title: "Para cualquier moto que manejes",
      desc: "Desde una 150 de trabajo hasta una deportiva: agrega todas tus motos y contrólalas en un solo lugar.",
      cta: "Ver planes",
      href: "#precios",
    },
    {
      src: "/banners/banner-6.jpg",
      tag: "Comunidad",
      title: "Hecho para quienes ruedan",
      desc: "Únete a la comunidad que cuida su moto con datos, no con la memoria ni la libreta de siempre.",
      cta: "Comenzar gratis",
      href: "#descargar",
    },
  ] as Banner[],

  brands: [
    "Yamaha",
    "Honda",
    "Bajaj",
    "KTM",
    "Suzuki",
    "Italika",
    "Kawasaki",
    "BMW",
    "Vento",
    "Pulsar",
    "TVS",
    "Royal Enfield",
    "Ducati",
    "Harley-Davidson",
  ],

  statsBand: [
    { value: 12000, suffix: "+", label: "Motos registradas" },
    { value: 45, suffix: "+", label: "Talleres aliados" },
    { value: 98, suffix: "%", label: "Alertas atendidas a tiempo" },
    { value: 4.9, decimals: 1, label: "Calificación promedio" },
  ] as Stat[],

  features: [
    {
      icon: "gauge",
      title: "Kilometraje al día",
      desc: "Actualiza el odómetro en segundos y mantén el control real de cada moto.",
    },
    {
      icon: "bell",
      title: "Alertas preventivas",
      desc: "Avisos de Al día, Revisión cercana y Vencido según kilómetros o fecha.",
    },
    {
      icon: "history",
      title: "Historial completo",
      desc: "Cada servicio, costo y nota guardado por vehículo, siempre a la mano.",
    },
    {
      icon: "pin",
      title: "Talleres en el mapa",
      desc: "Encuentra mecánicos y refaccionarías cerca de ti con filtros por tipo.",
    },
    {
      icon: "tag",
      title: "Cotiza repuestos",
      desc: "Compara precios entre tiendas aliadas antes de comprar.",
    },
    {
      icon: "bolt",
      title: "Cualquier marca y modelo",
      desc: "Yamaha, Honda, Bajaj, KTM y todas las demás. Tu garage, tus reglas.",
    },
  ] satisfies Feature[],

  modules: [
    {
      n: "01",
      title: "Perfil y cuenta",
      desc: "Registro seguro, datos personales y preferencias de la app.",
      screen: "/screens/13-perfil.svg",
      points: [
        "Inicio de sesión con correo o redes",
        "Datos personales y foto de perfil",
        "Unidades (km), idioma y notificaciones",
      ],
    },
    {
      n: "02",
      title: "Mi Garage",
      desc: "Registra todas tus motos con foto, marca, modelo, año y placa.",
      screen: "/screens/04-garage-listado.svg",
      points: [
        "Varias motos, sin límite de marcas",
        "Foto, marca, modelo, año y placa",
        "Estado de cada moto de un vistazo",
      ],
    },
    {
      n: "03",
      title: "Mantenimiento preventivo",
      desc: "Historial, formularios y alertas por kilometraje o tiempo.",
      screen: "/screens/03-home-alertas.svg",
      points: [
        "Alertas: Al día, Revisión cercana y Vencido",
        "Historial con costo y notas por servicio",
        "Recordatorios por km o por fecha",
      ],
    },
    {
      n: "04",
      title: "Mapa y talleres",
      desc: "Talleres y tiendas cercanas con filtros de distancia y calificación.",
      screen: "/screens/09-mapa-talleres.svg",
      points: [
        "Pines de talleres y refaccionarías",
        "Filtros por tipo, distancia y estrellas",
        "Ruta y llamada directa desde la app",
      ],
    },
    {
      n: "05",
      title: "Cotización y repuestos",
      desc: "Catálogo compatible y comparación de precios entre tiendas.",
      screen: "/screens/12-precios-tiendas.svg",
      points: [
        "Categorías y búsqueda de refacciones",
        "Precios de varias tiendas aliadas",
        "Solicita cotización en un toque",
      ],
    },
  ] satisfies Module[],

  steps: [
    {
      n: "01",
      title: "Crea tu cuenta",
      desc: "Regístrate en menos de un minuto con tu correo. Sin tarjetas ni complicaciones.",
    },
    {
      n: "02",
      title: "Registra tus motos",
      desc: "Agrega cada moto con su marca, modelo, año y kilometraje actual.",
    },
    {
      n: "03",
      title: "Actualiza el kilometraje",
      desc: "Cada semana o cada viaje, registra el odómetro en segundos.",
    },
    {
      n: "04",
      title: "Recibe alertas y agenda",
      desc: "MotoKm te avisa antes del vencimiento y te acerca talleres cercanos.",
    },
  ] satisfies Step[],

  screens: [
    {
      src: "/screens/03-home-alertas.svg",
      title: "Panel de alertas",
      desc: "Todo el estado de tu moto de un vistazo.",
    },
    {
      src: "/screens/04-garage-listado.svg",
      title: "Mi Garage",
      desc: "Varias motos, distintas marcas.",
    },
    {
      src: "/screens/07-historial-servicios.svg",
      title: "Historial de servicios",
      desc: "Cada mantenimiento con su costo.",
    },
    {
      src: "/screens/09-mapa-talleres.svg",
      title: "Mapa de talleres",
      desc: "Encuentra ayuda cerca de ti.",
    },
    {
      src: "/screens/11-catalogo-repuestos.svg",
      title: "Repuestos",
      desc: "Catálogo por categoría.",
    },
    {
      src: "/screens/13-perfil.svg",
      title: "Tu perfil",
      desc: "Ajustes y preferencias.",
    },
  ] satisfies Screen[],

  comparison: [
    { label: "Kilometraje siempre actualizado", motokm: true, libreta: false },
    { label: "Alertas antes del vencimiento", motokm: true, libreta: false },
    { label: "Historial por cada moto", motokm: true, libreta: "Si lo recuerdas" },
    { label: "Varias motos y marcas", motokm: true, libreta: false },
    { label: "Talleres cerca de ti", motokm: true, libreta: false },
    { label: "Cotización de repuestos", motokm: true, libreta: false },
    { label: "Respaldo en la nube", motokm: true, libreta: false },
  ] satisfies ComparisonRow[],

  testimonials: [
    {
      initials: "LH",
      name: "Luis Hernández",
      role: "Motociclista urbano",
      city: "CDMX",
      quote:
        "Antes anotaba todo en una libreta que siempre perdía. Ahora MotoKm me avisa antes de que se me pase el servicio.",
      rating: 5,
    },
    {
      initials: "KM",
      name: "Karla Méndez",
      role: "Repartidora",
      city: "Guadalajara",
      quote:
        "Hago más de 60,000 km al año, no puedo fallar. Las alertas por kilometraje me salvaron el motor.",
      rating: 5,
    },
    {
      initials: "MC",
      name: "MotoCenter HP",
      role: "Taller aliado",
      city: "Monterrey",
      quote:
        "Publicamos nuestras refacciones y los clientes llegan directo con la cotización. Cero llamadas de más.",
      rating: 5,
    },
    {
      initials: "JR",
      name: "Jorge Ríos",
      role: "Motoviajero",
      city: "Puebla",
      quote:
        "Tengo una Honda y una KTM. Las dos en la misma app, cada una con su historial completo.",
      rating: 4,
    },
    {
      initials: "AT",
      name: "Ana Sofía Torres",
      role: "Motoclub",
      city: "Querétaro",
      quote:
        "Todo el club migró a MotoKm para llevar el mantenimiento al día antes de cada rodada.",
      rating: 5,
    },
    {
      initials: "ER",
      name: "Repuestos El Rayo",
      role: "Refaccionaría",
      city: "Tijuana",
      quote:
        "El catálogo compatible nos trajo clientes nuevos cada semana. Ya es parte de nuestra operación.",
      rating: 5,
    },
  ] satisfies Testimonial[],

  plans: [
    {
      name: "Gratis",
      tagline: "Para empezar a cuidar tu moto",
      monthly: 0,
      yearly: 0,
      cta: "Empezar gratis",
      features: [
        "1 moto registrada",
        "Alertas por kilometraje y fecha",
        "Historial de servicios ilimitado",
        "Mapa de talleres y refaccionarías",
      ],
    },
    {
      name: "Pro",
      tagline: "Para motociclistas serios",
      monthly: 99,
      yearly: 990,
      cta: "Hazte Pro",
      highlighted: true,
      features: [
        "Hasta 5 motos",
        "Recordatorios ilimitados",
        "Cotizaciones prioritarias",
        "Respaldo en la nube",
        "Exportar historial en PDF",
        "Sin anuncios",
      ],
    },
    {
      name: "Talleres",
      tagline: "Para talleres y refaccionarías",
      monthly: 399,
      yearly: 3990,
      cta: "Prueba 30 días",
      features: [
        "Perfil verificado en el mapa",
        "Catálogo de repuestos propio",
        "Hasta 200 respuestas a cotizaciones",
        "Estadísticas de visitas y ventas",
        "Varios usuarios por cuenta",
        "Soporte dedicado",
      ],
    },
  ] as Plan[],

  faq: [
    {
      q: "¿Funciona con cualquier marca y modelo?",
      a: "Sí. MotoKm no está atado a ninguna marca: registra Yamaha, Honda, Bajaj, KTM, Italika, Suzuki y cualquier otra, sin importar el año ni la cilindrada.",
    },
    {
      q: "¿La app se conecta a mi moto?",
      a: "No es necesario. Registras el kilometraje manualmente en segundos desde la app. Así funciona con cualquier moto, incluso las más antiguas o sin tecnología.",
    },
    {
      q: "¿Cómo se calculan las alertas?",
      a: "Configuras cada servicio con su intervalo (por ejemplo, aceite cada 5,000 km). MotoKm compara con tu kilometraje y con la fecha para avisarte con estados Al día, Revisión cercana o Vencido.",
    },
    {
      q: "¿Qué pasa si dejo de actualizar el kilometraje?",
      a: "Las alertas por kilometraje se detienen, pero los recordatorios por fecha siguen activos, así que nunca pierdes por completo el control del mantenimiento.",
    },
    {
      q: "¿Puedo tener varias motos?",
      a: "Sí. El plan Gratis incluye una moto y el plan Pro hasta cinco. Cada una lleva su propio historial, kilometraje y alertas.",
    },
    {
      q: "¿Puedo cotizar repuestos sin compromiso?",
      a: "Claro. Envías la cotización a las tiendas aliadas y comparas precios. Tú decides si la aceptas; no hay ninguna obligación de compra.",
    },
    {
      q: "¿Mis datos están seguros?",
      a: "Tus datos viajan cifrados y solo se usan para el funcionamiento de la app. Nunca vendemos tu información.",
    },
    {
      q: "¿Necesito internet todo el tiempo?",
      a: "Puedes registrar servicios sin conexión; la información se sincroniza automáticamente cuando recuperas internet.",
    },
  ] satisfies Faq[],

  resources: [
    {
      tag: "Mantenimiento",
      title: "Cada cuántos kilómetros cambiar el aceite según tu moto",
      desc: "Guía práctica para ajustar el intervalo de aceite sin depender del manual.",
      readTime: "5 min",
    },
    {
      tag: "Seguridad",
      title: "5 señales de que tus pastillas de freno ya no dan",
      desc: "Cómo escuchar, ver y sentir el momento exacto para cambiarlas.",
      readTime: "4 min",
    },
    {
      tag: "Principiantes",
      title: "Cómo leer el intervalo de servicio de tu manual",
      desc: "Traduce la tabla del manual a un calendario real de mantenimiento.",
      readTime: "6 min",
    },
  ] satisfies Resource[],

  footerColumns: [
    {
      title: "Producto",
      links: [
        { label: "Funciones", href: "#funciones" },
        { label: "Módulos", href: "#modulos" },
        { label: "Cómo funciona", href: "#como-funciona" },
        { label: "Precios", href: "#precios" },
      ],
    },
    {
      title: "Recursos",
      links: [
        { label: "Guías", href: "#recursos" },
        { label: "Preguntas frecuentes", href: "#faq" },
        { label: "Pantallas", href: "#pantallas" },
        { label: "Contacto", href: "#contacto" },
      ],
    },
    {
      title: "Talleres",
      links: [
        { label: "Únete como taller", href: "#precios" },
        { label: "Catálogo de repuestos", href: "#modulos" },
        { label: "Mapa de talleres", href: "#pantallas" },
        { label: "Cotizaciones", href: "#modulos" },
      ],
    },
  ],
};
