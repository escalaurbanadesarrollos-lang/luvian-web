// netlify/functions/config.js
//
// Expone la URL y la ANON KEY de Supabase al frontend sin
// hardcodearlas en el HTML. Ambas son seguras de exponer del
// lado del cliente: el ANON KEY nunca da más permisos que los
// que las políticas RLS le permitan.
//
// La SUPABASE_SERVICE_ROLE_KEY NO se expone acá ni en ningún
// endpoint público — solo se usa server-side, dentro de otras
// funciones de Netlify que la necesiten (ninguna por ahora,
// porque todo el CRUD funciona con RLS + sesión del admin).
//
// Configurar estas variables en Netlify:
//   Site settings → Environment variables
//     VITE_SUPABASE_URL
//     VITE_SUPABASE_ANON_KEY
//     SUPABASE_SERVICE_ROLE_KEY   (reservada, no se usa acá)

exports.handler = async function () {
  const url = process.env.VITE_SUPABASE_URL || '';
  const anonKey = process.env.VITE_SUPABASE_ANON_KEY || '';

  if (!url || !anonKey) {
    return {
      statusCode: 200,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        configured: false,
        message: 'Faltan VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY en las variables de entorno de Netlify.',
      }),
    };
  }

  return {
    statusCode: 200,
    headers: {
      'Content-Type': 'application/json',
      'Cache-Control': 'public, max-age=300',
    },
    body: JSON.stringify({
      configured: true,
      supabaseUrl: url,
      supabaseAnonKey: anonKey,
    }),
  };
};
