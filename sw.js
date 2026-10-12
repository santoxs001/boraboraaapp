/* Cozinha Bora Bora — service worker
   Guarda o sistema no aparelho para abrir mesmo sem internet.
   Os dados ficam no IndexedDB (ver index.html); aqui só o "programa". */
const CACHE = 'bb-cozinha-v1';
const ARQUIVOS = ['./', './index.html', './manifest.webmanifest', './icone.svg',
  'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/dist/umd/supabase.min.js'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => Promise.all(ARQUIVOS.map(u => c.add(u).catch(() => {})))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // dados do Supabase nunca passam pelo cache
  if (url.pathname.startsWith('/rest/') || url.pathname.startsWith('/auth/') || url.pathname.startsWith('/realtime/') || url.pathname.startsWith('/storage/v1/object/fotos')) return;
  const ehPagina = req.mode === 'navigate' || url.pathname.endsWith('.html') || url.pathname.endsWith('/');
  if (ehPagina) {
    // página: tenta a internet primeiro (pega atualizações), senão usa a cópia guardada
    e.respondWith(fetch(req).then(r => { const c = r.clone(); caches.open(CACHE).then(x => x.put(req, c)); return r; })
      .catch(() => caches.match(req).then(r => r || caches.match('./index.html'))));
    return;
  }
  // demais arquivos (biblioteca, ícone, fotos públicas): cópia guardada primeiro
  e.respondWith(caches.match(req).then(r => r || fetch(req).then(resp => {
    if (resp.ok && (url.origin === location.origin || url.hostname.includes('jsdelivr') || url.pathname.includes('/storage/v1/object/public/'))) {
      const c = resp.clone(); caches.open(CACHE).then(x => x.put(req, c));
    }
    return resp;
  })));
});
self.addEventListener('notificationclick', e => {
  e.notification.close();
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(cs => {
    for (const c of cs) if ('focus' in c) return c.focus();
    return self.clients.openWindow('./');
  }));
});
