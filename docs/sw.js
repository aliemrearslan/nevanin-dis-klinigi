const CACHE_NAME = 'neva-dis-klinigi-v8';
const ASSETS = [
  './',
  './index.html',
  './manifest.json',
  './three.min.js',
  './vendor/GLTFLoader.js',
  './vendor/DRACOLoader.js',
  './vendor/RoomEnvironment.js',
  './audio_3d.js',
  './feedback_manager.js',
  './cat_models_config.js',
  './cat_models_3d.js',
  './model_loader_service.js',
  './tools_3d.js',
  './pwa_shell.js',
  './icons/icon-192.png',
  './icons/icon-512.png',
  './icons/apple-touch-icon.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request).then((cached) => cached || fetch(event.request))
  );
});
