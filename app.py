import asyncio
from workers import WorkerEntrypoint, wsgi, Response
from flask import Flask, request, render_template_string, redirect, url_for, session
from datetime import datetime, timedelta
import random, string

app = Flask(__name__)
app.secret_key = "NYXORIS_OFFICIAL_ULTRA_SECRET"
MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7"

DB = None

@app.route('/api/verify', methods=['POST'])
def verify():
    global DB
    u_key = request.form.get('user_key', '').strip()
    hwid = request.form.get('hwid', '').strip()
    if not u_key or not hwid: return Response("INVALID", mimetype='text/plain')
    
    async def query():
        return await DB.prepare("SELECT * FROM keys WHERE key_value=? AND is_deleted=0").bind(u_key).first()
    row = asyncio.run(query())
    
    if not row: return Response("INVALID", mimetype='text/plain')
    if row['is_active'] == 0: return Response("INVALID", mimetype='text/plain')
    if row['expires_at'] and datetime.now() > datetime.strptime(row['expires_at'], "%Y-%m-%d %H:%M:%S"): 
        return Response("EXPIRED", mimetype='text/plain')
    
    saved_hwid = row['hwid']
    if saved_hwid:
        h_list = saved_hwid.split(",")
        if hwid not in h_list:
            if len(h_list) >= row['max_devices']: return Response("LIMIT_FULL", mimetype='text/plain')
            new_hwid = saved_hwid + "," + hwid
            asyncio.run(DB.prepare("UPDATE keys SET hwid=? WHERE id=?").bind(new_hwid, row['id']).run())
    else:
        asyncio.run(DB.prepare("UPDATE keys SET hwid=? WHERE id=?").bind(hwid, row['id']).run())
        
    asyncio.run(DB.prepare("DELETE FROM online_logs WHERE key_value=?").bind(u_key).run())
    asyncio.run(DB.prepare("INSERT INTO online_logs (key_value, hwid, last_seen) VALUES (?, ?, ?)").bind(u_key, hwid, datetime.now().strftime("%Y-%m-%d %H:%M:%S")).run())
    return Response("SUCCESS", mimetype='text/plain')

@app.route('/login', methods=['GET', 'POST'])
def login():
    err = None
    if request.method == 'POST':
        if request.form.get('master_key', '').strip() == MASTER_KEY:
            session['logged_in'] = True; return redirect(url_for('panel'))
        err = "HATALI MASTER KEY!"
    return render_template_string("""
    <body style="background:#05070a;color:#0f0;font-family:monospace;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;">
    <div style="border:2px solid #00f3ff;padding:40px;border-radius:15px;text-align:center;box-shadow:0 0 30px #00f3ff;width:350px;">
    <h2 style="color:#fff;text-shadow:0 0 15px #00f3ff;margin-top:0;letter-spacing:3px;font-family:sans-serif;">NYXORIS OFFICIAL</h2>
    <p style="color:#666;font-size:12px;margin-bottom:25px;">YETKİLİ GİRİŞİ</p>
    {% if err %}<p style="color:#f00;text-shadow:0 0 10px #f00;font-weight:bold;">{{ err }}</p>{% endif %}
    <form method="POST"><input type="password" name="master_key" placeholder="MASTER KEY" required style="padding:15px;background:#000;border:1px solid #00f3ff;color:#00f3ff;width:100%;margin-bottom:20px;box-sizing:border-box;text-align:center;border-radius:5px;outline:none;"><br>
    <button type="submit" style="padding:15px;background:transparent;border:2px solid #ff00ea;color:#ff00ea;width:100%;cursor:pointer;font-weight:bold;border-radius:5px;letter-spacing:2px;box-shadow:0 0 15px rgba(255,0,234,0.3);">SİSTEME BAĞLAN</button></form>
    </div></body>
    """, err=err)

@app.route('/logout')
def logout():
    session.pop('logged_in', None); return redirect(url_for('login'))

def format_time_left(exp_str):
    if not exp_str: return "SINIRSIZ"
    try:
        delta = datetime.strptime(exp_str, "%Y-%m-%d %H:%M:%S") - datetime.now()
        if delta.total_seconds() <= 0: return "SÜRESİ DOLDU"
        d = delta.days; rem = delta.seconds
        h = rem // 3600; m = (rem % 3600) // 60; s = rem % 60
        res = []
        if d > 0: res.append(f"{d}g")
        if h > 0: res.append(f"{h}sa")
        res.append(f"{m}dk"); res.append(f"{s}sn")
        return " ".join(res)
    except: return "HATA"

@app.route('/')
def panel():
    global DB
    if not session.get('logged_in'): return redirect(url_for('login'))
    
    async def fetch_keys():
        return await DB.prepare("SELECT * FROM keys WHERE is_deleted=0 ORDER BY id DESC").all()
    keys_res = asyncio.run(fetch_keys())
    keys = keys_res.results
    
    thresh = (datetime.now() - timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M:%S")
    async def fetch_count():
        res = await DB.prepare("SELECT COUNT(*) as c FROM online_logs WHERE last_seen > ?").bind(thresh).first()
        return res['c']
    o_count = asyncio.run(fetch_count())
    
    async def fetch_users():
        return await DB.prepare("SELECT * FROM online_logs WHERE last_seen > ?").bind(thresh).all()
    o_users_res = asyncio.run(fetch_users())
    o_users = o_users_res.results
    
    active_players = {}
    for u in o_users: active_players[u['key_value']] = active_players.get(u['key_value'], 0) + 1

    return render_template_string("""
    <!DOCTYPE html><html><head><meta charset="UTF-8"><title>NYXORIS PANEL</title>
    <style>
        body { background:#05070a; color:#e0e0e0; font-family:monospace; margin:0; padding:15px; }
        .header { display:flex; justify-content:space-between; border-bottom:2px solid #00f3ff; padding-bottom:15px; margin-bottom:30px; }
        h1 { color:#fff; text-shadow:0 0 10px #00f3ff; margin:0; }
        .btn-out { color:#ff003c; border:1px solid #ff003c; padding:8px 15px; text-decoration:none; border-radius:5px; }
        .stats { display:flex; gap:15px; margin-bottom:20px; }
        .stat-box { background:#111; border:1px solid #00f3ff; border-radius:8px; padding:15px; flex:1; text-align:center; }
        .stat-val { font-size:28px; color:#00ffaa; font-weight:bold; }
        .grid { display:grid; grid-template-columns:1fr 1fr; gap:15px; margin-bottom:20px; }
        .panel-box { background:#111; border-top:3px solid #ff00ea; border-radius:8px; padding:15px; }
        input { width:100%; padding:12px; margin-bottom:10px; background:#000; border:1px solid #555; color:#00f3ff; border-radius:5px; box-sizing:border-box; }
        button { width:100%; padding:12px; background:transparent; border:2px solid #00f3ff; color:#00f3ff; font-weight:bold; border-radius:5px; cursor:pointer; }
        table { width:100%; border-collapse:collapse; background:#111; font-size:12px; }
        th { background:#000; color:#00f3ff; padding:12px; text-align:left; }
        td { padding:12px; border-bottom:1px solid #222; }
        .key-badge { border:1px solid #00ffaa; color:#00ffaa; padding:4px 8px; border-radius:4px; font-weight:bold; }
        .time-badge { color:#ff00ea; font-weight:bold; }
        .hwid-list { font-size:10px; color:#aaa; max-width:120px; word-break:break-all; }
    </style>
    <script>function copyText(t){navigator.clipboard.writeText(t);event.target.innerText="✅";setTimeout(()=>event.target.innerText="📋",1000);}</script>
    </head><body>
        <div class="header"><h1>NYXORIS OFFICIAL</h1><a href="/logout" class="btn-out">ÇIKIŞ</a></div>
        <div class="stats">
            <div class="stat-box"><h3>CANLI</h3><div class="stat-val">{{ o_count }}</div></div>
            <div class="stat-box" style="border-color:#ff00ea;"><h3>TOPLAM KEY</h3><div class="stat-val" style="color:#ff00ea;">{{ keys|length }}</div></div>
        </div>
        <div class="grid">
            <div class="panel-box"><h2>KEY OLUŞTUR</h2>
                <form method="POST" action="/create">
                    <input type="text" name="key_name" placeholder="NYXORIS-VIP" required style="border-color:#ff00ea;color:#ff00ea;">
                    <div style="display:flex;gap:8px;margin-bottom:10px;">
                        <input type="number" name="days" value="30" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" placeholder="CİHAZ" required>
                    </div>
                    <button type="submit" class="btn-pink" style="border-color:#ff00ea;color:#ff00ea;">OLUŞTUR</button>
                </form>
            </div>
            <div class="panel-box" style="border-top-color:#00f3ff;"><h2>OTOMATİK ÜRET</h2>
                <form method="POST" action="/bulk">
                    <input type="text" name="prefix" value="NYXORIS" required>
                    <div style="display:flex;gap:8px;margin-bottom:10px;">
                        <input type="number" name="count" value="10" placeholder="ADET" required>
                        <input type="number" name="days" value="30" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" placeholder="LİMİT" required>
                    </div>
                    <button type="submit">ÜRET</button>
                </form>
            </div>
        </div>
        <table>
            <tr><th>KEY</th><th>DURUM</th><th>KULLANIM</th><th>HWID</th><th>KALAN SÜRE</th><th>İŞLEM</th></tr>
            {% for k in keys %}
            {% set online_now = active_players.get(k.key_value, 0) %}
            {% set dev_count = k.hwid.split(',')|length if k.hwid else 0 %}
            {% set time_str = format_time_left(k.expires_at) %}
            <tr>
                <td><span class="key-badge">{{ k.key_value }}</span><button style="background:none;border:none;color:#fff;cursor:pointer;" onclick="copyText('{{ k.key_value }}')">📋</button></td>
                <td><span style="color:{{ '#00ffaa' if k.is_active==1 else '#ff003c' }};">{{ '● AKTİF' if k.is_active==1 else '○ PASİF' }}</span></td>
                <td><span style="color:#00f3ff;font-weight:bold;">{{ online_now }}</span> <span style="color:#888;font-size:10px;">kişi</span><br><span style="color:#888;font-size:10px;">{{ dev_count }}/{{ k.max_devices }} Cihaz</span></td>
                <td><div class="hwid-list">{% if k.hwid %}{% for h in k.hwid.split(',') %}- {{ h }}<br>{% endfor %}{% else %}-{% endif %}</div></td>
                <td><span class="time-badge" style="color:{{ '#00ffaa' if time_str != 'SÜRESİ DOLDU' and time_str != 'SINIRSIZ' else '#ff003c' }};">{{ time_str }}</span></td>
                <td><a href="/toggle/{{ k.id }}" style="color:#00f3ff;text-decoration:none;margin-right:5px;">AÇ/KAPA</a><a href="/del/{{ k.id }}" style="color:#ff003c;text-decoration:none;">SİL</a></td>
            </tr>
            {% endfor %}
        </table>
    </body></html>
    """, keys=keys, o_count=o_count, format_time_left=format_time_left, active_players=active_players)

@app.route('/create', methods=['POST'])
def create():
    global DB
    if not session.get('logged_in'): return redirect(url_for('login'))
    k_name = request.form.get('key_name', '').strip().upper()
    if k_name:
        exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
        asyncio.run(DB.prepare("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)").bind(k_name, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S")).run())
    return redirect(url_for('panel'))

@app.route('/bulk', methods=['POST'])
def bulk():
    global DB
    if not session.get('logged_in'): return redirect(url_for('login'))
    p = request.form.get('prefix', 'NYXORIS').strip().upper()
    cnt = int(request.form.get('count', 10))
    exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
    for _ in range(cnt):
        n_key = f"{p}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=12))}"
        asyncio.run(DB.prepare("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)").bind(n_key, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S")).run())
    return redirect(url_for('panel'))

@app.route('/del/<int:key_id>')
def del_key(key_id):
    global DB
    if session.get('logged_in'):
        asyncio.run(DB.prepare("UPDATE keys SET is_deleted=1 WHERE id=?").bind(key_id).run())
    return redirect(url_for('panel'))

@app.route('/toggle/<int:key_id>')
def toggle_key(key_id):
    global DB
    if session.get('logged_in'):
        async def get_active():
            return await DB.prepare("SELECT is_active FROM keys WHERE id=?").bind(key_id).first()
        row = asyncio.run(get_active())
        if row: 
            new_val = 0 if row['is_active'] == 1 else 1
            asyncio.run(DB.prepare("UPDATE keys SET is_active=? WHERE id=?").bind(new_val, key_id).run())
    return redirect(url_for('panel'))

class Default(WorkerEntrypoint):
    async def fetch(self, request):
        global DB
        DB = self.env.DB
        return await wsgi.fetch(app, request, self.env)

Default = wsgi.entrypoint(app)