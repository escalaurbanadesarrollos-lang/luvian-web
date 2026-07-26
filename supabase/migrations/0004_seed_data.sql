-- ============================================================
-- LUVIAN — Migración de datos reales existentes en el HTML
--
-- IMPORTANTE — leer antes de correr:
-- Del array `props` original tomé SOLO las 4 propiedades reales
-- (Makallé, Puerto Tirol, Manantiales, Florentina 2).
--
-- NO migré estas 3, porque usan fotos de stock de Unsplash y
-- reseñas de ejemplo, no datos reales de LUVIAN:
--   - "Casa Moderna — Barranqueras"
--   - "Duplex Premium — Fontana"
--   - "Nave Logística — Parque Industrial"
--
-- NO migré ninguno de los 4 `lanzamientos` (Las Palmeras II,
-- Torre Alberdi, Industrial Norte, Fontana Sur): son contenido
-- de demostración con imágenes de stock, no proyectos reales.
--
-- Si en realidad esas 3 propiedades y/o esos 4 lanzamientos SÍ
-- son reales y solo les faltan fotos propias, avisame y agrego
-- los INSERT correspondientes con placeholders de imagen.
-- ============================================================

insert into public.properties
  (slug, titulo, categoria, ubicacion, superficie, precio, moneda, precio_nota,
   estado, oferta, descripcion_corta, descripcion_completa, features, imagenes,
   video_youtube, tour360, lat, lng, publicado, orden)
values
(
  'makalle-housing-lotes-en-preventa',
  'Makallé Housing — Lotes en Preventa', 'lote',
  'Makallé, Chaco', 'Lotes desde 200 m²',
  8550000, 'ARS', 'Anticipo $1.445.000 · financiación en 12, 24 o 36 cuotas ajustadas por IPC',
  'preventa', false,
  'Primera etapa de preventa de lotes residenciales de 200 m² en Makallé.',
  'Primera etapa de preventa de lotes residenciales de 200 m² en Makallé. El proyecto —impulsado por Escala Urbana— contempla la construcción de viviendas modernas mediante sistema Wood Frame, con obras listas en aproximadamente 90 días, alta eficiencia energética y posibilidad de ampliaciones futuras. Excelente conectividad por autovía y fuerte potencial de valorización.',
  '["🏗️ Sistema Wood Frame","💧 Agua en desarrollo","⚡ Electricidad en desarrollo"]',
  '[
    {"url":"/assets/imagenes/loteos/makalle-housing/portada.webp","orden":0,"portada":true},
    {"url":"/assets/imagenes/loteos/makalle-housing/aerea-01.webp","orden":1,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/aerea-02.webp","orden":2,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/render-01.webp","orden":3,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/render-02-perspectiva.webp","orden":4,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/tipologia-01.webp","orden":5,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/tipologia-02.webp","orden":6,"portada":false},
    {"url":"/assets/imagenes/loteos/makalle-housing/tipologia-03.webp","orden":7,"portada":false}
  ]',
  null, 'https://kuula.co/share/collection/7T55X?logo=1&info=1&fs=1&vr=0&sd=1&thumbs=1',
  -27.207427461485917, -59.2812031450229, true, 1
),
(
  'lotes-industriales-ruta-16-puerto-tirol',
  'Lotes Industriales Ruta 16 — Puerto Tirol', 'lote',
  'Puerto Tirol, Chaco — Colectora Ruta Nacional N°16, Km 24', 'De 979 m² a 1.153 m²',
  40427100, 'ARS', '5 lotes disponibles, de $40.427.100 a $58.394.700 (aprox. USD 27.000 a USD 39.000, dólar MEP)',
  'disponible', false,
  'Cinco lotes industriales sobre la colectora de la Ruta Nacional N°16, Km 24, en Puerto Tirol.',
  'Desarrollo de cinco lotes industriales sobre la colectora de la Ruta Nacional N°16, Km 24, en Puerto Tirol. Su cercanía al Parque Industrial de Tirol y a empresas como Santiano, Nexo y el depósito de Mercado Libre lo convierte en una excelente opción para galpones, depósitos, logística y pequeñas industrias, con posibilidad de adquirir superficies mayores por hectárea.',
  '["🚛 Acceso para tránsito pesado","⚡ Energía eléctrica","🛣️ Frente a Ruta Nacional N°16"]',
  '[
    {"url":"/assets/imagenes/loteos/industrial-tirol/masterplan.webp","orden":0,"portada":true},
    {"url":"/assets/imagenes/loteos/industrial-tirol/foto-01.webp","orden":1,"portada":false},
    {"url":"/assets/imagenes/loteos/industrial-tirol/foto-02.webp","orden":2,"portada":false},
    {"url":"/assets/imagenes/loteos/industrial-tirol/foto-03.webp","orden":3,"portada":false}
  ]',
  null, null, -27.37442201903443, -59.04874645530934, true, 2
),
(
  'barrio-privado-manantiales-colonia-benitez',
  'Barrio Privado Manantiales — Colonia Benítez', 'lote',
  'Frente a Colonia Benítez, Chaco', '8 lotes exclusivos de 600 m²',
  15000000, 'ARS', 'Precio futuro $23.000.000 · Ahorrás $8.000.000 en preventa · anticipo $6.000.000 · hasta 36 cuotas en pesos',
  'preventa', false,
  'Barrio privado frente a Colonia Benítez, con solo 8 lotes exclusivos de 600 m² en preventa.',
  'Barrio privado ubicado frente a Colonia Benítez, pensado para quienes buscan naturaleza, tranquilidad y proyección de valor. Cuenta con solo 8 lotes exclusivos de 600 m² en etapa de preventa, con calles internas, espacios verdes y portal de acceso en desarrollo, a minutos del Área Metropolitana de Resistencia.',
  '["🌳 Entorno natural","🔐 Barrio privado","📐 Solo 8 lotes exclusivos"]',
  '[
    {"url":"/assets/imagenes/loteos/manantiales/flyer-01.webp","orden":0,"portada":true},
    {"url":"/assets/imagenes/loteos/manantiales/foto-01.webp","orden":1,"portada":false},
    {"url":"/assets/imagenes/loteos/manantiales/foto-02.webp","orden":2,"portada":false},
    {"url":"/assets/imagenes/loteos/manantiales/foto-03.webp","orden":3,"portada":false},
    {"url":"/assets/imagenes/loteos/manantiales/flyer-02.webp","orden":4,"portada":false}
  ]',
  null, null, -27.31276705216062, -58.99982597699013, true, 3
),
(
  'florentina-2',
  'Florentina 2', 'lote',
  'Chaco — ubicación a confirmar con nuestro equipo', 'Consultar disponibilidad de m²',
  null, 'USD', 'Consultá precios, medidas y financiación disponible',
  'disponible', false,
  'Nuevo loteo con relevamiento aéreo y plano de subdivisión ya disponibles.',
  'Nuevo loteo Florentina 2, con relevamiento aéreo y plano de subdivisión ya disponibles. Nuestro equipo comercial puede brindarte disponibilidad actualizada, medidas exactas de cada lote, precios y planes de financiación.',
  '["📸 Relevamiento aéreo disponible","🗺️ Plano de subdivisión disponible"]',
  '[
    {"url":"/assets/imagenes/loteos/florentina-2/aerea-01.webp","orden":0,"portada":true},
    {"url":"/assets/imagenes/loteos/florentina-2/plano-01.webp","orden":1,"portada":false},
    {"url":"/assets/imagenes/loteos/florentina-2/plano-02.webp","orden":2,"portada":false}
  ]',
  null, null, null, null, true, 4
)
on conflict (slug) do nothing;

-- Oportunidades que estaban escritas a mano en el HTML
insert into public.oportunidades (titulo, medidas, precio_lista, precio_oportunidad, financiacion, orden)
values
('Camping Empleados de Comercio', '📐 Terreno 15 x 30 m', 'Precio lista: $22.000.000', '$15.000.000', '💳 Financiación con 60% de entrega', 1),
('Lote Insuga', '📐 618 m² totales', 'Precio lista: USD 40.000', 'USD 22.000', '💳 Financiación con 60% de entrega', 2)
on conflict do nothing;
