// ============================================================
// LUVIAN — Cliente Supabase compartido
// Usado por index.html (sitio público) y admin_luvian.html
//
// No contiene ninguna URL ni key hardcodeada. La configuración
// se obtiene en este orden:
//   1) window.__LUVIAN_ENV (si existe env.local.js, para dev local)
//   2) /.netlify/functions/config  (producción / netlify dev)
// ============================================================

(function (global) {
  const state = {
    client: null,
    ready: null, // promise
  };

  async function loadConfig() {
    if (global.__LUVIAN_ENV && global.__LUVIAN_ENV.supabaseUrl) {
      return {
        configured: true,
        supabaseUrl: global.__LUVIAN_ENV.supabaseUrl,
        supabaseAnonKey: global.__LUVIAN_ENV.supabaseAnonKey,
      };
    }
    try {
      const res = await fetch('/.netlify/functions/config');
      return await res.json();
    } catch (e) {
      return { configured: false, message: 'No se pudo contactar /.netlify/functions/config' };
    }
  }

  function init() {
    if (state.ready) return state.ready;
    state.ready = (async () => {
      const cfg = await loadConfig();
      if (!cfg.configured) {
        console.warn('[LUVIAN] Supabase no está configurado todavía:', cfg.message);
        return null;
      }
      if (!global.supabase || !global.supabase.createClient) {
        console.error('[LUVIAN] Falta cargar el script de supabase-js antes de supabase-client.js');
        return null;
      }
      state.client = global.supabase.createClient(cfg.supabaseUrl, cfg.supabaseAnonKey, {
        auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
      });
      return state.client;
    })();
    return state.ready;
  }

  async function getClient() {
    return state.client || (await init());
  }

  // ------------------------------------------------------------
  // Utilidades
  // ------------------------------------------------------------
  function slugify(text) {
    return (text || '')
      .toString()
      .normalize('NFD').replace(/[\u0300-\u036f]/g, '') // saca acentos
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .replace(/-{2,}/g, '-');
  }

  async function uniqueSlug(base, excludeId) {
    const client = await getClient();
    let slug = slugify(base) || 'propiedad';
    let n = 1;
    // eslint-disable-next-line no-constant-condition
    while (true) {
      let q = client.from('properties').select('id').eq('slug', slug).limit(1);
      const { data } = await q;
      const hit = (data || [])[0];
      if (!hit || hit.id === excludeId) return slug;
      n += 1;
      slug = `${slugify(base)}-${n}`;
    }
  }

  // ------------------------------------------------------------
  // AUTH
  // ------------------------------------------------------------
  const Auth = {
    async signIn(email, password) {
      const client = await getClient();
      const { data, error } = await client.auth.signInWithPassword({ email, password });
      if (error) throw error;
      // Verificar que el usuario esté habilitado en admin_users (cualquier rol)
      const { data: profile, error: profErr } = await client
        .from('admin_users').select('*').eq('id', data.user.id).single();
      if (profErr || !profile) {
        await client.auth.signOut();
        throw new Error('Este usuario no tiene acceso al panel de LUVIAN.');
      }
      return { user: data.user, profile };
    },
    // Login con Google. redirectTo SIEMPRE se arma con window.location.origin,
    // nunca hardcodeado ni apuntando a localhost.
    async signInWithGoogle(redirectTo) {
      const client = await getClient();
      const { error } = await client.auth.signInWithOAuth({
        provider: 'google',
        options: { redirectTo: redirectTo || (window.location.origin + '/admin_luvian.html') },
      });
      if (error) throw error;
      // El navegador redirige a Google; el resto del flujo continúa en
      // checkGoogleRedirectAuthorization() cuando Supabase nos trae de vuelta.
    },
    // Se llama al cargar admin_luvian.html: si Supabase Auth ya nos devolvió
    // una sesión (por ejemplo, recién llegados de Google), valida que el
    // usuario tenga puntualmente role = 'administrador' en admin_users.
    // Si no, cierra la sesión y devuelve un motivo específico para mostrar.
    async checkGoogleRedirectAuthorization() {
      const client = await getClient();
      const { data } = await client.auth.getSession();
      if (!data.session) return null;
      const provider = data.session.user?.app_metadata?.provider;
      if (provider !== 'google') return null; // no es un login de Google, no aplica esta regla
      const { data: profile } = await client
        .from('admin_users').select('*').eq('id', data.session.user.id).single();
      if (!profile || profile.role !== 'administrador') {
        await client.auth.signOut();
        throw new Error('Usuario autenticado, pero sin permisos de administrador.');
      }
      return { user: data.session.user, profile };
    },
    async sendPasswordReset(email, redirectTo) {
      const client = await getClient();
      const { error } = await client.auth.resetPasswordForEmail(email, {
        redirectTo: redirectTo || (window.location.origin + '/reset-password.html'),
      });
      if (error) throw error;
    },
    async updatePassword(newPassword) {
      const client = await getClient();
      const { error } = await client.auth.updateUser({ password: newPassword });
      if (error) throw error;
    },
    async signOut() {
      const client = await getClient();
      await client.auth.signOut();
    },
    async getSession() {
      const client = await getClient();
      const { data } = await client.auth.getSession();
      if (!data.session) return null;
      const { data: profile } = await client
        .from('admin_users').select('*').eq('id', data.session.user.id).single();
      if (!profile) return null;
      return { user: data.session.user, profile };
    },
    onChange(cb) {
      getClient().then((client) => client && client.auth.onAuthStateChange(cb));
    },
  };

  // ------------------------------------------------------------
  // STORAGE (imágenes / documentos con drag & drop)
  // ------------------------------------------------------------
  const Storage = {
    /**
     * Sube uno o varios archivos (FileList o array de File) a un bucket.
     * folder ej: `propiedades/${slug}`
     * Devuelve [{path, url}]
     */
    async uploadFiles(bucket, folder, files) {
      const client = await getClient();
      const list = Array.from(files);
      const out = [];
      for (const file of list) {
        const ext = (file.name.split('.').pop() || 'bin').toLowerCase();
        const safeName = `${Date.now()}-${Math.random().toString(36).slice(2, 8)}.${ext}`;
        const path = `${folder}/${safeName}`;
        const { error } = await client.storage.from(bucket).upload(path, file, {
          cacheControl: '3600',
          upsert: false,
        });
        if (error) throw error;
        out.push({ path, url: Storage.publicUrl(bucket, path) });
      }
      return out;
    },
    publicUrl(bucket, path) {
      // Para buckets privados (property-documents) esto no sirve;
      // usar createSignedUrl en su lugar.
      const client = state.client;
      const { data } = client.storage.from(bucket).getPublicUrl(path);
      return data.publicUrl;
    },
    async signedUrl(bucket, path, expiresIn = 3600) {
      const client = await getClient();
      const { data, error } = await client.storage.from(bucket).createSignedUrl(path, expiresIn);
      if (error) throw error;
      return data.signedUrl;
    },
    async remove(bucket, paths) {
      const client = await getClient();
      const { error } = await client.storage.from(bucket).remove(Array.isArray(paths) ? paths : [paths]);
      if (error) throw error;
    },
    /** Engancha drag&drop + click-to-browse sobre un elemento dropzone. */
    bindDropzone(el, { accept = 'image/*', multiple = true, onFiles }) {
      const input = document.createElement('input');
      input.type = 'file';
      input.accept = accept;
      input.multiple = multiple;
      input.style.display = 'none';
      el.appendChild(input);
      input.addEventListener('change', () => onFiles(input.files));
      el.addEventListener('click', (e) => { if (e.target !== input) input.click(); });
      ['dragenter', 'dragover'].forEach((ev) =>
        el.addEventListener(ev, (e) => { e.preventDefault(); el.classList.add('dragover'); }));
      ['dragleave', 'drop'].forEach((ev) =>
        el.addEventListener(ev, (e) => { e.preventDefault(); el.classList.remove('dragover'); }));
      el.addEventListener('drop', (e) => {
        if (e.dataTransfer && e.dataTransfer.files.length) onFiles(e.dataTransfer.files);
      });
    },
  };

  // ------------------------------------------------------------
  // CRUD genérico de tabla (usado por properties/eventos/testimonios/etc.)
  // ------------------------------------------------------------
  function table(name) {
    return {
      async list({ onlyPublished = false, order = 'orden', ascending = true } = {}) {
        const client = await getClient();
        let q = client.from(name).select('*').order(order, { ascending });
        if (onlyPublished) q = q.eq('publicado', true);
        const { data, error } = await q;
        if (error) throw error;
        return data || [];
      },
      async get(id) {
        const client = await getClient();
        const { data, error } = await client.from(name).select('*').eq('id', id).single();
        if (error) throw error;
        return data;
      },
      async getBySlug(slug) {
        const client = await getClient();
        const { data, error } = await client.from(name).select('*').eq('slug', slug).single();
        if (error) throw error;
        return data;
      },
      async insert(row) {
        const client = await getClient();
        const { data, error } = await client.from(name).insert(row).select().single();
        if (error) throw error;
        return data;
      },
      async update(id, patch) {
        const client = await getClient();
        const { data, error } = await client.from(name).update(patch).eq('id', id).select().single();
        if (error) throw error;
        return data;
      },
      async remove(id) {
        const client = await getClient();
        const { error } = await client.from(name).delete().eq('id', id);
        if (error) throw error;
      },
    };
  }

  // ------------------------------------------------------------
  // site_settings (clave/valor)
  // ------------------------------------------------------------
  const Settings = {
    async get(key, fallback = {}) {
      const client = await getClient();
      const { data } = await client.from('site_settings').select('value').eq('key', key).single();
      return data ? data.value : fallback;
    },
    async set(key, value) {
      const client = await getClient();
      const { error } = await client
        .from('site_settings')
        .upsert({ key, value, updated_at: new Date().toISOString() });
      if (error) throw error;
    },
  };

  global.Luvian = {
    init,
    getClient,
    slugify,
    uniqueSlug,
    Auth,
    Storage,
    Settings,
    Properties: table('properties'),
    Oportunidades: table('oportunidades'),
    Lanzamientos: table('lanzamientos'),
    Eventos: table('eventos'),
    Testimonios: table('testimonios'),
    Mensajes: table('mensajes'),
    Citas: table('citas'),
    Presupuestos: table('presupuestos'),
    Subcategorias: table('subcategorias'),
  };
})(window);
