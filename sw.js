const C="chosen-v28";
const IMG="img-v1";
const SHELL=["./","index.html","config.js","manifest.webmanifest","icon-192.png","logo.png","apple-touch-icon.png"];
const LIB="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.58.0/dist/umd/supabase.min.js";
self.addEventListener("install",e=>{
  e.waitUntil(caches.open(C).then(c=>Promise.all([
    ...SHELL.map(u=>c.add(u).catch(()=>{})),
    fetch(LIB,{mode:"no-cors"}).then(r=>c.put(LIB,r)).catch(()=>{})
  ])).then(()=>self.skipWaiting()));
});
self.addEventListener("activate",e=>{
  e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C&&x!==IMG).map(x=>caches.delete(x)))).then(()=>self.clients.claim()));
});
self.addEventListener("fetch",e=>{
  if(e.request.method!=="GET")return;
  const u=new URL(e.request.url);
  if(u.hostname.endsWith(".supabase.co")&&u.pathname.includes("/storage/v1/object/public/")){
    e.respondWith(caches.open(IMG).then(c=>c.match(e.request).then(m=>m||fetch(e.request).then(r=>{if(r.ok||r.type==="opaque")c.put(e.request,r.clone());return r}))));
    return;
  }
  if(["cdn.jsdelivr.net","fonts.googleapis.com","fonts.gstatic.com"].includes(u.hostname)){
    e.respondWith(caches.match(e.request).then(m=>m||fetch(e.request).then(r=>{
      if(r.ok||r.type==="opaque"){const c=r.clone();caches.open(C).then(x=>x.put(e.request,c))}return r})));
    return;
  }
  if(u.origin!==location.origin||u.pathname.startsWith("/.netlify"))return;
  e.respondWith(fetch(e.request).then(r=>{const c=r.clone();caches.open(C).then(x=>x.put(e.request,c));return r}).catch(()=>caches.match(e.request).then(m=>m||caches.match("index.html"))));
});
