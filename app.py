from flask import Flask, request, jsonify, render_template_string, redirect, url_for, session
import sqlite3, os, random, string
from datetime import datetime, timedelta

app = Flask(__name__)
app.secret_key = "NYXORIS_GIZLI_ANAHTAR"
DB_PATH = "keys.db"
MASTER_KEY = "NYXORIS-HEXJ6EVKT-JRDBRE57-JRÇJYRFYU-JURFJİ69-KYEHJUTFJ-JTSVKLL7"

def init_db():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute('CREATE TABLE IF NOT EXISTS keys (id INTEGER PRIMARY KEY AUTOINCREMENT, key_value TEXT UNIQUE, hwid TEXT, max_devices INTEGER DEFAULT 1, created_at TEXT, expires_at TEXT, is_active INTEGER DEFAULT 1)')
    c.execute('CREATE TABLE IF NOT EXISTS online_logs (id INTEGER PRIMARY KEY AUTOINCREMENT, key_value TEXT, hwid TEXT, last_seen TEXT)')
    conn.commit(); conn.close()
init_db()

@app.route('/api/verify', methods=['POST'])
def verify():
    u_key = request.form.get('user_key', '').strip()
    hwid = request.form.get('hwid', '').strip()
    if not u_key or not hwid: return jsonify({"status": False, "message": "INVALID"})
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT * FROM keys WHERE key_value=?", (u_key,))
    row = c.fetchone()
    if not row: conn.close(); return jsonify({"status": False, "message": "INVALID"})
    k_id, k_val, saved_hwid, max_dev, c_at, exp, active = row
    if active == 0: conn.close(); return jsonify({"status": False, "message": "INVALID"})
    if exp and datetime.now() > datetime.strptime(exp, "%Y-%m-%d %H:%M:%S"): conn.close(); return jsonify({"status": False, "message": "EXPIRED"})
    if saved_hwid:
        h_list = saved_hwid.split(",")
        if hwid not in h_list:
            if len(h_list) >= max_dev: conn.close(); return jsonify({"status": False, "message": "Cihaz limiti dolu!"})
            c.execute("UPDATE keys SET hwid=? WHERE id=?", (saved_hwid + "," + hwid, k_id))
    else: c.execute("UPDATE keys SET hwid=? WHERE id=?", (hwid, k_id))
    c.execute("DELETE FROM online_logs WHERE key_value=?", (u_key,))
    c.execute("INSERT INTO online_logs (key_value, hwid, last_seen) VALUES (?, ?, ?)", (u_key, hwid, datetime.now().strftime("%Y-%m-%d %H:%M:%S")))
    conn.commit(); conn.close()
    return jsonify({"status": True, "message": "SUCCESS"})

@app.route('/login', methods=['GET', 'POST'])
def login():
    err = None
    if request.method == 'POST':
        if request.form.get('master_key', '').strip() == MASTER_KEY:
            session['logged_in'] = True; return redirect(url_for('panel'))
        err = "HATALI ANAHTAR!"
    html = """
    <body style="background:#050505;color:#0f0;font-family:monospace;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;">
    <div style="border:1px solid #0ff;padding:30px;border-radius:10px;text-align:center;box-shadow:0 0 20px #0ff;">
    <h2 style="color:#fff;text-shadow:0 0 10px #0ff;margin-top:0;">NYXORIS GİRİŞ</h2>
    {% if err %}<p style="color:#f00;">{{ err }}</p>{% endif %}
    <form method="POST"><input type="password" name="master_key" placeholder="MASTER KEY" required style="padding:10px;background:#000;border:1px solid #0ff;color:#0ff;width:100%;margin-bottom:15px;box-sizing:border-box;text-align:center;"><br>
    <button type="submit" style="padding:10px;background:transparent;border:2px solid #f0f;color:#f0f;width:100%;cursor:pointer;font-weight:bold;">BAĞLAN</button></form>
    </div></body>
    """
    return render_template_string(html, err=err)

@app.route('/logout')
def logout():
    session.pop('logged_in', None); return redirect(url_for('login'))

@app.route('/')
def panel():
    if not session.get('logged_in'): return redirect(url_for('login'))
    conn = sqlite3.connect(DB_PATH); c = conn.cursor()
    c.execute("SELECT * FROM keys ORDER BY id DESC"); keys = c.fetchall()
    thresh = (datetime.now() - timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M:%S")
    c.execute("SELECT COUNT(*) FROM online_logs WHERE last_seen > ?", (thresh,)); o_count = c.fetchone()[0]
    c.execute("SELECT * FROM online_logs WHERE last_seen > ?", (thresh,)); o_users = c.fetchall()
    conn.close()
    html = """
    <body style="background:#08090d;color:#e0e0e0;font-family:monospace;padding:15px;margin:0;">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px;">
        <h2 style="color:#fff;text-shadow:0 0 10px #0ff;margin:0;">NYXORIS PANEL</h2>
        <a href="/logout" style="color:#f00;border:1px solid #f00;padding:5px 10px;text-decoration:none;border-radius:4px;">ÇIKIŞ</a>
    </div>
    
    <div style="display:flex;gap:15px;margin-bottom:20px;">
        <div style="background:#111;border-left:4px solid #0f0;padding:15px;flex:1;border-radius:4px;">
            <div style="color:#888;font-size:12px;">ONLİNE</div><div style="color:#0f0;font-size:24px;font-weight:bold;">{{ o_count }}</div>
        </div>
        <div style="background:#111;border-left:4px solid #f0f;padding:15px;flex:1;border-radius:4px;">
            <div style="color:#888;font-size:12px;">TOPLAM KEY</div><div style="color:#f0f;font-size:24px;font-weight:bold;">{{ keys|length }}</div>
        </div>
    </div>
    
    <div style="display:flex;gap:15px;flex-wrap:wrap;margin-bottom:20px;">
        <div style="background:#111;padding:15px;flex:1;min-width:250px;border-top:2px solid #f0f;border-radius:4px;">
            <h3 style="margin-top:0;color:#fff;">Key Oluştur</h3>
            <form method="POST" action="/create">
                <input type="text" name="key_name" placeholder="Özel Key Adı" required style="width:100%;padding:8px;margin-bottom:8px;background:#000;border:1px solid #f0f;color:#f0f;box-sizing:border-box;">
                <div style="display:flex;gap:8px;margin-bottom:10px;">
                    <input type="number" name="days" value="30" min="1" placeholder="Gün" title="Gün" style="width:50%;padding:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                    <input type="number" name="max_devices" value="1" min="1" placeholder="Limit" title="Cihaz Limiti" style="width:50%;padding:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                </div>
                <button type="submit" style="width:100%;padding:10px;background:transparent;border:2px solid #f0f;color:#f0f;cursor:pointer;font-weight:bold;">OLUŞTUR</button>
            </form>
        </div>
        <div style="background:#111;padding:15px;flex:1;min-width:250px;border-top:2px solid #0ff;border-radius:4px;">
            <h3 style="margin-top:0;color:#fff;">Otomatik Üret</h3>
            <form method="POST" action="/bulk">
                <input type="text" name="prefix" value="NYXORIS" required style="width:100%;padding:8px;margin-bottom:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                <div style="display:flex;gap:8px;margin-bottom:10px;">
                    <input type="number" name="count" value="10" min="1" max="100" title="Adet" style="width:33%;padding:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                    <input type="number" name="days" value="30" min="1" title="Gün" style="width:33%;padding:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                    <input type="number" name="max_devices" value="1" min="1" title="Limit" style="width:33%;padding:8px;background:#000;border:1px solid #0ff;color:#0ff;box-sizing:border-box;">
                </div>
                <button type="submit" style="width:100%;padding:10px;background:transparent;border:2px solid #0ff;color:#0ff;cursor:pointer;font-weight:bold;">ÜRET</button>
            </form>
        </div>
    </div>

    <div style="overflow-x:auto;background:#111;border-radius:4px;margin-bottom:20px;">
        <table style="width:100%;border-collapse:collapse;font-size:12px;">
            <tr style="background:#000;color:#0ff;text-align:left;"><th style="padding:10px;">Key</th><th>HWID</th><th>Limit</th><th>Bitiş</th><th>Durum</th><th>İşlem</th></tr>
            {% for k in keys %}
            <tr style="border-bottom:1px solid #222;">
                <td style="padding:10px;"><span style="color:#0f0;background:#000;padding:3px 6px;border-radius:3px;border:1px solid #0f0;">{{ k[1] }}</span> <button onclick="navigator.clipboard.writeText('{{ k[1] }}');alert('Kopyalandı!')" style="background:none;border:none;color:#fff;cursor:pointer;">📋</button></td>
                <td style="color:#888;font-size:10px;max-width:100px;word-break:break-all;">{{ k[2] or '-' }}</td>
                <td>{{ k[3] }}</td><td>{{ k[5][:10] if k[5] else 'Sınırsız' }}</td>
                <td style="color:{{ '#0f0' if k[6] == 1 else '#f00' }};">{{ 'AKTİF' if k[6] == 1 else 'PASİF' }}</td>
                <td><a href="/toggle/{{ k[0] }}" style="color:#0ff;text-decoration:none;">AÇ/KAPA</a> | <a href="/del/{{ k[0] }}" style="color:#f00;text-decoration:none;">SİL</a></td>
            </tr>
            {% endfor %}
        </table>
    </div>
    </body>
    """
    return render_template_string(html, keys=keys, o_count=o_count, o_users=o_users)

@app.route('/create', methods=['POST'])
def create():
    if not session.get('logged_in'): return redirect(url_for('login'))
    k_name = request.form.get('key_name', '').strip().upper()
    if k_name:
        exp = (datetime.now() + timedelta(days=int(request.form.get('days', 30)))).strftime("%Y-%m-%d %H:%M:%S")
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        try: c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (k_name, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit()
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
        try: c.execute("INSERT INTO keys (key_value, max_devices, expires_at, created_at) VALUES (?, ?, ?, ?)", (n_key, int(request.form.get('max_devices', 1)), exp, datetime.now().strftime("%Y-%m-%d %H:%M:%S"))); conn.commit()
        except: pass
    conn.close(); return redirect(url_for('panel'))

@app.route('/del/<int:key_id>')
def del_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); conn.execute("DELETE FROM keys WHERE id=?", (key_id,)); conn.commit(); conn.close()
    return redirect(url_for('panel'))

@app.route('/toggle/<int:key_id>')
def toggle_key(key_id):
    if session.get('logged_in'):
        conn = sqlite3.connect(DB_PATH); c = conn.cursor()
        c.execute("SELECT is_active FROM keys WHERE id=?", (key_id,)); row = c.fetchone()
        if row: c.execute("UPDATE keys SET is_active=? WHERE id=?", (0 if row[0] == 1 else 1, key_id)); conn.commit()
        conn.close()
    return redirect(url_for('panel'))

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)