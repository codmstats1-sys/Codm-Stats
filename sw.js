'use strict';

const CACHE_NAME = 'codm-stats-v3';
const APP_ENTRY = './index.html';

self.addEventListener('install', event => {
  // Ativa a versão nova imediatamente, sem depender de fechar todas as abas.
  event.waitUntil(self.skipWaiting());
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(
        keys
          .filter(key => key.startsWith('codm-stats-') && key !== CACHE_NAME)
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

  // Somente a página principal usa cache: sempre tenta obter o HTML publicado
  // mais recente; o cache é apenas uma contingência para uso offline.
  const isAppPage =
    request.mode === 'navigate' ||
    url.pathname.endsWith('/index.html') ||
    url.pathname === '/';

  if (!isAppPage) return;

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
