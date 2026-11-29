'use strict';

const CACHE_NAME = 'codm-stats-v4';
const APP_ENTRY = new URL('./index.html', self.registration.scope).href;

self.addEventListener('install', event => {
  // O novo worker pode assumir sem forçar a página aberta a reiniciar.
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

  const isAppPage =
    request.mode === 'navigate' ||
    url.href === APP_ENTRY ||
    url.pathname.endsWith('/index.html');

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
