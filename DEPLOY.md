# Guía de Despliegue y Producción — MotoKm

Esta guía describe cómo preparar **MotoKm** (backend Next.js + SQLite y app móvil Flutter) para pruebas en red local (Wi-Fi) y despliegue en producción.

---

## 1. Variables de entorno del backend (`web/.env.local`)

Copia `web/.env.example` a `web/.env.local` y configura las variables necesarias:

```env
# Obligatorio en producción: clave larga y aleatoria para firmar tokens JWT/HMAC
MOTOKM_SESSION_SECRET=reemplaza_con_una_clave_larga_y_aleatoria_de_32_caracteres

# Opcional: mejora la cobertura de talleres en ruta combinando OpenStreetMap + Google Places
GOOGLE_PLACES_API_KEY=

# Opcional: envío real de códigos de recuperación de contraseña por correo vía Resend
RESEND_API_KEY=
EMAIL_FROM=MotoKm <onboarding@resend.dev>
```

> **Nota de seguridad:** Si `NODE_ENV=production` y `MOTOKM_SESSION_SECRET` no está definido, el servidor emitirá una advertencia en consola. Nunca subas `.env.local` ni `web/data/` al repositorio.

---

## 2. Despliegue del Backend y Panel Admin (`web/`)

El servidor Next.js incluye la API REST (`/api/*`), almacenamiento local de imágenes (`/api/uploads/*`), transmisión en tiempo real vía SSE (`/api/events`) y base de datos SQLite integrada (`web/data/motokm.db`, Node.js 24+).

```bash
cd web
npm install
npx tsc --noEmit
npm run build
npm run start
```

### Rutas principales disponibles
- `/` — Landing pública y descarga / acceso web
- `/admin` — Panel administrativo y de talleres en tiempo real (escucha `/api/events`)
- `/api/health` — Verificación de estado y base de datos
- `/api/auth/forgot-password` y `/api/auth/reset-password` — Recuperación de contraseña con código de 6 dígitos
- `/api/uploads` — Subida de fotos de motocicletas en `web/data/uploads/`

---

## 3. Pruebas en teléfono Android por Wi-Fi (sin cable)

1. Verifica la IP local de tu PC en Windows PowerShell (`ipconfig`), por ejemplo `192.168.1.45`.
2. Inicia el backend en `web/`:
   ```bash
   cd web
   npm run dev -- -H 0.0.0.0 -p 3000
   ```
3. Compila o ejecuta la app Flutter apuntando a esa IP:
   ```bash
   cd MotoMaintenanceApp
   flutter run --dart-define=API_URL=http://192.168.1.45:3000
   ```
4. En producción, apunta `--dart-define=API_URL` al dominio HTTPS público de tu servidor (por ejemplo `https://api.tudominio.com`).

---

## 4. Preparar APK de Android en Windows

Si `flutter doctor` reporta `cmdline-tools component is missing` o licencias pendientes en Windows, sigue estos pasos una sola vez:

1. **Activar Modo Desarrollador en Windows:**
   - Ejecuta `start ms-settings:developers` y activa **Modo de desarrollador** (necesario para symlinks de plugins Flutter).
2. **Instalar Android SDK Command-line Tools:**
   - Abre **Android Studio → Settings → Languages & Frameworks → Android SDK → SDK Tools**.
   - Marca **Android SDK Command-line Tools (latest)** y aplica los cambios.
3. **Aceptar licencias de Android:**
   ```bash
   flutter doctor --android-licenses
   flutter doctor
   ```
4. **Generar el APK firmado / release:**
   ```bash
   cd MotoMaintenanceApp
   flutter build apk --release --dart-define=API_URL=https://tu-servidor-produccion.com
   ```
   El APK resultante quedará en `MotoMaintenanceApp/build/app/outputs/flutter-apk/app-release.apk`.

---

## 5. Build Web de la App Flutter

Para probar o servir la versión web sin SDK de Android:

```bash
cd MotoMaintenanceApp
flutter build web --dart-define=API_URL=https://tu-servidor-produccion.com
```
