# KB Status Social Media — Setup (≈10 minutos)

Sistema en vivo para el área de Comunicación & Diseño. Reemplaza al Google Sheet:
carga de KPIs, semáforos comerciales, status semanal, equipo y warnings, todo
sincronizado en tiempo real entre todos los miembros.

## Qué contiene esta carpeta

| Archivo | Qué es |
|---|---|
| `schema.sql` | Crea las tablas `kb_*`, seguridad (lista blanca + roles) y tiempo real |
| `seed.sql` | Migra Enero→Julio 2026 desde el Google Sheet (Julio queda abierto, el resto cerrado 🔒) |
| `index.html` | La aplicación completa (un solo archivo) |

## Paso 1 — Base de datos (en tu proyecto Supabase existente)

1. Entrá a [supabase.com](https://supabase.com) → tu proyecto → **SQL Editor**.
2. Pegá y ejecutá **`schema.sql`** (crea todo con prefijo `kb_`, no toca tus otras tablas).
3. Pegá y ejecutá **`seed.sql`** (carga los 7 meses migrados del sheet).

> Almacenamiento: este sistema usa unos pocos KB por mes. No afecta tu otro sistema.

## Paso 2 — Login con Google

1. En Supabase: **Authentication → Sign In / Providers → Google** → habilitalo.
2. Necesitás un Client ID/Secret de Google Cloud (si tu otro sistema ya usa
   Google login en el mismo proyecto, esto ya está hecho — salteá el paso).
   Guía: Supabase te muestra la URL de callback para pegar en Google Cloud Console
   (APIs & Services → Credentials → OAuth client ID → Web application).

## Paso 3 — Publicar la app

`index.html` es un archivo estático; cualquier hosting sirve:

- **Vercel / Netlify** (gratis): arrastrás la carpeta y listo, o
- El mismo hosting donde tengas tu otro sistema.

Después:

1. Abrí `index.html` y completá las dos constantes del principio del `<script>`:
   `SUPABASE_URL` y `SUPABASE_ANON_KEY` (Supabase → Settings → API).
2. En Supabase: **Authentication → URL Configuration** → agregá la URL donde
   quedó publicada la app en *Site URL / Redirect URLs*.

## Paso 4 — Acceso del equipo

- Vos ya quedás como **admin** (`erick@krab-e.com`, lo inserta `schema.sql`).
- Entrá a la app → pestaña **Miembros** → agregá los mails del equipo:
  - **admin**: gestiona miembros y todo lo demás
  - **editor**: carga y edita datos (el equipo de Com & Diseño)
  - **lector**: solo ve (personas designadas, dirección, etc.)
- Cualquiera que no esté en la lista ve "sin acceso" aunque tenga cuenta Google.

## Cómo se usa (resumen)

- **Selector de mes** arriba a la izquierda: histórico completo; meses cerrados en 🔒 solo lectura (se pueden reabrir).
- **+ Nuevo mes**: crea el mes siguiente copiando clientes y objetivos, con los reales en blanco.
- **Resumen**: status de cada KPI del área (EN OBJETIVO / ATRASADO / CRÍTICO / SUPERADO) + matriz por cliente.
- **Ficha / Carga**: ahí el equipo completa todo; cada cambio se guarda solo y lo ven todos al instante ("en vivo" en verde arriba a la derecha).
- **Warnings Mail**: pegás el mail "Status Cuentas > Accionables por Área" y aplica los 🔴/🟡 a los semáforos.
- La lógica es idéntica al sheet: avance = REAL / (OBJ ÷ 4 × semana a calcular), con la misma escala de colores.
