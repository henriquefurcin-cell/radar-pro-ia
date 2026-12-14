const CACHE='radar-pro-shell-1.0.0';
const BASE=new URL('./',self.location.href);
const paths=['index.html','manifest.webmanifest','icons/icon-192.png','icons/icon-512.png','icons/maskable-512.png'];
const urls=paths.map(p=>new URL(p,BASE).href);
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(urls))));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('radar-pro-shell-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{let r=e.request,u=new URL(r.url);if(r.method!=='GET'||u.origin!==BASE.origin)return;let shell=new URL('index.html',BASE).href;let isPage=r.mode==='navigate'&&(u.pathname===BASE.pathname||u.pathname===new URL(shell).pathname);if(!isPage&&!urls.includes(u.href))return;e.respondWith((async()=>{try{let response=await fetch(r,{cache:'no-cache'});if(response.ok){let c=await caches.open(CACHE);await c.put(isPage?shell:u.href,response.clone());return response}throw Error('Network unavailable')}catch{let cached=await (await caches.open(CACHE)).match(isPage?shell:u.href);return cached||new Response('Sem conexão. Abra o aplicativo online primeiro.',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}})}})())});
