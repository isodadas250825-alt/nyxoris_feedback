// ============================================================
// NYXORIS KEY SYSTEM - Cloudflare Workers (TypeScript)
// ============================================================

interface Env {
  DB: D1Database;
}

const MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7";

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

// ============================================================
// API: Key Doğrulama (Lua için)
// ============================================================
async function verifyKey(req: Request, env: Env): Promise<Response> {
  const form = await req.formData();
  const userKey = (form.get("user_key") as string || "").trim();
  const hwid = (form.get("hwid") as string || "").trim();

  if (!userKey || !hwid) return new Response("INVALID", { status: 200 });

  const row = await env.DB.prepare(
    "SELECT * FROM keys WHERE key_value = ? AND is_deleted = 0"
  ).bind(userKey).first();

  if (!row) return new Response("INVALID", { status: 200 });
  if (row.is_active === 0) return new Response("INVALID", { status: 200 });

  if (row.expires_at) {
    const exp = new Date(row.expires_at as string).getTime();
    if (Date.now() > exp) return new Response("EXPIRED", { status: 200 });
  }

  let savedHwids: string[] = row.hwid ? (row.hwid as string).split(",") : [];
  if (!savedHwids.includes(hwid)) {
    if (savedHwids.length >= (row.max_devices as number)) {
      return new Response("LIMIT_FULL", { status: 200 });
    }
    savedHwids.push(hwid);
    await env.DB.prepare("UPDATE keys SET hwid = ? WHERE id = ?")
      .bind(savedHwids.join(","), row.id).run();
  }

  await env.DB.prepare("DELETE FROM online_logs WHERE key_value = ?")
    .bind(userKey).run();
  await env.DB.prepare(
    "INSERT INTO online_logs (key_value, hwid, last_seen) VALUES (?, ?, ?)"
  ).bind(userKey, hwid, new Date().toISOString()).run();

  return new Response("SUCCESS", { status: 200 });
}

// ============================================================
// Panel: Ana Sayfa
// ============================================================
async function panel(req: Request, env: Env): Promise<Response> {
  const keysResult = await env.DB.prepare(
    "SELECT * FROM keys WHERE is_deleted = 0 ORDER BY id DESC"
  ).all();
  const keys = keysResult.results || [];

  const twoMinAgo = new Date(Date.now() - 2 * 60 * 1000).toISOString();
  const onlineCountResult = await env.DB.prepare(
    "SELECT COUNT(*) as c FROM online_logs WHERE last_seen > ?"
  ).bind(twoMinAgo).first();
  const onlineCount = onlineCountResult?.c || 0;

  const onlineUsersResult = await env.DB.prepare(
    "SELECT * FROM online_logs WHERE last_seen > ?"
  ).bind(twoMinAgo).all();
  const onlineUsers = onlineUsersResult.results || [];

  const activePlayers: Record<string, number> = {};
  for (const u of onlineUsers) {
    const kv = u.key_value as string;
    activePlayers[kv] = (activePlayers[kv] || 0) + 1;
  }

  const formatTimeLeft = (expStr: string | null): string => {
    if (!expStr) return "SINIRSIZ";
    const delta = new Date(expStr).getTime() - Date.now();
    if (delta <= 0) return "SÜRESİ DOLDU";
    const d = Math.floor(delta / (1000 * 60 * 60 * 24));
    const h = Math.floor((delta / (1000 * 60 * 60)) % 24);
    const m = Math.floor((delta / (1000 * 60)) % 60);
    const s = Math.floor((delta / 1000) % 60);
    const res: string[] = [];
    if (d > 0) res.push(`${d}g`);
    if (h > 0) res.push(`${h}sa`);
    res.push(`${m}dk`);
    res.push(`${s}sn`);
    return res.join(" ");
  };

  const rowsHtml = keys.map((k: any) => {
    const onlineNow = activePlayers[k.key_value] || 0;
    const devCount = k.hwid ? (k.hwid as string).split(",").length : 0;
    const timeStr = formatTimeLeft(k.expires_at);
    const timeColor = (timeStr === "SÜRESİ DOLDU" || timeStr === "SINIRSIZ") ? "#ff003c" : "#00ffaa";
    return `<tr>
      <td><span class="key-badge">${k.key_value}</span><button style="background:none;border:none;color:#fff;cursor:pointer;" onclick="navigator.clipboard.writeText('${k.key_value}')">📋</button></td>
      <td><span style="color:${k.is_active === 1 ? '#00ffaa' : '#ff003c'};">${k.is_active === 1 ? '● AKTİF' : '○ PASİF'}</span></td>
      <td><span style="color:#00f3ff;font-weight:bold;">${onlineNow}</span> <span style="color:#888;font-size:10px;">kişi</span><br><span style="color:#888;font-size:10px;">${devCount}/${k.max_devices} Cihaz</span></td>
      <td><div class="hwid-list">${k.hwid ? (k.hwid as string).split(",").map((h: string) => "- " + h).join("<br>") : "-"}</div></td>
      <td><span class="time-badge" style="color:${timeColor};">${timeStr}</span></td>
      <td><a href="/toggle/${k.id}" style="color:#00f3ff;text-decoration:none;margin-right:5px;">AÇ/KAPA</a><a href="/del/${k.id}" style="color:#ff003c;text-decoration:none;">SİL</a></td>
    </tr>`;
  }).join("");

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
.time-badge{font-weight:bold;}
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
<input type="text" name="key_name" placeholder="NYXORIS-VIP" required style="border-color:#ff00ea;color:#ff00ea;">
<div style="display:flex;gap:8px;margin-bottom:10px;">
<input type="number" name="days" value="30" placeholder="GÜN" required>
<input type="number" name="max_devices" value="1" placeholder="CİHAZ" required>
</div>
<button type="submit" style="border-color:#ff00ea;color:#ff00ea;">OLUŞTUR</button></form></div>
<div class="panel-box" style="border-top-color:#00f3ff;"><h2>OTOMATİK ÜRET</h2>
<form method="POST" action="/bulk">
<input type="text" name="prefix" value="NYXORIS" required>
<div style="display:flex;gap:8px;margin-bottom:10px;">
<input type="number" name="count" value="10" placeholder="ADET" required>
<input type="number" name="days" value="30" placeholder="GÜN" required>
<input type="number" name="max_devices" value="1" placeholder="LİMİT" required>
</div>
<button type="submit">ÜRET</button></form></div>
</div>
<table>
<tr><th>KEY</th><th>DURUM</th><th>KULLANIM</th><th>HWID</th><th>KALAN SÜRE</th><th>İŞLEM</th></tr>
${rowsHtml}
</table>
</body></html>`;

  return new Response(html, { headers: { "Content-Type": "text/html" } });
}

// ============================================================
// Panel: Key Oluştur
// ============================================================
async function createKey(req: Request, env: Env): Promise<Response> {
  const form = await req.formData();
  const keyName = (form.get("key_name") as string || "").trim().toUpperCase();
  const days = parseInt(form.get("days") as string || "30");
  const maxDevices = parseInt(form.get("max_devices") as string || "1");
  if (!keyName) return new Response("Key adı gerekli", { status: 400 });

  const exp = new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();

  await env.DB.prepare(
    "INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)"
  ).bind(keyName, maxDevices, exp, new Date().toISOString()).run();

  return new Response(null, { status: 302, headers: { Location: "/" } });
}

// ============================================================
// Panel: Toplu Üret
// ============================================================
async function bulkGenerate(req: Request, env: Env): Promise<Response> {
  const form = await req.formData();
  const prefix = (form.get("prefix") as string || "NYXORIS").trim().toUpperCase();
  const count = parseInt(form.get("count") as string || "10");
  const days = parseInt(form.get("days") as string || "30");
  const maxDevices = parseInt(form.get("max_devices") as string || "1");

  const exp = new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();

  for (let i = 0; i < count; i++) {
    const rand = Array.from({ length: 12 }, () => 
      "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"[Math.floor(Math.random() * 36)]
    ).join("");
    const keyName = `${prefix}-${rand}`;
    await env.DB.prepare(
      "INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)"
    ).bind(keyName, maxDevices, exp, new Date().toISOString()).run();
  }

  return new Response(null, { status: 302, headers: { Location: "/" } });
}

// ============================================================
// Panel: Sil (is_deleted=1 yap)
// ============================================================
async function deleteKey(keyId: string, env: Env): Promise<Response> {
  await env.DB.prepare("UPDATE keys SET is_deleted = 1 WHERE id = ?")
    .bind(parseInt(keyId)).run();
  return new Response(null, { status: 302, headers: { Location: "/" } });
}

// ============================================================
// Panel: Aç/Kapa
// ============================================================
async function toggleKey(keyId: string, env: Env): Promise<Response> {
  const row = await env.DB.prepare("SELECT is_active FROM keys WHERE id = ?")
    .bind(parseInt(keyId)).first();
  if (row) {
    const newVal = row.is_active === 1 ? 0 : 1;
    await env.DB.prepare("UPDATE keys SET is_active = ? WHERE id = ?")
      .bind(newVal, parseInt(keyId)).run();
  }
  return new Response(null, { status: 302, headers: { Location: "/" } });
}

// ============================================================
// Ana Router
// ============================================================
export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const path = url.pathname;

    if (path === "/api/verify" && req.method === "POST") return verifyKey(req, env);
    if (path === "/create" && req.method === "POST") return createKey(req, env);
    if (path === "/bulk" && req.method === "POST") return bulkGenerate(req, env);
    if (path.startsWith("/del/")) return deleteKey(path.split("/")[2], env);
    if (path.startsWith("/toggle/")) return toggleKey(path.split("/")[2], env);
    if (path === "/") return panel(req, env);

    return new Response("NYXORIS", { status: 200 });
  },
};
