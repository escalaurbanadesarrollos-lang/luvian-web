# LUVIAN — Changelog de esta entrega

## Archivos modificados
- `index.html` — sitio público
- `admin_luvian.html` — panel de administración
- `netlify.toml` — agregado config de functions y headers (estaba vacío)
- `_redirects` — agregado redirect `/admin` → `/admin_luvian.html` (estaba vacío)
- `README.md` — reescrito de cero (el anterior describía una versión distinta del proyecto)

## Archivos nuevos
- `js/supabase-client.js` — cliente Supabase compartido (Auth, Storage con drag&drop, CRUD genérico)
- `js/env.local.example.js` — plantilla para pruebas locales sin Netlify
- `netlify/functions/config.js` — expone URL/anon key de Supabase sin hardcodearlas
- `supabase/migrations/0001_schema.sql` — tablas
- `supabase/migrations/0002_storage.sql` — buckets de Storage
- `supabase/migrations/0003_rls_policies.sql` — seguridad (RLS)
- `supabase/migrations/0004_seed_data.sql` — datos reales existentes migrados
- `.env.example`
- `.gitignore`
- `CHANGELOG_Y_CHECKLIST.md` (este archivo)

## Archivos/código eliminados
- Panel `#admin` embebido en `index.html` (~260 líneas): usuarios hardcodeados
  `ADMIN_USERS` (`admin/luvian2026`, `editor/editor2026`), su HTML, y todas sus
  funciones (`renderAdmin`, `adminLoginTemplate`, `adminShellTemplate`,
  `renderAdminPropiedades`, `adminAddProp`, `adminDeleteProp`, `renderAdminConfig`,
  `adminSaveConfig`, `adminDriveTemplate`, etc.)
- Credenciales visibles `admin/admin123` y `user/user123` en `admin_luvian.html`
  (texto plano en la pantalla de login)
- Portal de clientes ("Usuario") en `admin_luvian.html`: `renderUserInicio`,
  `renderUserFavs`, `renderUserCitas`, `renderUserPresups`, `renderUserContacto`
  (~136 líneas) — quedó fuera de alcance, ver nota abajo
- 4 propiedades hardcodeadas con fotos de stock de Unsplash y reseñas inventadas
  ("Casa Moderna — Barranqueras", "Duplex Premium — Fontana", "Nave Logística",
  más una cuarta referida en el banner de ofertas)
- 4 "lanzamientos" completamente ficticios (Las Palmeras II, Torre Alberdi,
  Industrial Norte, Fontana Sur) con imágenes de stock
- 3 testimonios fabricados con nombres inventados (Martín Rodríguez,
  Ana Pereyra, Roberto Sánchez) en `index.html`
- Datos de ejemplo en `admin_luvian.html`: 4 propiedades demo, 4 mensajes con
  nombres inventados, 3 citas y 1 presupuesto de ejemplo, 2 testimonios demo

## Mejoras / fixes encontrados en el camino (no pedidos explícitamente, pero corregidos)
- El formulario de contacto del sitio público **no guardaba nada**: el botón
  "Enviar consulta" solo mostraba un `alert()`. Ahora graba en la tabla `mensajes`.
- El enlace para compartir una propiedad (`#prop-<id>`) **nunca abría el modal**
  al recibirlo — no había ningún listener para ese hash. Ahora sí funciona.
- Se agregó Web Share API nativa (con fallback a WhatsApp) para el botón de
  compartir de cada tarjeta, tal como pedía el brief original.
- Indexado frágil `props[id-1]` (se rompía al borrar una propiedad) reemplazado
  por búsqueda por `id` real.
- Metatags `og:url` y `twitter:card` agregados (faltaban).

## Pendiente / fuera de alcance de esta entrega
- **Portal de clientes real** (que un comprador vea sus propias citas/favoritos/
  presupuestos con su propia cuenta): se sacó el placeholder de demo, pero
  construir el real es un desarrollo aparte (necesita su propio esquema de
  permisos, distinto del panel de administración).
- Las 3 propiedades y 4 lanzamientos con fotos de stock no se migraron (ver
  `0004_seed_data.sql`). Si en realidad son reales, avisá y se agregan.

## Cerrado en esta última vuelta
- El calendario de "Citas" ya no tiene "Junio 2025" hardcodeado: ahora arma
  el mes actual dinámicamente (día de la semana en que arranca, cantidad de
  días, y marca el día de hoy).
- Se eliminaron las ~37 reglas de CSS muertas en `index.html` que quedaban
  del panel embebido borrado (`#adminPanel`, `.admin-login-box`, `.admin-shell`,
  `.admin-sidebar`, `.admin-table`, etc. y su media query correspondiente).

## Autenticación completa (última vuelta)
- **Login con Google**: botón "Continuar con Google" en `admin_luvian.html`
  vía `signInWithOAuth`. El redirect se arma siempre con
  `window.location.origin` — nunca hardcodeado ni apuntando a localhost.
  Después del login, se valida que el email exista en `admin_users` con
  `role = 'administrador'` exacto; si no, se cierra la sesión y se muestra
  "Usuario autenticado, pero sin permisos de administrador."
- **Recuperación de contraseña**: link "¿Olvidaste tu contraseña?" en el
  login → `resetPasswordForEmail` con redirect a `/reset-password.html` →
  nueva página `reset-password.html` (mismo estilo visual LUVIAN) con
  campos de nueva contraseña + confirmación, que llama a
  `updateUser({password})`.
- `js/supabase-client.js` ahora expone `Auth.signInWithGoogle()`,
  `Auth.sendPasswordReset()`, `Auth.updatePassword()` y
  `Auth.checkGoogleRedirectAuthorization()`.
- La tabla `admin_users` sigue sin guardar contraseñas — solo vincula un
  `uid` de Supabase Auth con un `role`, tal cual estaba.

---

# Checklist de pruebas

Antes de dar por cerrado el deploy, probar en este orden:

## Setup
- [ ] Las 4 migraciones SQL corrieron sin error, en orden
- [ ] Existe al menos un usuario en `admin_users` con rol `administrador`
- [ ] `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` están cargadas en Netlify
- [ ] El deploy de Netlify terminó en verde

## Sitio público (`index.html`)
- [ ] Las propiedades cargan desde Supabase (no hay datos hardcodeados)
- [ ] Buscador y filtro por categoría (lote/vivienda/nave) funcionan
- [ ] Se puede abrir el detalle de una propiedad
- [ ] Compartir por WhatsApp abre con el texto y el enlace correcto
- [ ] Compartir por Facebook abre el diálogo de Facebook
- [ ] Copiar enlace funciona y el enlace copiado, pegado en una pestaña nueva,
      abre esa misma propiedad automáticamente
- [ ] En un celular/navegador compatible, el botón de compartir de la tarjeta
      abre el panel nativo de compartir del sistema operativo
- [ ] Las oportunidades (Camping Empleados de Comercio, Lote Insuga) aparecen
- [ ] El formulario de contacto, al enviarse, aparece como mensaje nuevo en
      el panel (Mensajes)
- [ ] Eventos y testimonios (si se cargaron desde el panel) aparecen en el sitio
- [ ] `#admin` redirige a `admin_luvian.html`

## Panel (`admin_luvian.html`)
- [ ] No se puede entrar sin credenciales válidas de Supabase Auth
- [ ] Un usuario que no está en `admin_users` no puede entrar aunque tenga
      cuenta de Supabase Auth válida
- [ ] Crear propiedad nueva con fotos (arrastrar y soltar) → aparece
      publicada en el sitio si se marcó "Publicado"
- [ ] Editar una propiedad existente conserva y permite reordenar sus fotos
- [ ] Marcar/desmarcar portada de una imagen
- [ ] Quitar una imagen del formulario
- [ ] Subir un documento (PDF) a una propiedad
- [ ] Publicar / despublicar desde la tabla (toggle) sin entrar a editar
- [ ] Eliminar una propiedad — desaparece del panel, del sitio, y sus
      imágenes se borran de Supabase Storage
- [ ] Buscar y filtrar por categoría en la lista de propiedades
- [ ] Mensajes: abrir uno lo marca como leído
- [ ] Crear una cita nueva, confirmarla, editarla, eliminarla
- [ ] Crear un presupuesto con varios ítems y ver que el total calcula bien
- [ ] Crear/eliminar una subcategoría
- [ ] Crear/eliminar un evento — se refleja en el sitio público
- [ ] Crear/eliminar un testimonio — se refleja en el sitio público
- [ ] Configuración → General: cambiar teléfono/email/WhatsApp y verlo
      reflejado en el sitio público
- [ ] Configuración → Redes: cambiar una URL y ver el ícono actualizado
- [ ] Configuración → Logos: subir un logo nuevo y verlo aplicado
- [ ] Configuración → Acceso Admin: un `administrador` puede dar de alta a
      otro usuario (UID + rol)
- [ ] Sin errores en la consola del navegador durante todo el recorrido
