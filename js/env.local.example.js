// Copiá este archivo a js/env.local.js para probar en tu máquina
// SIN pasar por Netlify Functions (por ejemplo abriendo index.html
// directo en el navegador, o con un server estático simple).
//
// js/env.local.js NO debe subirse al repositorio (agregalo a
// .gitignore). En producción (Netlify) no hace falta: la config
// se resuelve sola vía /.netlify/functions/config.
window.__LUVIAN_ENV = {
  supabaseUrl: 'https://TU-PROYECTO.supabase.co',
  supabaseAnonKey: 'eyJhbGciOi...',
};
