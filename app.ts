// ============================================================
// NYXORIS OFFICIAL™ KEY SYSTEM - Cloudflare Workers
// ============================================================

interface Env {
  DB: D1Database;
}

const MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7";

function getCookie(req: Request, name: string): string | null {
  const cookie = req.headers.get("Cookie") || "";
  const match = cookie.match(new RegExp(`(?:^|; )${name}=([^;]*)`));
  return match ? decodeURIComponent(match[1]) : null;
}
function isLoggedIn(req: Request): boolean {
  return getCookie(req, "admin") === "1";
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
// ORTAK STİL (Premium Tema)
// ============================================================
const SHARED_STYLE = `
@import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700;900&family=Rajdhani:wght@500;600;700&family=Share+Tech+Mono&display=swap');
* { box-sizing: border-box; margin: 0; padding: 0; }
body {
  background: radial-gradient(circle at 20% 10%, #0a1a2f 0%, #05070a 45%, #000 100%);
  color: #e6f1ff;
  font-family: 'Rajdhani', sans-serif;
  min-height: 100vh;
  overflow-x: hidden;
  position: relative;
}
body::before {
  content: "";
  position: fixed; inset: 0;
  background-image:
    linear-gradient(rgba(0, 200, 255, 0.05) 1px, transparent 1px),
    linear-gradient(90deg, rgba(0, 200, 255, 0.05) 1px, transparent 1px);
  background-size: 40px 40px;
  animation: gridPan 12s linear infinite;
  pointer-events: none; z-index: 0;
}
@keyframes gridPan {
  from { background-position: 0 0, 0 0; }
  to { background-position: 40px 40px, 40px 40px; }
}
@keyframes glowPulse {
  0%,100% { text-shadow: 0 0 8px #00e5ff, 0 0 22px #00e5ff, 0 0 40px #00b3ff; }
  50% { text-shadow: 0 0 12px #ffd400, 0 0 28px #ffd400, 0 0 50px #ff8a00; }
}
@keyframes floatUp {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}
@keyframes scanline {
  0% { top: -10%; }
  100% { top: 110%; }
}
`;

// ============================================================
// GİRİŞ SAYFASI
// ============================================================
function loginHtml(err: string | null): string {
  return `<!DOCTYPE html><html><head><meta charset="UTF-8"><title>NYXORIS™ Giriş</title>
<style>
${SHARED_STYLE}
.wrap { position: relative; z-index: 2; display: flex; justify-content: center; align-items: center; min-height: 100vh; padding: 20px; }
.card {
  position: relative; width: 400px; max-width: 100%;
  padding: 44px 34px 36px;
  border-radius: 20px;
  background: linear-gradient(145deg, rgba(0,20,35,0.92), rgba(0,0,0,0.92));
  border: 1px solid rgba(0,229,255,0.35);
  box-shadow: 0 0 35px rgba(0,229,255,0.25), inset 0 0 40px rgba(0,229,255,0.06);
  animation: floatUp 0.7s ease-out both;
  overflow: hidden;
}
.card::after {
  content: ""; position: absolute; left: 0; right: 0; height: 2px;
  background: linear-gradient(90deg, transparent, #00e5ff, #ffd400, transparent);
  animation: scanline 3.5s linear infinite;
  opacity: 0.7;
}
.card h1 {
  font-family: 'Orbitron', sans-serif; font-weight: 900; letter-spacing: 3px;
  font-size: 24px; text-align: center; color: #fff;
  animation: glowPulse 3s infinite ease-in-out;
  margin-bottom: 6px;
}
.card .tag { text-align: center; font-size: 12px; letter-spacing: 4px; color: #ffd400; opacity: 0.85; margin-bottom: 28px; font-family: 'Share Tech Mono'; }
.field { position: relative; margin-bottom: 18px; }
.field input {
  width: 100%; padding: 15px 16px; border-radius: 10px;
  background: rgba(0,0,0,0.65); border: 1px solid rgba(0,229,255,0.3);
  color: #00e5ff; font-family: 'Share Tech Mono'; font-size: 14px;
  letter-spacing: 1px; text-align: center; outline: none; transition: 0.3s;
}
.field input:focus { border-color: #ffd400; box-shadow: 0 0 16px rgba(255,212,0,0.35); color: #ffd400; }
.btn {
  width: 100%; padding: 15px; border-radius: 10px; border: none; cursor: pointer;
  font-family: 'Orbitron', sans-serif; font-weight: 700; letter-spacing: 2px; font-size: 14px;
  color: #001018;
  background: linear-gradient(135deg, #00e5ff 0%, #00b3ff 60%, #ffd400 100%);
  box-shadow: 0 0 18px rgba(0,229,255,0.45);
  transition: transform 0.2s, box-shadow 0.3s;
}
.btn:hover { transform: translateY(-2px) scale(1.02); box-shadow: 0 0 28px rgba(255,212,0,0.55); }
.err { color: #ff4d6d; text-align: center; font-weight: 700; margin-bottom: 14px; text-shadow: 0 0 10px rgba(255,77,109,0.6); animation: floatUp 0.3s ease both; }
.footnote { text-align: center; color: #5b7285; font-size: 11px; margin-top: 22px; letter-spacing: 1px; font-family: 'Share Tech Mono'; }
</style></head><body>
<div class="wrap">
  <div class="card">
    <h1>NYXORIS OFFICIAL™</h1>
    <div class="tag">KEY MANAGEMENT SYSTEM</div>
    ${err ? `<div class="err">${err}</div>` : ""}
    <form method="POST">
      <div class="field"><input type="password" name="master_key" placeholder="◈ MASTER KEY ◈" required autocomplete="off"></div>
      <button class="btn" type="submit">SİSTEME BAĞLAN</button>
    </form>
    <div class="footnote">© NYXORIS • YETKİLİ ERİŞİM</div>
  </div>
</div></body></html>`;
}

async function loginPage(req: Request): Promise<Response> {
  if (req.method === "POST") {
    const form = await req.formData();
    const enteredKey = (form.get("master_key") as string || "").trim();
    if (enteredKey === MASTER_KEY) {
      return new Response(null, {
        status: 302,
        headers: { "Location": "/", "Set-Cookie": "admin=1; Path=/; HttpOnly; SameSite=Lax" },
      });
    }
    return new Response(loginHtml("HATALI MASTER KEY!"), { status: 200, headers: { "Content-Type": "text/html; charset=utf-8" } });
  }
  return new Response(loginHtml(null), { status: 200, headers: { "Content-Type": "text/html; charset=utf-8" } });
}
// ============================================================
// PANEL
// ============================================================
async function panel(req: Request, env: Env): Promise<Response> {
  const keysResult = await env.DB.prepare("SELECT * FROM keys WHERE is_deleted = 0 ORDER BY id DESC").all();
  const keys = keysResult.results || [];

  const twoMinAgo = new Date(Date.now() - 2 * 60 * 1000).toISOString();
  const onlineCountResult = await env.DB.prepare("SELECT COUNT(*) as c FROM online_logs WHERE last_seen > ?").bind(twoMinAgo).first();
  const onlineCount = onlineCountResult?.c || 0;

  const onlineUsersResult = await env.DB.prepare("SELECT * FROM online_logs WHERE last_seen > ?").bind(twoMinAgo).all();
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
    const timeColor = (timeStr === "SÜRESİ DOLDU") ? "#ff4d6d" : (timeStr === "SINIRSIZ" ? "#ffd400" : "#00e5ff");
    return `<tr>
      <td><span class="key-badge">${k.key_value}</span><button class="copy-btn" onclick="navigator.clipboard.writeText('${k.key_value}');this.textContent='✅';setTimeout(()=>this.textContent='📋',900)">📋</button></td>
      <td><span style="color:${k.is_active === 1 ? '#00ffa3' : '#ff4d6d'}; font-weight:700;">${k.is_active === 1 ? '● AKTİF' : '○ PASİF'}</span></td>
      <td>
        <div class="usage"><span class="usage-count">${onlineNow}</span> <span class="usage-small">/ ${k.max_devices} kişi</span></div>
        <div class="usage-small">${devCount} Cihaz Kayıtlı</div>
      </td>
      <td><div class="hwid-list">${k.hwid ? (k.hwid as string).split(",").map((h: string) => "- " + h).join("<br>") : "-"}</div></td>
      <td><span class="time-badge" style="color:${timeColor};">${timeStr}</span></td>
      <td class="actions">
        <a class="btn-act btn-toggle" href="/toggle/${k.id}">AÇ/KAPA</a>
        <a class="btn-act btn-del" href="/del/${k.id}">SİL</a>
      </td>
    </tr>`;
  }).join("");

  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><title>NYXORIS OFFICIAL™ KEY PANELİ</title>
<style>
${SHARED_STYLE}
.page { position: relative; z-index: 2; padding: 22px; max-width: 1300px; margin: 0 auto; }
.topbar { display: flex; justify-content: space-between; align-items: center; padding-bottom: 18px; margin-bottom: 26px; border-bottom: 1px solid rgba(0,229,255,0.25); animation: floatUp 0.6s ease both; }
.brand h1 { font-family: 'Orbitron', sans-serif; font-weight: 900; letter-spacing: 2px; font-size: 26px; color: #fff; animation: glowPulse 4s infinite ease-in-out; }
.brand .sub { font-family: 'Share Tech Mono'; letter-spacing: 4px; font-size: 11px; color: #ffd400; margin-top: 4px; }
.logout { color: #ffd400; border: 1px solid #ffd400; padding: 8px 16px; text-decoration: none; border-radius: 8px; font-weight: 700; letter-spacing: 1px; font-size: 12px; transition: 0.3s; font-family: 'Orbitron', sans-serif; }
.logout:hover { background: rgba(255,212,0,0.15); box-shadow: 0 0 18px rgba(255,212,0,0.4); }
.stats { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 26px; }
.stat-box { background: linear-gradient(145deg, rgba(0,25,40,0.9), rgba(0,0,0,0.9)); border: 1px solid rgba(0,229,255,0.28); border-radius: 14px; padding: 20px; text-align: center; position: relative; overflow: hidden; animation: floatUp 0.7s ease both; }
.stat-box::before { content: ""; position: absolute; top: 0; left: 0; width: 100%; height: 3px; background: linear-gradient(90deg, #00e5ff, #ffd400); }
.stat-box:nth-child(2)::before { background: linear-gradient(90deg, #ffd400, #ff8a00); }
.stat-label { font-family: 'Share Tech Mono'; font-size: 12px; letter-spacing: 3px; color: #6a8ba3; margin-bottom: 8px; }
.stat-val { font-family: 'Orbitron', sans-serif; font-weight: 900; font-size: 34px; color: #00e5ff; text-shadow: 0 0 16px rgba(0,229,255,0.6); }
.stat-box:nth-child(2) .stat-val { color: #ffd400; text-shadow: 0 0 16px rgba(255,212,0,0.6); }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 26px; }
@media (max-width: 700px) { .grid { grid-template-columns: 1fr; } .stats { grid-template-columns: 1fr; } }
.panel-box { background: linear-gradient(145deg, rgba(0,20,35,0.9), rgba(0,0,0,0.92)); border-radius: 14px; padding: 20px; border: 1px solid rgba(255,255,255,0.06); border-top: 3px solid #00e5ff; animation: floatUp 0.8s ease both; }
.panel-box.pink { border-top-color: #ffd400; }
.panel-box h2 { font-family: 'Orbitron', sans-serif; font-size: 14px; letter-spacing: 2px; color: #fff; margin-bottom: 16px; }
.panel-box input { width: 100%; padding: 12px; margin-bottom: 10px; background: rgba(0,0,0,0.7); border: 1px solid rgba(0,229,255,0.25); color: #00e5ff; border-radius: 8px; font-family: 'Share Tech Mono'; font-size: 13px; outline: none; transition: 0.3s; }
.panel-box input:focus { border-color: #ffd400; box-shadow: 0 0 12px rgba(255,212,0,0.3); color: #ffd400; }
.flex-inputs { display: flex; gap: 8px; }
.flex-inputs input { flex: 1; }
.btn-main { width: 100%; padding: 12px; border-radius: 8px; border: none; cursor: pointer; font-family: 'Orbitron', sans-serif; font-weight: 700; letter-spacing: 2px; font-size: 13px; background: linear-gradient(135deg, #00e5ff, #00b3ff); color: #001018; transition: 0.25s; box-shadow: 0 0 14px rgba(0,229,255,0.4); }
.btn-main:hover { transform: translateY(-2px); box-shadow: 0 0 22px rgba(0,229,255,0.65); }
.btn-main.pink { background: linear-gradient(135deg, #ffd400, #ff8a00); box-shadow: 0 0 14px rgba(255,212,0,0.4); }
.btn-main.pink:hover { box-shadow: 0 0 22px rgba(255,212,0,0.65); }
.section-title { font-family: 'Orbitron', sans-serif; letter-spacing: 2px; font-size: 16px; color: #fff; margin-bottom: 14px; border-bottom: 1px solid rgba(0,229,255,0.2); padding-bottom: 10px; }
table { width: 100%; border-collapse: collapse; background: rgba(5,10,18,0.85); border-radius: 14px; overflow: hidden; font-size: 13px; box-shadow: 0 0 25px rgba(0,229,255,0.08); }
th { background: #000; color: #00e5ff; padding: 14px 12px; text-align: left; font-family: 'Orbitron', sans-serif; font-size: 11px; letter-spacing: 1.5px; border-bottom: 2px solid rgba(0,229,255,0.25); }
td { padding: 14px 12px; border-bottom: 1px solid rgba(255,255,255,0.05); vertical-align: middle; }
tr:hover td { background: rgba(0,229,255,0.04); }
.key-badge { background: rgba(0,0,0,0.7); border: 1px solid #00ffa3; color: #00ffa3; padding: 5px 10px; border-radius: 6px; font-weight: 700; font-family: 'Share Tech Mono'; font-size: 12px; box-shadow: 0 0 10px rgba(0,255,163,0.2); }
.copy-btn { background: none; border: none; color: #fff; cursor: pointer; font-size: 15px; margin-left: 6px; transition: 0.2s; }
.copy-btn:hover { color: #ffd400; transform: scale(1.2); }
.usage-count { color: #ffd400; font-weight: 700; font-family: 'Orbitron'; font-size: 15px; }
.usage-small { color: #6a8ba3; font-size: 10px; font-family: 'Share Tech Mono'; }
.time-badge { font-family: 'Orbitron'; font-weight: 700; font-size: 13px; white-space: nowrap; }
.hwid-list { font-size: 10px; color: #8aa8bd; max-width: 130px; word-break: break-all; line-height: 1.3; font-family: 'Share Tech Mono'; }
.actions { white-space: nowrap; }
.btn-act { padding: 6px 10px; border-radius: 6px; text-decoration: none; font-size: 11px; font-weight: 700; font-family: 'Orbitron'; display: inline-block; margin-right: 4px; transition: 0.25s; }
.btn-toggle { border: 1px solid #00e5ff; color: #00e5ff; }
.btn-toggle:hover { background: rgba(0,229,255,0.15); box-shadow: 0 0 12px rgba(0,229,255,0.5); }
.btn-del { border: 1px solid #ff4d6d; color: #ff4d6d; }
.btn-del:hover { background: rgba(255,77,109,0.15); box-shadow: 0 0 12px rgba(255,77,109,0.5); }
</style></head><body>
<div class="page">
  <div class="topbar">
    <div class="brand">
      <h1>NYXORIS OFFICIAL™ KEY PANELİ</h1>
      <div class="sub">PREMIUM EDITION</div>
    </div>
    <a class="logout" href="/logout">ÇIKIŞ YAP</a>
  </div>

  <div class="stats">
    <div class="stat-box"><div class="stat-label">● CANLI BAĞLANTI</div><div class="stat-val">${onlineCount}</div></div>
    <div class="stat-box"><div class="stat-label">◆ TOPLAM KEY</div><div class="stat-val">${keys.length}</div></div>
  </div>

  <div class="grid">
    <div class="panel-box pink"><h2>⚡ MANUEL KEY OLUŞTUR</h2>
      <form method="POST" action="/create">
        <input type="text" name="key_name" placeholder="NYXORIS-VIP" required style="border-color: rgba(255,212,0,0.4); color: #ffd400;">
        <div class="flex-inputs" style="margin-bottom: 10px;">
          <input type="number" name="days" value="30" placeholder="GÜN" required>
          <input type="number" name="max_devices" value="1" placeholder="CİHAZ" required>
        </div>
        <button class="btn-main pink" type="submit">KEY OLUŞTUR</button>
      </form>
    </div>
    <div class="panel-box"><h2>🚀 OTOMATİK TOPLU ÜRET</h2>
      <form method="POST" action="/bulk">
        <input type="text" name="prefix" value="NYXORIS" placeholder="ÖN EK" required>
        <div class="flex-inputs" style="margin-bottom: 10px;">
          <input type="number" name="count" value="10" placeholder="ADET" required>
          <input type="number" name="days" value="30" placeholder="GÜN" required>
          <input type="number" name="max_devices" value="1" placeholder="LİMİT" required>
        </div>
        <button class="btn-main" type="submit">TOPLU ÜRET</button>
      </form>
    </div>
  </div>

  <div class="section-title">◆ KEY HAVUZU</div>
  <table>
    <tr><th>KEY</th><th>DURUM</th><th>KULLANIM</th><th>HWID</th><th>KALAN SÜRE</th><th>İŞLEM</th></tr>
    ${rowsHtml}
  </table>
</div>
</body></html>`;

  return new Response(html, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}

// ============================================================
// Panel İşlemleri
// ============================================================
async function createKey(req: Request, env: Env): Promise<Response> {
  const form = await req.formData();
  const keyName = (form.get("key_name") as string || "").trim().toUpperCase();
  const days = parseInt(form.get("days") as string || "30");
  const maxDevices = parseInt(form.get("max_devices") as string || "1");
  if (!keyName) return new Response("Key adı gerekli", { status: 400 });
  const exp = new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();
  await env.DB.prepare("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)")
    .bind(keyName, maxDevices, exp, new Date().toISOString()).run();
  return new Response(null, { status: 302, headers: { "Location": "/" } });
}

async function bulkGenerate(req: Request, env: Env): Promise<Response> {
  const form = await req.formData();
  const prefix = (form.get("prefix") as string || "NYXORIS").trim().toUpperCase();
  const count = parseInt(form.get("count") as string || "10");
  const days = parseInt(form.get("days") as string || "30");
  const maxDevices = parseInt(form.get("max_devices") as string || "1");
  const exp = new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();
  for (let i = 0; i < count; i++) {
    const rand = Array.from({ length: 12 }, () => "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"[Math.floor(Math.random() * 36)]).join("");
    const keyName = `${prefix}-${rand}`;
    await env.DB.prepare("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)")
      .bind(keyName, maxDevices, exp, new Date().toISOString()).run();
  }
  return new Response(null, { status: 302, headers: { "Location": "/" } });
}

async function deleteKey(keyId: string, env: Env): Promise<Response> {
  await env.DB.prepare("UPDATE keys SET is_deleted = 1 WHERE id = ?").bind(parseInt(keyId)).run();
  return new Response(null, { status: 302, headers: { "Location": "/" } });
}

async function toggleKey(keyId: string, env: Env): Promise<Response> {
  const row = await env.DB.prepare("SELECT is_active FROM keys WHERE id = ?").bind(parseInt(keyId)).first();
  if (row) {
    const newVal = row.is_active === 1 ? 0 : 1;
    await env.DB.prepare("UPDATE keys SET is_active = ? WHERE id = ?").bind(newVal, parseInt(keyId)).run();
  }
  return new Response(null, { status: 302, headers: { "Location": "/" } });
}

// ============================================================
// Ana Router
// ============================================================
export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const url = new URL(req.url);
    const path = url.pathname;

    if (path === "/api/verify" && req.method === "POST") return verifyKey(req, env);
    if (path === "/login") return loginPage(req);
    if (path === "/logout") {
      return new Response(null, { status: 302, headers: { "Location": "/login", "Set-Cookie": "admin=; Path=/; Max-Age=0" } });
    }
    if (!isLoggedIn(req)) return new Response(null, { status: 302, headers: { "Location": "/login" } });

    if (path === "/create" && req.method === "POST") return createKey(req, env);
    if (path === "/bulk" && req.method === "POST") return bulkGenerate(req, env);
    if (path.startsWith("/del/")) return deleteKey(path.split("/")[2], env);
    if (path.startsWith("/toggle/")) return toggleKey(path.split("/")[2], env);
    if (path === "/") return panel(req, env);

    return new Response("NYXORIS", { status: 200 });
  },
};
