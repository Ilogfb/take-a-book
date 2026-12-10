// Service worker de TAB: cachea la interfaz para que abra rápido y sea instalable.
// Los datos (Supabase) siempre van a la red; nunca se cachean.
const CACHE = 'tab-v37';
const ARCHIVOS = ['./', './index.html', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png', './icons/utec-marca.png', './icons/unit-marca.png'];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(ARCHIVOS)));
  self.skipWaiting();
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
  );
  self.clients.claim();
});

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return; // Supabase y CDN: red directa
  e.respondWith(fetch(e.request).catch(() => caches.match(e.request)));
});
