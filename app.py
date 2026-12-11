import asyncio, sqlite3, os, random, string
from datetime import datetime, timedelta
from flask import Flask, request, render_template_string, redirect, url_for, session, Response

# Telegram Yedekleme Kütüphanesi
try:
    from tg_sqlite_sync import TelegramSQLiteSync
    TG_SYNC_AVAILABLE = True
except ImportError:
    TG_SYNC_AVAILABLE = False

app = Flask(__name__)
app.secret_key = "NYXORIS_OFFICIAL_ULTRA_SECRET"
DB_PATH = "keys.db"
MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7"

# ============================================================
# TELEGRAM YEDEKLEME AYARLARI
# ============================================================
TG_BOT_TOKEN = "9080479191:AAGpmR4JmUklxoCfRKDC9pLHx8n5kVfUaIg"
TG_CHANNEL_ID = -1006015680006

sync = None
if TG_SYNC_AVAILABLE and TG_BOT_TOKEN != "":
    try:
        sync = TelegramSQLiteSync(bot_token=TG_BOT_TOKEN, channel_id=TG_CHANNEL_ID, db_path=DB_PATH)
    except Exception as e:
        print(f"TG Sync init error: {e}")

# ============================================================
# VERİTABANI KURULUMU (SİLMEZLİK İÇİN GÜNCELLENDİ)
# ============================================================
def init_db():
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    # is_deleted sütunu eklendi. Silme işlemi artık fiziksel değil, sadece işaretleme olacak.
    c.execute('''CREATE TABLE IF NOT EXISTS keys (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_value TEXT UNIQUE,
        hwid TEXT,
        max_devices INTEGER DEFAULT 1,
        created_at TEXT,
        expires_at TEXT,
        is_active INTEGER DEFAULT 1,
        is_deleted INTEGER DEFAULT 0 
    )''')
    c.execute('''CREATE TABLE IF NOT EXISTS online_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_value TEXT,
        hwid TEXT,
        last_seen TEXT
    )''')
    conn.commit(); conn.close()
init_db()

if sync:
    try: asyncio.run(sync.restore())
    except Exception as e: print(f"Restore error: {e}")

def trigger_backup():
    if sync:
        try: asyncio.run(sync.schedule_sync())
        except Exception as e: print(f"Backup error: {e}")

# ============================================================
# API (LUA İÇİN)
# ============================================================
@app.route('/api/verify', methods=['POST'])
def verify():
    u_key = request.form.get('user_key', '').strip()
    hwid = request.form.get('hwid', '').strip()
    if not u_key or not hwid: return Response("INVALID", mimetype='text/plain')
    
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    # Sadece silinmemiş (is_deleted = 0) key'leri kontrol et
    c.execute("SELECT * FROM keys WHERE key_value=? AND is_deleted=0", (u_key,)); row = c.fetchone()
    
    if not row: conn.close(); return Response("INVALID", mimetype='text/plain')
    
    k_id, k_val, saved_hwid, max_dev, c_at, exp, active, is_deleted = row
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

# ============================================================
# GİRİŞ EKRANI (Tasarım Aynı)
# ============================================================
@app.route('/login', methods=['GET', 'POST'])
def login():
    err = None
    if request.method == 'POST':
        if request.form.get('master_key', '').strip() == MASTER_KEY:
            session['logged_in'] = True; return redirect(url_for('panel'))
        err = "HATALI MASTER KEY!"
    return render_template_string("""
    <body style="background:#05070a;color:#0f0;font-family:monospace;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;background-image:radial-gradient(circle at center, rgba(0,243,255,0.1) 0%, transparent 60%);">
    <div style="border:2px solid #00f3ff;padding:40px;border-radius:15px;text-align:center;box-shadow:0 0 30px #00f3ff, inset 0 0 20px #00f3ff;width:350px;animation:pulse 2s infinite alternate;">
    <style>@keyframes pulse { from { box-shadow:0 0 20px #00f3ff; } to { box-shadow:0 0 40px #00f3ff, inset 0 0 30px #00f3ff; } }</style>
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

# ============================================================
# SÜRE FORMATLAYICI (GÜN SAAT DK SN)
# ============================================================
def format_time_left(exp_str):
    if not exp_str: return "SINIRSIZ"
    try:
        delta = datetime.strptime(exp_str, "%Y-%m-%d %H:%M:%S") - datetime.now()
        if delta.total_seconds() <= 0: return "SÜRESİ DOLDU"
        
        d = delta.days
        rem = delta.seconds
        h = rem // 3600
        m = (rem % 3600) // 60
        s = rem % 60
        
        res = []
        if d > 0: res.append(f"{d}g")
        if h > 0: res.append(f"{h}sa")
        res.append(f"{m}dk")
        res.append(f"{s}sn")
        return " ".join(res)
    except: return "HATA"

# ============================================================
# PANEL (Tasarım Aynı, Detaylar Süper)
# ============================================================
@app.route('/')
def panel():
    if not session.get('logged_in'): return redirect(url_for('login'))
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    # Sadece silinmemiş key'leri listele
    c.execute("SELECT * FROM keys WHERE is_deleted=0 ORDER BY id DESC"); keys = c.fetchall()
    thresh = (datetime.now() - timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M:%S")
    c.execute("SELECT COUNT(*) FROM online_logs WHERE last_seen > ?", (thresh,)); o_count = c.fetchone()[0]
    c.execute("SELECT * FROM online_logs WHERE last_seen > ?", (thresh,)); o_users = c.fetchall()
    conn.close()

    active_players = {}
    for u in o_users:
        active_players[u[1]] = active_players.get(u[1], 0) + 1

    return render_template_string("""
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="UTF-8">
        <title>NYXORIS OFFICIAL PANEL</title>
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@700;900&family=Share+Tech+Mono&display=swap');
            body { background-color: #05070a; color: #e0e0e0; font-family: 'Share Tech Mono', monospace; margin: 0; padding: 15px; background-image: linear-gradient(rgba(0, 243, 255, 0.03) 1px, transparent 1px), linear-gradient(90deg, rgba(0, 243, 255, 0.03) 1px, transparent 1px); background-size: 30px 30px; animation: bgPan 20s linear infinite; }
            @keyframes bgPan { from { background-position: 0 0; } to { background-position: 30px 30px; } }
            .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #00f3ff; padding-bottom: 15px; margin-bottom: 30px; }
            h1 { font-family: 'Orbitron', sans-serif; color: #fff; text-shadow: 0 0 10px #00f3ff, 0 0 20px #00f3ff; margin: 0; letter-spacing: 2px; font-size: 22px; animation: glowText 3s infinite alternate; }
            @keyframes glowText { from { text-shadow: 0 0 10px #00f3ff; } to { text-shadow: 0 0 20px #00f3ff, 0 0 30px #00f3ff; } }
            .btn-out { color: #ff003c; border: 1px solid #ff003c; padding: 8px 15px; text-decoration: none; border-radius: 5px; font-weight: bold; transition: 0.3s; }
            .btn-out:hover { background: rgba(255,0,60,0.2); box-shadow: 0 0 15px #ff003c; }
            .stats { display: flex; gap: 15px; margin-bottom: 20px; }
            .stat-box { background: rgba(10, 15, 25, 0.8); border: 1px solid #00f3ff; border-radius: 8px; padding: 15px; flex: 1; text-align: center; box-shadow: inset 0 0 15px rgba(0, 243, 255, 0.1); transition: 0.3s; }
            .stat-box:hover { transform: translateY(-3px); box-shadow: 0 0 20px rgba(0, 243, 255, 0.3); }
            .stat-box h3 { margin: 0 0 10px 0; color: #666; font-size: 12px; text-transform: uppercase; letter-spacing: 1px; }
            .stat-val { font-family: 'Orbitron', sans-serif; font-size: 28px; color: #00ffaa; text-shadow: 0 0 15px #00ffaa; }
            .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 20px; }
            .panel-box { background: rgba(10, 15, 25, 0.9); border: 1px solid #333; border-top: 3px solid #ff00ea; border-radius: 8px; padding: 15px; }
            .panel-box h2 { margin-top: 0; color: #fff; font-size: 14px; border-bottom: 1px solid #333; padding-bottom: 10px; font-family: 'Orbitron', sans-serif; }
            input { width: 100%; padding: 12px; margin-bottom: 10px; background: #000; border: 1px solid #555; color: #00f3ff; border-radius: 5px; box-sizing: border-box; font-family: 'Share Tech Mono'; font-size: 14px; }
            input:focus { outline: none; border-color: #00f3ff; box-shadow: 0 0 10px rgba(0, 243, 255, 0.3); }
            .flex-inputs { display: flex; gap: 8px; }
            button { width: 100%; padding: 12px; background: transparent; border: 2px solid #00f3ff; color: #00f3ff; font-family: 'Orbitron', sans-serif; font-weight: bold; border-radius: 5px; cursor: pointer; transition: 0.3s; }
            button:hover { background: rgba(0, 243, 255, 0.1); box-shadow: 0 0 15px rgba(0, 243, 255, 0.3); transform: scale(1.02); }
            .btn-pink { border-color: #ff00ea; color: #ff00ea; }
            .btn-pink:hover { background: rgba(255, 0, 234, 0.1); box-shadow: 0 0 15px rgba(255, 0, 234, 0.3); }
            table { width: 100%; border-collapse: collapse; background: rgba(10, 15, 25, 0.9); border-radius: 8px; overflow: hidden; margin-bottom: 20px; font-size: 12px; }
            th { background: #000; color: #00f3ff; text-align: left; padding: 12px; font-weight: normal; border-bottom: 2px solid #333; }
            td { padding: 12px; border-bottom: 1px solid #222; vertical-align: middle; transition: 0.2s; }
            tr:hover td { background: rgba(0, 243, 255, 0.05); }
            .key-badge { background: #000; border: 1px solid #00ffaa; color: #00ffaa; padding: 4px 8px; border-radius: 4px; font-weight: bold; display: inline-block; font-size: 11px; }
            .status-on { color: #00ffaa; font-weight: bold; text-shadow: 0 0 5px #00ffaa; }
            .status-off { color: #ff003c; font-weight: bold; text-shadow: 0 0 5px #ff003c; }
            .btn-action { padding: 5px 10px; font-size: 11px; border-radius: 3px; text-decoration: none; display: inline-block; margin-right: 5px; transition: 0.2s; }
            .btn-del { border: 1px solid #ff003c; color: #ff003c; }
            .btn-del:hover { background: rgba(255,0,60,0.2); }
            .btn-tog { border: 1px solid #00f3ff; color: #00f3ff; }
            .btn-tog:hover { background: rgba(0,243,255,0.2); }
            .copy-btn { background: none; border: none; color: #fff; cursor: pointer; font-size: 14px; transition: 0.3s; }
            .copy-btn:hover { color: #00ffaa; }
            
            /* YENİ EKLENEN DETAYLAR */
            .hwid-list { font-size: 10px; color: #aaa; max-width: 120px; word-break: break-all; line-height: 1.2; }
            .time-badge { color: #ff00ea; font-weight: bold; font-family: 'Orbitron'; font-size: 13px; text-shadow: 0 0 5px #ff00ea; white-space: nowrap; }
            .usage-info { font-size: 13px; color: #00f3ff; font-weight: bold; }
        </style>
        <script>
            function copyText(txt) {
                navigator.clipboard.writeText(txt);
                event.target.innerText = "✅";
                setTimeout(() => event.target.innerText = "📋", 1000);
            }
        </script>
    </head>
    <body>
        <div class="header">
            <h1>NYXORIS OFFICIAL</h1>
            <a href="/logout" class="btn-out">ÇIKIŞ</a>
        </div>
        
        <div class="stats">
            <div class="stat-box">
                <h3>CANLI BAĞLANTI</h3>
                <div class="stat-val">{{ o_count }}</div>
            </div>
            <div class="stat-box" style="border-color: #ff00ea;">
                <h3>TOPLAM KEY</h3>
                <div class="stat-val" style="color: #ff00ea; text-shadow: 0 0 15px #ff00ea;">{{ keys|length }}</div>
            </div>
        </div>
        
        <div class="grid">
            <div class="panel-box">
                <h2>MANUEL KEY OLUŞTUR</h2>
                <form method="POST" action="/create">
                    <input type="text" name="key_name" placeholder="ÖRN: NYXORIS-VIP" required style="border-color: #ff00ea; color: #ff00ea;">
                    <div class="flex-inputs">
                        <input type="number" name="days" value="30" min="1" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" min="1" placeholder="CİHAZ LİMİTİ" required>
                    </div>
                    <button type="submit" class="btn-pink">KEY OLUŞTUR</button>
                </form>
            </div>
            
            <div class="panel-box" style="border-top-color: #00f3ff;">
                <h2>OTOMATİK TOPLU ÜRET</h2>
                <form method="POST" action="/bulk">
                    <input type="text" name="prefix" value="NYXORIS" required>
                    <div class="flex-inputs">
                        <input type="number" name="count" value="10" min="1" max="100" placeholder="ADET" required>
                        <input type="number" name="days" value="30" min="1" placeholder="GÜN" required>
                        <input type="number" name="max_devices" value="1" min="1" placeholder="LİMİT" required>
                    </div>
                    <button type="submit">TOPLU ÜRET</button>
                </form>
            </div>
        </div>

        <h2 style="font-family: 'Orbitron'; color: #fff; margin-bottom: 10px; border-bottom: 2px solid #333; padding-bottom: 10px; font-size:14px;">KEY HAVUZU</h2>
        <table>
            <tr>
                <th>KEY</th>
                <th>DURUM</th>
                <th>KULLANIM</th>
                <th>HWID'LER</th>
                <th>KALAN SÜRE</th>
                <th>İŞLEM</th>
            </tr>
            {% for k in keys %}
            {% set key_val = k[1] %}
            {% set online_now = active_players.get(key_val, 0) %}
            {% set dev_count = k[2].split(',')|length if k[2] else 0 %}
            {% set time_str = format_time_left(k[5]) %}
            <tr>
                <td>
                    <span class="key-badge">{{ k[1] }}</span>
                    <button class="copy-btn" onclick="copyText('{{ k[1] }}')" title="Kopyala">📋</button>
                </td>
                <td><span class="{{ 'status-on' if k[6] == 1 else 'status-off' }}">{{ '● AKTİF' if k[6] == 1 else '○ PASİF' }}</span></td>
                <td>
                    <div class="usage-info">{{ online_now }} / {{ k[3] }} Kişi</div>
                    <div style="font-size:10px; color:#888;">{{ dev_count }} Cihaz Bağlı</div>
                </td>
                <td>
                    <div class="hwid-list">
                        {% if k[2] %}
                            {% for h in k[2].split(',') %}- {{ h }}<br>{% endfor %}
                        {% else %}
                            -
                        {% endif %}
                    </div>
                </td>
                <td>
                    <span class="time-badge" style="color: {{ '#00ffaa' if time_str != 'SÜRESİ DOLDU' and time_str != 'SINIRSIZ' else '#ff003c' }};">
                        {{ time_str }}
                    </span>
                </td>
                <td>
                    <a href="/toggle/{{ k[0] }}" class="btn-action btn-tog">AÇ/KAPA</a>
                    <a href="/del/{{ k[0] }}" class="btn-action btn-del">SİL</a>
                </td>
            </tr>
            {% endfor %}
        </table>
    </body>
    </html>
    """, keys=keys, o_count=o_count, o_users=o_users, format_time_left=format_time_left, active_players=active_players)

# ============================================================
# İŞLEMLER (SİLMEZ İŞARETLİ)
# ============================================================
@app.route('/create', methods=['POST'])
def create():
    if not session.get('logged_in'): return redirect(url_for('login'))
    k_name = request.form.get('key_name', '').strip().upper()
    if k_name:
        exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        try: 
            c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (k_name, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit()
            trigger_backup()
        except: pass
        conn.close()
    return redirect(url_for('panel'))

@app.route('/bulk', methods=['POST'])
def bulk():
    if not session.get('logged_in'): return redirect(url_for('login'))
    p = request.form.get('prefix', 'NYXORIS').strip().upper()
    cnt = int(request.form.get('count', 10))
    exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    for _ in range(cnt):
        n_key = f"{p}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=12))}"
        try: 
            c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (n_key, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit()
        except: pass
    trigger_backup()
    conn.close(); return redirect(url_for('panel'))

@app.route('/del/<int:key_id>')
def del_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        # Veritabanından tamamen silmek yerine is_deleted=1 yaparak sakla
        c.execute("UPDATE keys SET is_deleted=1 WHERE id=?", (key_id,))
        conn.commit()
        conn.close()
        trigger_backup()
    return redirect(url_for('panel'))

@app.route('/toggle/<int:key_id>')
def toggle_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        c.execute("SELECT is_active FROM keys WHERE id=?", (key_id,))
        row = c.fetchone()
        if row: 
            c.execute("UPDATE keys SET is_active=? WHERE id=?", (0 if row[0] == 1 else 1, key_id))
            conn.commit()
        conn.close()
        trigger_backup()
    return redirect(url_for('panel'))

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=int(os.environ.get('PORT', 5000)))