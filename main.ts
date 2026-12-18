// ============================================================
// NYXORIS KEY SYSTEM - Deno Deploy (TypeScript)
// ============================================================

const MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7";
const kv = await Deno.openKv();

// Yardımcı: JSON cevap
function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

// ============================================================
// API: Key Doğrulama (Lua için)
// ============================================================
async function verifyKey(req: Request): Promise<Response> {
  const form = await req.formData();
  const userKey = (form.get("user_key") as string || "").trim();
  const hwid = (form.get("hwid") as string || "").trim();

  if (!userKey || !hwid) return new Response("INVALID", { status: 200 });

  const entry = await kv.get(["keys", userKey]);
  if (!entry.value) return new Response("INVALID", { status: 200 });

  const keyData = entry.value as any;

  if (keyData.is_active === 0) return new Response("INVALID", { status: 200 });

  // Süre kontrolü
  if (keyData.expires_at) {
    const exp = new Date(keyData.expires_at).getTime();
    if (Date.now() > exp) return new Response("EXPIRED", { status: 200 });
  }

  // HWID kontrolü
  let savedHwids: string[] = keyData.hwid ? keyData.hwid.split(",") : [];
  if (!savedHwids.includes(hwid)) {
    if (savedHwids.length >= keyData.max_devices) {
      return new Response("LIMIT_FULL", { status: 200 });
    }
    savedHwids.push(hwid);
    keyData.hwid = savedHwids.join(",");
  }

  // Online log
  keyData.last_seen = new Date().toISOString();
  keyData.online_hwid = hwid;
  await kv.set(["keys", userKey], keyData);

  return new Response("SUCCESS", { status: 200 });
}

// ============================================================
// Panel: Ana Sayfa
// ============================================================
async function panel(req: Request): Promise<Response> {
  const keys: any[] = [];
  const iter = kv.list({ prefix: ["keys"] });
  for await (const entry of iter) {
    keys.push(entry.value);
  }
  keys.sort((a, b) => (b.id || 0) - (a.id || 0));

  // Online sayısı (son 2 dakika)
  const twoMinAgo = Date.now() - 2 * 60 * 1000;
  const onlineCount = keys.filter((k) => {
    if (!k.last_seen) return false;
    return new Date(k.last_seen).getTime() > twoMinAgo;
  }).length;

  const html = `<!DOCTYPE html>
<html><head><meta charset="UTF-8"><title>NYXORIS PANEL</title>
<style>
body{background:#05070a;color:#e0e0e0;font-family:monospace;margin:0;padding:15px;}
.header{display:flex;justify-content:space-between;border-bottom:2px solid #00f3ff;padding-bottom:15px;margin-bottom:30px;}
h1{color:#fff;text-shadow:0 0 10px #00f3ff;margin:0;}
.stats{display:flex;gap:15px;margin-bottom:20px;}
.stat-box{background:#111;border:1px solid #00f3ff;border-radius:8px;padding:15px;flex:1;text-align:center;}
.stat-val{font-size:28px;color:#00ffaa;font-weight:bold;}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:15px;margin-bottom:20px;}
.panel-box{background:#111;border-top:3px solid #ff00ea;border-radius:8px;padding:15px;}
input{width:100%;padding:12px;margin-bottom:10px;background:#000;border:1px solid #555;color:#00f3ff;border-radius:5px;box-sizing:border-box;}
button{width:100%;padding:12px;background:transparent;border:2px solid #00f3ff;color:#00f3ff;font-weight:bold;border-radius:5px;cursor:pointer;}
table{width:100%;border-collapse:collapse;background:#111;font-size:12px;}
th{background:#000;color:#00f3ff;padding:12px;text-align:left;}
td{padding:12px;border-bottom:1px solid #222;}
.key-badge{border:1px solid #00ffaa;color:#00ffaa;padding:4px 8px;border-radius:4px;font-weight:bold;}
.time-badge{color:#ff00ea;font-weight:bold;}
.hwid-list{font-size:10px;color:#aaa;max-width:120px;word-break:break-all;}
</style></head><body>
<div class="header"><h1>NYXORIS OFFICIAL</h1></div>
<div class="stats">
<div class="stat-box"><h3>CANLI</h3><div class="stat-val">${onlineCount}</div></div>
<div class="stat-box" style="border-color:#ff00ea;"><h3>TOPLAM KEY</h3><div class="stat-val" style="color:#ff00ea;">${keys.length}</div></div>
</div>
<div class="grid">
<div class="panel-box"><h2>KEY OLUŞTUR</h2>
<form method="POST" action="/create">
<input type="text" name="key_name" placeholder="NYXORIS-VIP" required>
<div style="display:flex;gap:8px;margin-bottom:10px;">
<input type="number" name="days" value="30" placeholder="GÜN" required>
<input type="number" name="max_devices" value="1" placeholder="CİHAZ" required>
</div>
<button type="submit">OLUŞTUR</button></form></div>
</div>
<table>
<tr><th>KEY</th><th>DURUM</th><th>KULLANIM</th><th>HWID</th><th>KALAN SÜRE</th></tr>
${keys.map((k) => {
  const timeLeft = k.expires_at ? Math.max(0, new Date(k.expires_at).getTime() - Date.now()) : -1;
  const daysLeft = timeLeft > 0 ? Math.floor(timeLeft / (1000 * 60 * 60 * 24)) + " GÜN" : (timeLeft === 0 ? "SÜRESİ DOLDU" : "SINIRSIZ");
  return `<tr>
<td><span class="key-badge">${k.key_value}</span></td>
<td><span style="color:${k.is_active === 1 ? '#00ffaa' : '#ff003c'};">${k.is_active === 1 ? '● AKTİF' : '○ PASİF'}</span></td>
<td>${k.hwid ? k.hwid.split(",").length : 0} / ${k.max_devices}</td>
<td><div class="hwid-list">${k.hwid || '-'}</div></td>
<td><span class="time-badge">${daysLeft}</span></td>
</tr>`;
}).join("")}
</table>
</body></html>`;

  return new Response(html, { headers: { "Content-Type": "text/html" } });
}

// ============================================================
// Panel: Key Oluştur
// ============================================================
async function createKey(req: Request): Promise<Response> {
  const form = await req.formData();
  const keyName = (form.get("key_name") as string || "").trim().toUpperCase();
  const days = parseInt(form.get("days") as string || "30");
  const maxDevices = parseInt(form.get("max_devices") as string || "1");

  if (!keyName) return new Response("Key adı gerekli", { status: 400 });

  const expiresAt = new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();

  await kv.set(["keys", keyName], {
    id: Date.now(),
    key_value: keyName,
    hwid: "",
    max_devices: maxDevices,
    expires_at: expiresAt,
    is_active: 1,
    is_deleted: 0,
  });

  return new Response(null, { status: 302, headers: { Location: "/" } });
}

// ============================================================
// Ana Router
// ============================================================
Deno.serve(async (req) => {
  const url = new URL(req.url);
  const path = url.pathname;

  if (path === "/api/verify" && req.method === "POST") return verifyKey(req);
  if (path === "/create" && req.method === "POST") return createKey(req);
  if (path === "/") return panel(req);

  return new Response("NYXORIS", { status: 200 });
});
