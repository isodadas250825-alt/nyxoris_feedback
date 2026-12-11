import asyncio, sqlite3, os, random, string
from datetime import datetime, timedelta
from flask import Flask, request, render_template_string, redirect, url_for, session, Response

try:
    from tg_sqlite_sync import TelegramSQLiteSync
    TG_SYNC_AVAILABLE = True
except ImportError:
    TG_SYNC_AVAILABLE = False

app = Flask(__name__)
app.secret_key = "NYXORIS_OFFICIAL_ULTRA_SECRET"
DB_PATH = "keys.db"
MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7"

TG_BOT_TOKEN = "9080479191:AAGpmR4JmUklxoCfRKDC9pLHx8n5kVfUaIg"
TG_CHANNEL_ID = -1006015680006

sync = None
if TG_SYNC_AVAILABLE and TG_BOT_TOKEN != "":
    try:
        sync = TelegramSQLiteSync(bot_token=TG_BOT_TOKEN, channel_id=TG_CHANNEL_ID, db_path=DB_PATH)
    except Exception as e:
        print(f"TG Sync init error: {e}")

def init_db():
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute('CREATE TABLE IF NOT EXISTS keys (id INTEGER PRIMARY KEY AUTOINCREMENT, key_value TEXT UNIQUE, hwid TEXT, max_devices INTEGER DEFAULT 1, created_at TEXT, expires_at TEXT, is_active INTEGER DEFAULT 1)')
    c.execute('CREATE TABLE IF NOT EXISTS online_logs (id INTEGER PRIMARY KEY AUTOINCREMENT, key_value TEXT, hwid TEXT, last_seen TEXT)')
    conn.commit(); conn.close()
init_db()

if sync:
    try: asyncio.run(sync.restore())
    except Exception as e: print(f"Restore error: {e}")

def trigger_backup():
    if sync:
        try: asyncio.run(sync.schedule_sync())
        except Exception as e: print(f"Backup error: {e}")

@app.route('/api/verify', methods=['POST'])
def verify():
    u_key = request.form.get('user_key', '').strip()
    hwid = request.form.get('hwid', '').strip()
    if not u_key or not hwid: return Response("INVALID", mimetype='text/plain')
    
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT * FROM keys WHERE key_value=?", (u_key,)); row = c.fetchone()
    if not row: conn.close(); return Response("INVALID", mimetype='text/plain')
    
    k_id, k_val, saved_hwid, max_dev, c_at, exp, active = row
    if active == 0: conn.close(); return Response("INVALID", mimetype='text/plain')
    if exp and datetime.now() > datetime.strptime(exp, "%Y-%m-%d %H:%M:%S"): 
        conn.close(); return Response("EXPIRED", mimetype='text/plain')
    
    if saved_hwid:
        h_list = saved_hwid.split(",")
        if hwid not in h_list:
            if len(h_list) >= max_dev: conn.close(); return Response("LIMIT_FULL", mimetype='text/plain')
            c.execute("UPDATE keys SET hwid=? WHERE id=?", (saved_hwid + "," + hwid, k_id))
    else: c.execute("UPDATE keys SET hwid=? WHERE id=?", (hwid, k_id))
        
    c.execute("DELETE FROM online_logs WHERE key_value=?", (u_key,))
    c.execute("INSERT INTO online_logs (key_value, hwid, last_seen) VALUES (?, ?, ?)", (u_key, hwid, datetime.now().strftime("%Y-%m-%d %H:%M:%S")))
    conn.commit(); conn.close()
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
    <div style="border:2px solid #00f3ff;padding:40px;border-radius:10px;text-align:center;box-shadow:0 0 20px #00f3ff;width:300px;">
    <h2 style="color:#fff;text-shadow:0 0 10px #00f3ff;">NYXORIS OFFICIAL</h2>
    {% if err %}<p style="color:#f00;">{{ err }}</p>{% endif %}
    <form method="POST"><input type="password" name="master_key" placeholder="MASTER KEY" required style="padding:10px;background:#000;border:1px solid #00f3ff;color:#00f3ff;width:100%;margin-bottom:15px;box-sizing:border-box;"><br>
    <button type="submit" style="padding:10px;background:transparent;border:2px solid #ff00ea;color:#ff00ea;width:100%;cursor:pointer;font-weight:bold;">BAĞLAN</button></form>
    </div></body>
    """, err=err)

@app.route('/logout')
def logout():
    session.pop('logged_in', None); return redirect(url_for('login'))

def format_time_left(exp_str):
    if not exp_str: return "SINIRSIZ"
    try:
        delta = datetime.strptime(exp_str, "%Y-%m-%d %H:%M:%S") - datetime.now()
        if delta.total_seconds() <= 0: return "BİTTİ"
        d, rem = delta.days, delta.seconds
        h, m, s = rem // 3600, (rem % 3600) // 60, rem % 60
        res = []
        if d > 0: res.append(f"{d}g")
        if h > 0: res.append(f"{h}sa")
        res.append(f"{m}dk")
        res.append(f"{s}sn")
        return " ".join(res)
    except: return "HATA"

@app.route('/')
def panel():
    if not session.get('logged_in'): return redirect(url_for('login'))
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT * FROM keys ORDER BY id DESC"); keys = c.fetchall()
    thresh = (datetime.now() - timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M:%S")
    c.execute("SELECT COUNT(*) FROM online_logs WHERE last_seen > ?", (thresh,)); o_count = c.fetchone()[0]
    c.execute("SELECT * FROM online_logs WHERE last_seen > ?", (thresh,)); o_users = c.fetchall()
    conn.close()

    active_players = {}
    for u in o_users:
        active_players[u[1]] = active_players.get(u[1], 0) + 1

    return render_template_string("""
    <!DOCTYPE html><html><head><meta charset="UTF-8"><title>NYXORIS PANEL</title>
    <style>
        body { background:#05070a; color:#e0e0e0; font-family:monospace; padding:10px; margin:0; }
        .h { display:flex; justify-content:space-between; border-bottom:2px solid #00f3ff; padding-bottom:10px; margin-bottom:15px; }
        h1 { color:#fff; text-shadow:0 0 10px #00f3ff; margin:0; font-size:20px; }
        .o { color:#ff003c; border:1px solid #ff003c; padding:5px 10px; text-decoration:none; border-radius:5px; font-size:12px; }
        .s { display:flex; gap:10px; margin-bottom:15px; }
        .sb { background:#111; border:1px solid #00f3ff; padding:10px; flex:1; text-align:center; border-radius:5px; }
        .sv { font-size:24px; color:#00ffaa; font-weight:bold; }
        .g { display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:15px; }
        .p { background:#111; border-top:3px solid #ff00ea; padding:10px; border-radius:5px; }
        .p h2 { margin:0 0 10px 0; font-size:14px; color:#fff; }
        input { width:100%; padding:10px; margin-bottom:10px; background:#000; border:1px solid #555; color:#00f3ff; border-radius:5px; box-sizing:border-box; }
        button { width:100%; padding:10px; background:transparent; border:2px solid #00f3ff; color:#00f3ff; font-weight:bold; border-radius:5px; cursor:pointer; }
        .bp { border-color:#ff00ea; color:#ff00ea; }
        table { width:100%; border-collapse:collapse; background:#111; font-size:12px; }
        th { background:#000; color:#00f3ff; padding:10px; text-align:left; border-bottom:1px solid #333; }
        td { padding:10px; border-bottom:1px solid #222; }
        .kb { border:1px solid #00ffaa; color:#00ffaa; padding:3px 6px; border-radius:3px; font-weight:bold; }
        .on { color:#00ffaa; font-weight:bold; } .off { color:#ff003c; font-weight:bold; }
        .btn { padding:4px 8px; font-size:11px; border-radius:3px; text-decoration:none; display:inline-block; margin-right:3px; }
        .bdel { border:1px solid #ff003c; color:#ff003c; } .btog { border:1px solid #00f3ff; color:#00f3ff; }
        .time { color:#ff00ea; font-weight:bold; font-size:11px; }
        .hw { font-size:10px; color:#888; max-width:120px; word-break:break-all; }
    </style>
    <script>function cp(t){navigator.clipboard.writeText(t);event.target.innerText="✅";setTimeout(()=>event.target.innerText="📋",1000);}</script>
    </head><body>
        <div class="h"><h1>NYXORIS OFFICIAL</h1><a href="/logout" class="o">ÇIKIŞ</a></div>
        <div class="s">
            <div class="sb"><div style="color:#666;font-size:12px;">ONLİNE</div><div class="sv">{{ o_count }}</div></div>
            <div class="sb" style="border-color:#ff00ea;"><div style="color:#666;font-size:12px;">TOPLAM KEY</div><div class="sv" style="color:#ff00ea;">{{ keys|length }}</div></div>
        </div>
        <div class="g">
            <div class="p"><h2>MANUEL KEY</h2>
                <form method="POST" action="/create">
                    <input type="text" name="key_name" placeholder="NYXORIS-VIP" required style="border-color:#ff00ea;color:#ff00ea;">
                    <div style="display:flex;gap:5px;margin-bottom:10px;">
                        <input type="number" name="days" value="30" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" placeholder="CİHAZ" required>
                    </div>
                    <button type="submit" class="bp">OLUŞTUR</button>
                </form>
            </div>
            <div class="p" style="border-top-color:#00f3ff;"><h2>OTOMATİK ÜRET</h2>
                <form method="POST" action="/bulk">
                    <input type="text" name="prefix" value="NYXORIS" required>
                    <div style="display:flex;gap:5px;margin-bottom:10px;">
                        <input type="number" name="count" value="10" placeholder="ADET" required>
                        <input type="number" name="days" value="30" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" placeholder="LİMİT" required>
                    </div>
                    <button type="submit">ÜRET</button>
                </form>
            </div>
        </div>
        <table>
            <tr><th>KEY</th><th>DURUM</th><th>KULLANIM</th><th>HWID'LER</th><th>KALAN SÜRE</th><th>İŞLEM</th></tr>
            {% for k in keys %}
            {% set kv = k[1] %}
            {% set online = active_players.get(kv, 0) %}
            {% set devs = k[2].split(',')|length if k[2] else 0 %}
            {% set t = format_time_left(k[5]) %}
            <tr>
                <td><span class="kb">{{ k[1] }}</span><button style="background:none;border:none;color:#fff;cursor:pointer;" onclick="cp('{{ k[1] }}')">📋</button></td>
                <td><span class="{{ 'on' if k[6] == 1 else 'off' }}">{{ '● AKTİF' if k[6] == 1 else '○ PASİF' }}</span></td>
                <td><span style="color:#00f3ff;font-weight:bold;font-size:14px;">{{ online }}</span> <span style="color:#666;font-size:10px;">kişi</span><br><span style="color:#888;font-size:10px;">{{ devs }}/{{ k[3] }} Cihaz</span></td>
                <td><div class="hw">{% if k[2] %}{% for h in k[2].split(',') %}- {{ h }}<br>{% endfor %}{% else %}-{% endif %}</div></td>
                <td><span class="time">{{ t }}</span></td>
                <td><a href="/toggle/{{ k[0] }}" class="btn btog">AÇ/KAPA</a><a href="/del/{{ k[0] }}" class="btn bdel">SİL</a></td>
            </tr>
            {% endfor %}
        </table>
    </body></html>
    """, keys=keys, o_count=o_count, format_time_left=format_time_left, active_players=active_players)

@app.route('/create', methods=['POST'])
def create():
    if not session.get('logged_in'): return redirect(url_for('login'))
    k_name = request.form.get('key_name', '').strip().upper()
    if k_name:
        exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        try: c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (k_name, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit(); trigger_backup()
        except: pass
        conn.close()
    return redirect(url_for('panel'))

@app.route('/bulk', methods=['POST'])
def bulk():
    if not session.get('logged_in'): return redirect(url_for('login'))
    p, cnt, exp = request.form.get('prefix', 'NYXORIS').strip().upper(), int(request.form.get('count', 10)), (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    for _ in range(cnt):
        n_key = f"{p}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=12))}"
        try: c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (n_key, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit()
        except: pass
    trigger_backup(); conn.close()
    return redirect(url_for('panel'))

@app.route('/del/<int:key_id>')
def del_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); conn.execute("DELETE FROM keys WHERE id=?", (key_id,)); conn.commit(); conn.close(); trigger_backup()
    return redirect(url_for('panel'))

@app.route('/toggle/<int:key_id>')
def toggle_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        c.execute("SELECT is_active FROM keys WHERE id=?", (key_id,)); row = c.fetchone()
        if row: c.execute("UPDATE keys SET is_active=? WHERE id=?", (0 if row[0] == 1 else 1, key_id)); conn.commit()
        conn.close(); trigger_backup()
    return redirect(url_for('panel'))

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=int(os.environ.get('PORT', 5000)))