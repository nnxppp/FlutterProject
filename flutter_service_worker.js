'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"index.html": "6576afdfefefc37f3c18de558dc96d20",
"/": "6576afdfefefc37f3c18de558dc96d20",
"manifest.json": "a5a769112740d9347cd9ee7038a060a5",
"version.json": "ff966ab969ba381b900e61629bfb9789",
"flutter.js": "888483df48293866f9f41d3d9274a779",
"assets/AssetManifest.bin": "766b69eba32dcbd407c0836d06f66eed",
"assets/fonts/MaterialIcons-Regular.otf": "7b7174d49fb17e0cd667ec360fc5e4ed",
"assets/NOTICES": "2e8907c2887b657cbdad67c5061152c5",
"assets/AssetManifest.bin.json": "aa13ce86ea154acb38d4eb7b13e95892",
"assets/assets/fonts/NotoSansThai-Regular.zip": "9ab34534d26c6b05766f347a7c5f6b3f",
"assets/assets/fonts/NotoSansThai-Regular.ttf": "07d8702d3a1417d3b5407d2ecdc94e22",
"assets/assets/mccc.png": "b76ed035ab7df98af8b218b21affc452",
"assets/assets/top_menu.png": "5959999aad86f69b278512da84f62286",
"assets/assets/leaf.png": "b6be67b6044b841d4d49c5a9a2905f84",
"assets/assets/bottom_menu.png": "dd0bd7651a92f5d32c3867506543f41b",
"assets/assets/top_login.png": "bce30974425f75cfada17e2287becc77",
"assets/assets/bottom_login.PNG": "f8cda370aba2f9f67e82e0a2f81bd6ab",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/packages/win_ble/assets/BLEServer.exe": "28aa0e2566083c860f029ff4bc32c4ce",
"assets/packages/esc_pos_utils_plus/resources/capabilities.json": "cfcc98d389d1ee4358f773efe8a9cdac",
"assets/FontManifest.json": "dc7ff4572b581dd2d96e50203a0f5202",
"assets/AssetManifest.json": "7a33e62228aa238425e9385b90270edc",
"icons/mccc.png": "85658fa97988ee2e1a95ab356cb09e4d",
"canvaskit/skwasm.js": "1ef3ea3a0fec4569e5d531da25f34095",
"canvaskit/skwasm_heavy.js": "413f5b2b2d9345f37de148e2544f584f",
"canvaskit/chromium/canvaskit.js": "5e27aae346eee469027c80af0751d53d",
"canvaskit/chromium/canvaskit.js.symbols": "193deaca1a1424049326d4a91ad1d88d",
"canvaskit/chromium/canvaskit.wasm": "24c77e750a7fa6d474198905249ff506",
"canvaskit/skwasm_heavy.js.symbols": "3c01ec03b5de6d62c34e17014d1decd3",
"canvaskit/canvaskit.js": "140ccb7d34d0a55065fbd422b843add6",
"canvaskit/skwasm.js.symbols": "0088242d10d7e7d6d2649d1fe1bda7c1",
"canvaskit/canvaskit.js.symbols": "58832fbed59e00d2190aa295c4d70360",
"canvaskit/skwasm.wasm": "264db41426307cfc7fa44b95a7772109",
"canvaskit/skwasm_heavy.wasm": "8034ad26ba2485dab2fd49bdd786837b",
"canvaskit/canvaskit.wasm": "07b9f5853202304d3b0749d9306573cc",
"flutter_bootstrap.js": "e1e4d8546cad8d9ed6ad4e5a4069e6d1",
"main.dart.js": "24945cd12ce0ff3e98ab1d1c81725e93",
"images/news06.png": "2519c6eb00aead37d328424bf3e3ce1a",
"images/IMG_8149.jpg": "30d84b94cd80f78d0820190a49665b56",
"images/IMG_8148.jpg": "eb43eb95dc1abbffae9e43ab04f60dcb",
"images/news10.png": "cc4d77b58cd43c7c0e8918b290bd857b",
"images/news09.png": "7c38454c8d696f93f4d01bae96cddfcb",
"images/news07.png": "55b0f291d5c0c89c650de6d438b7ff9c",
"images/news02.png": "30a9db437906cbb85ab4a2fa1360a9cb",
"images/IMG_8147.jpg": "94051ff9b443e3b87cfa17a3e2cc96a2",
"images/mccc.png": "b76ed035ab7df98af8b218b21affc452",
"images/IMG_8155.jpg": "b02f7ece4dd21f2628f9294f9c20bf0e",
"images/news03.png": "cb3cfc321d842fb23dbf8a6e7b9f18e0",
"images/IMG_8146.jpg": "34ba18696c180a88cc5bbbeb189bf435",
"images/IMG_8152.jpg": "87ff38a12e73395931032d2054271bc2",
"images/%E0%B8%AD%E0%B8%A7.png": "3f2da8386303b287f417edb38b572d9b",
"images/IMG_8144.jpg": "6a46551d7c1fc5dbc2a6c307092ca3ab",
"images/news01.png": "b97fa25b5c4145435edda9b629a459bc",
"images/IMG_8150.jpg": "cd62c412a6d5cbd998fc5bd9c2c209c6",
"images/IMG_8153.jpg": "bb3f7c5b105708ff481063c21d33bea7",
"images/ku.png": "eef9e6c63bac8e1c08dbae129f5d8762",
"images/news05.png": "b8ac68a618a807286632f94f5161c213",
"images/IMG_8157.jpg": "81e8099ab35f7fbd4814959de1fc3943",
"images/IMG_8142.jpg": "e964724bc69eb2015d164e5fa6d56393",
"images/IMG_8156.jpg": "05306abd6dbfd7cf6cad812b2b67e31c",
"images/IMG_8151.jpg": "f4bd09886e9cfb5c41e1101f60d532a4",
"images/%E0%B8%A7%E0%B8%8A.webp": "75d237862205c8b49c783d4c8b2ab225",
"images/news08.png": "010e786bd463278a3c58e88001688653",
"images/news04.png": "9ff2e5a21b2717b5616906ecba53d2e3",
"images/IMG_8143.jpg": "d42bddda6e098e08d3bfdee3c3b96f15",
"images/IMG_8154.jpg": "9e3251ca660acb9d84d45787426177ca",
"images/IMG_8140.jpg": "96573449032247e167eafed3e9afb1a8"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
