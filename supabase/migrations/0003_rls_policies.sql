-- ============================================================
-- LUVIAN — Row Level Security
-- Regla general:
--   - Lectura pública: solo filas con publicado = true
--     (o sin ese campo, ej. site_settings de contacto/redes).
--   - Escritura (insert/update/delete): solo usuarios
--     autenticados que existan en admin_users.
--   - mensajes: cualquiera puede INSERTAR (formulario de
--     contacto público), pero solo un admin puede leer/borrar.
-- ============================================================

-- Helper: ¿el uid actual es un admin del panel?
create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_users where id = auth.uid()
  );
$$;

-- ---------- admin_users ----------
alter table public.admin_users enable row level security;

create policy "admin_users: un admin puede ver la lista"
  on public.admin_users for select
  using (public.is_admin());

create policy "admin_users: un administrador (no editor) puede gestionar"
  on public.admin_users for all
  using (
    exists (select 1 from public.admin_users a
            where a.id = auth.uid() and a.role = 'administrador')
  );

-- ---------- properties ----------
alter table public.properties enable row level security;

create policy "properties: lectura pública de publicadas"
  on public.properties for select
  using (publicado = true or public.is_admin());

create policy "properties: admin gestiona todo"
  on public.properties for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- oportunidades ----------
alter table public.oportunidades enable row level security;

create policy "oportunidades: lectura pública de publicadas"
  on public.oportunidades for select
  using (publicado = true or public.is_admin());

create policy "oportunidades: admin gestiona todo"
  on public.oportunidades for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- lanzamientos ----------
alter table public.lanzamientos enable row level security;

create policy "lanzamientos: lectura pública de publicados"
  on public.lanzamientos for select
  using (publicado = true or public.is_admin());

create policy "lanzamientos: admin gestiona todo"
  on public.lanzamientos for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- eventos ----------
alter table public.eventos enable row level security;

create policy "eventos: lectura pública de publicados"
  on public.eventos for select
  using (publicado = true or public.is_admin());

create policy "eventos: admin gestiona todo"
  on public.eventos for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- testimonios ----------
alter table public.testimonios enable row level security;

create policy "testimonios: lectura pública de publicados"
  on public.testimonios for select
  using (publicado = true or public.is_admin());

create policy "testimonios: admin gestiona todo"
  on public.testimonios for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- site_settings ----------
alter table public.site_settings enable row level security;

create policy "site_settings: lectura pública"
  on public.site_settings for select
  using (true);

create policy "site_settings: admin escribe"
  on public.site_settings for all
  using (public.is_admin())
  with check (public.is_admin());

-- ---------- mensajes (formulario de contacto) ----------
alter table public.mensajes enable row level security;

create policy "mensajes: cualquiera puede enviar"
  on public.mensajes for insert
  with check (true);

create policy "mensajes: solo admin lee/gestiona"
  on public.mensajes for select
  using (public.is_admin());

create policy "mensajes: solo admin actualiza/borra"
  on public.mensajes for update
  using (public.is_admin());

create policy "mensajes: solo admin borra"
  on public.mensajes for delete
  using (public.is_admin());

-- ---------- citas / presupuestos / subcategorias ----------
alter table public.citas enable row level security;
create policy "citas: admin gestiona todo" on public.citas for all
  using (public.is_admin()) with check (public.is_admin());

alter table public.presupuestos enable row level security;
create policy "presupuestos: admin gestiona todo" on public.presupuestos for all
  using (public.is_admin()) with check (public.is_admin());

alter table public.subcategorias enable row level security;
create policy "subcategorias: lectura pública"
  on public.subcategorias for select using (true);
create policy "subcategorias: admin escribe"
  on public.subcategorias for all
  using (public.is_admin()) with check (public.is_admin());

-- ============================================================
-- STORAGE POLICIES
-- ============================================================

-- property-images: lectura pública, escritura solo admin
create policy "property-images: lectura pública"
  on storage.objects for select
  using (bucket_id = 'property-images');

create policy "property-images: admin sube"
  on storage.objects for insert
  with check (bucket_id = 'property-images' and public.is_admin());

create policy "property-images: admin actualiza"
  on storage.objects for update
  using (bucket_id = 'property-images' and public.is_admin());

create policy "property-images: admin borra"
  on storage.objects for delete
  using (bucket_id = 'property-images' and public.is_admin());

-- property-documents: privado, solo admin lee/escribe
create policy "property-documents: admin lee"
  on storage.objects for select
  using (bucket_id = 'property-documents' and public.is_admin());

create policy "property-documents: admin sube"
  on storage.objects for insert
  with check (bucket_id = 'property-documents' and public.is_admin());

create policy "property-documents: admin actualiza"
  on storage.objects for update
  using (bucket_id = 'property-documents' and public.is_admin());

create policy "property-documents: admin borra"
  on storage.objects for delete
  using (bucket_id = 'property-documents' and public.is_admin());

-- brand-assets: lectura pública, escritura solo admin
create policy "brand-assets: lectura pública"
  on storage.objects for select
  using (bucket_id = 'brand-assets');

create policy "brand-assets: admin sube"
  on storage.objects for insert
  with check (bucket_id = 'brand-assets' and public.is_admin());

create policy "brand-assets: admin actualiza"
  on storage.objects for update
  using (bucket_id = 'brand-assets' and public.is_admin());

create policy "brand-assets: admin borra"
  on storage.objects for delete
  using (bucket_id = 'brand-assets' and public.is_admin());
