-- ============================================================
-- LUVIAN — Buckets de Storage
-- Ejecutar después de 0001_schema.sql
-- ============================================================

-- Fotos de propiedades (públicas para lectura)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('property-images', 'property-images', true, 10485760,
        array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do nothing;

-- Documentos (fichas, planos, contratos) — privados por defecto
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('property-documents', 'property-documents', false, 20971520,
        array['application/pdf','image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

-- Logos / branding del sitio (públicos)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('brand-assets', 'brand-assets', true, 5242880,
        array['image/png','image/webp','image/x-icon','image/jpeg'])
on conflict (id) do nothing;
