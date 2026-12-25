'use strict';

const CACHE_NAME = 'rival-cache-v1';
const APP_ENTRY = new URL('./index.html', self.registration.scope).href;

self.addEventListener('install', event => {
  // Não força a troca do worker enquanto o aplicativo está aberto.
  // O navegador ativa a versão nova quando as páginas controladas forem fechadas.
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(
        keys
          .filter(key => (key.startsWith('rival-cache-') || key.startsWith('codm-stats-')) && key !== CACHE_NAME)
          .map(key => caches.delete(key))
      ))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  // Intercepta somente a navegação principal, não arquivos HTML solicitados por scripts.
  if (request.mode !== 'navigate') return;

  event.respondWith(
    fetch(request, { cache: 'no-store' })
      .then(response => {
        if (response && response.ok) {
          const copy = response.clone();
          caches.open(CACHE_NAME)
            .then(cache => cache.put(APP_ENTRY, copy))
            .catch(() => {});
        }
        return response;
      })
      .catch(() =>
        caches.open(CACHE_NAME)
          .then(cache => cache.match(APP_ENTRY))
          .then(cached => cached || Response.error())
      )
  );
});
