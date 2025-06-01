'use strict';

// Cache names
const CACHE_NAME = 'abta-app-cache-v1';
const TEMP_CACHE_NAME = 'abta-app-temp-cache';
const RESOURCES_CACHE_NAME = 'abta-app-resources';

// Cached app shell assets that are required for offline experience
const CORE_ASSETS = [
  "index.html",
  "flutter_bootstrap.js",
  "main.dart.js",
  "assets/FontManifest.json",
  "assets/AssetManifest.json",
  "assets/NOTICES",
  "favicon.png",
  "manifest.json",
  "icons/Icon-192.png",
  "icons/Icon-512.png",
];

// Add all the required files for the app to work offline
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(CORE_ASSETS);
    })
  );
  self.skipWaiting();
});

// When service worker is activated, remove old caches
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          if (
            cacheName !== CACHE_NAME &&
            cacheName !== TEMP_CACHE_NAME &&
            cacheName !== RESOURCES_CACHE_NAME
          ) {
            return caches.delete(cacheName);
          }
        })
      );
    })
  );
  self.clients.claim();
});

// Stale-while-revalidate strategy for most assets
self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  
  // Skip cross-origin requests
  if (!event.request.url.startsWith(self.location.origin)) return;
  
  // Skip URLs containing Google Firebase (they shouldn't be cached)
  if (event.request.url.includes('firebaseio.com') || 
      event.request.url.includes('googleapis.com')) {
    return;
  }

  // Application shell uses cache-first strategy
  if (CORE_ASSETS.some(asset => event.request.url.includes(asset))) {
    event.respondWith(
      caches.match(event.request).then((response) => {
        return response || fetch(event.request).then((fetchResponse) => {
          return caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, fetchResponse.clone());
            return fetchResponse;
          });
        });
      })
    );
    return;
  }

  // Dynamic content uses network-first, falling back to cache
  event.respondWith(
    fetch(event.request)
      .then((response) => {
        // Cache valid responses
        if (response && response.status === 200) {
          const responseToCache = response.clone();
          caches.open(RESOURCES_CACHE_NAME).then((cache) => {
            cache.put(event.request, responseToCache);
          });
        }
        return response;
      })
      .catch(() => {
        // If network request fails, try to serve from cache
        return caches.match(event.request);
      })
  );
});

// Periodically clean the resources cache to prevent it from growing too large
self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'CLEAN_CACHES') {
    event.waitUntil(
      caches.open(RESOURCES_CACHE_NAME).then((cache) => {
        cache.keys().then((keys) => {
          // Keep the 100 most recent entries
          if (keys.length > 100) {
            keys.slice(0, keys.length - 100).forEach((key) => {
              cache.delete(key);
            });
          }
        });
      })
    );
  }
}); 