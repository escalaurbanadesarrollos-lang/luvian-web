# LUVIAN — Sitio + Panel Admin (Supabase + Netlify)

Sitio público (`index.html`) y panel de administración (`admin_luvian.html`)
de LUVIAN Desarrollos Inmobiliarios. Todo el contenido (propiedades,
oportunidades, lanzamientos, eventos, testimonios, mensajes, citas,
presupuestos, configuración del sitio) vive en **Supabase**. El HTML/CSS/JS
no cambia entre entornos: lo único que cambia es la base de datos a la que
apunta, vía variables de entorno.

## Estructura del proyecto

```
index.html                    → sitio público
admin_luvian.html              → panel de administración (único; el que
                                  estaba embebido en index.html se eliminó)
js/supabase-client.js          → cliente Supabase compartido (CRUD, Auth,
                                  Storage con drag&drop, configuración)
netlify/functions/config.js    → expone la URL/anon key de Supabase al
                                  frontend sin hardcodearlas
netlify.toml                   → config de Netlify (functions, headers)
_redirects                     → /admin → admin_luvian.html
supabase/migrations/           → SQL a ejecutar en Supabase, EN ORDEN:
  0001_schema.sql               → tablas
  0002_storage.sql               → buckets de Storage
  0003_rls_policies.sql          → seguridad (Row Level Security)
  0004_seed_data.sql             → las propiedades reales que ya existían
.env.example                   → variables de entorno de referencia
js/env.local.example.js        → config para probar en tu máquina sin Netlify
```

## 1. Crear el proyecto en Supabase

1. Andá a [supabase.com](https://supabase.com) → **New project**.
2. Cuando esté listo, copiá desde **Project Settings → API**:
   - **Project URL** → esta va en `VITE_SUPABASE_URL`.
   - **anon public key** → esta va en `VITE_SUPABASE_ANON_KEY`.
   - (La **service_role key** no la necesitás para nada de lo que hay hoy en
     el sitio — no la pongas en ningún lado del frontend.)

## 2. Correr las migraciones

En Supabase → **SQL Editor**, pegá y ejecutá, **en este orden exacto**,
el contenido de cada archivo de `supabase/migrations/`:

1. `0001_schema.sql` — crea todas las tablas.
2. `0002_storage.sql` — crea los buckets `property-images`,
   `property-documents` y `brand-assets`.
3. `0003_rls_policies.sql` — activa RLS y las políticas de seguridad
   (lectura pública de lo publicado, escritura solo para el panel).
4. `0004_seed_data.sql` — **opcional pero recomendado**: carga las 4
   propiedades reales y las 2 oportunidades que ya existían en el sitio.
   Léelo antes de correrlo: ahí mismo se explica qué NO se migró (3
   propiedades y 4 lanzamientos que en el HTML original tenían fotos de
   stock de Unsplash y no eran reales) y por qué.

## 3. Crear tu primer usuario administrador

Como medida de seguridad, **no hay ningún usuario de fábrica**. Hay que
crear el primero a mano, una sola vez:

1. Supabase → **Authentication → Users → Add user** → cargá tu email y
   una contraseña.
2. Copiá el **User UID** que te muestra Supabase para ese usuario.
3. Supabase → **Table Editor → admin_users → Insert row**:
   - `id` = el UID que copiaste
   - `email` = tu email
   - `role` = `administrador`
4. Ya podés entrar a `admin_luvian.html` con ese email/contraseña.

Desde ahí, un `administrador` puede dar de alta a más personas (Editor o
Administrador) desde **Configuración → Acceso Admin**, siguiendo el mismo
mecanismo (crear el usuario en Supabase Auth, pegar su UID en el panel).

## 4. Configurar las variables de entorno en Netlify

En Netlify → tu sitio → **Site configuration → Environment variables**,
agregá:

| Variable | Valor |
|---|---|
| `VITE_SUPABASE_URL` | La Project URL de tu proyecto Supabase |
| `VITE_SUPABASE_ANON_KEY` | La anon public key de tu proyecto |
| `SUPABASE_SERVICE_ROLE_KEY` | Reservada — no la usa ningún endpoint hoy |

Guardá y volvé a desplegar el sitio (Netlify → **Deploys → Trigger deploy**).
No hace falta tocar ni un archivo del proyecto para esto: `netlify/functions/config.js`
lee esas variables en el servidor y se las pasa al sitio.

## 5. Probar en tu máquina sin pasar por Netlify (opcional)

1. Copiá `js/env.local.example.js` a `js/env.local.js`.
2. Completá `supabaseUrl` y `supabaseAnonKey` con los datos de tu proyecto.
3. Agregá **temporalmente** esta línea en `index.html` y `admin_luvian.html`,
   justo antes de `<script src="/js/supabase-client.js">`:
   ```html
   <script src="/js/env.local.js"></script>
   ```
4. Abrí los archivos con un servidor estático local (por ejemplo
   `npx serve .` o la extensión Live Server de VS Code — abrirlos con
   `file://` directo no funciona por CORS).
5. Sacá esa línea antes de subir a producción — en Netlify no hace falta,
   `env.local.js` ni siquiera se sube (está en `.gitignore`).

## 6. Conectar otro proyecto Supabase más adelante

Si en algún momento cambiás de proyecto Supabase (por ejemplo, pasar de un
proyecto de pruebas a uno definitivo), **no hay que tocar código**: solo
hay que:
1. Correr las 4 migraciones en el proyecto nuevo.
2. Crear el primer admin ahí (paso 3 de arriba).
3. Actualizar `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` en Netlify.
4. Volver a desplegar.

## Qué cambió respecto a la versión anterior del proyecto

Ver el resumen completo en la conversación / changelog entregado junto a
este ZIP. En síntesis:
- Se eliminaron **todas** las propiedades, oportunidades, lanzamientos y
  testimonios que estaban escritos a mano en el HTML (varios con fotos de
  stock y nombres de clientes inventados) — ahora todo sale de Supabase.
- Se eliminó el panel de administración duplicado que estaba embebido en
  `index.html` (con usuarios y contraseñas hardcodeados y visibles en el
  código). El único panel ahora es `admin_luvian.html`, con login real
  vía Supabase Auth.
- El formulario de contacto del sitio público, que antes solo mostraba un
  `alert()` y no guardaba nada, ahora graba cada consulta en la tabla
  `mensajes` y aparece en el panel.
- Subida de imágenes y documentos por **drag & drop** a Supabase Storage
  (antes había que pegar URLs a mano).
- Slugs de URL reales y compartir por WhatsApp/Facebook/copiar enlace con
  Web Share API nativa cuando el navegador la soporta.

## Limitaciones conocidas / próximos pasos sugeridos

- El calendario de **Citas** en el panel todavía tiene "Junio 2025"
  hardcodeado como mes de referencia visual — es cosmético, no afecta los
  datos, pero conviene generalizarlo a "mes actual" en una próxima vuelta.
- Quedan ~37 reglas de CSS sin uso en `index.html`, remanentes del panel
  embebido que se eliminó. No afectan el funcionamiento, solo el peso del
  archivo.
- El cambio de contraseña de un usuario ya existente se resuelve hoy vía
  el flujo estándar de Supabase Auth (email de recuperación) o desde el
  propio dashboard de Supabase — no hay una pantalla propia para eso en
  el panel.
