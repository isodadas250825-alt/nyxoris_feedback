from flask import Flask, request, jsonify, render_template_string, redirect, url_for
import sqlite3
import time
import os
from datetime import datetime, timedelta

app = Flask(__name__)
DB_PATH = "keys.db"

def init_db():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute('''CREATE TABLE IF NOT EXISTS keys (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_value TEXT UNIQUE,
        hwid TEXT,
        max_devices INTEGER DEFAULT 1,
        created_at TEXT,
        expires_at TEXT,
        is_active INTEGER DEFAULT 1
    )''')
    c.execute('''CREATE TABLE IF NOT EXISTS online_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key_value TEXT,
        hwid TEXT,
        last_seen TEXT
    )''')
    conn.commit()
    conn.close()

init_db()

@app.route('/api/verify', methods=['POST'])
def verify():
    user_key = request.form.get('user_key', '').strip()
    hwid = request.form.get('hwid', '').strip()
    
    if not user_key or not hwid:
        return jsonify({"status": False, "message": "INVALID"})
    
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute("SELECT * FROM keys WHERE key_value=?", (user_key,))
    row = c.fetchone()
    
    if not row:
        conn.close()
        return jsonify({"status": False, "message": "INVALID"})
    
    key_id, key_val, saved_hwid, max_dev, created, expires, active = row
    
    if active == 0:
        conn.close()
        return jsonify({"status": False, "message": "INVALID"})
    
    if expires:
        exp_time = datetime.strptime(expires, "%Y-%m-%d %H:%M:%S")
        if datetime.now() > exp_time:
            conn.close()
            return jsonify({"status": False, "message": "EXPIRED"})
    
    if saved_hwid:
        hwid_list = saved_hwid.split(",")
        if hwid not in hwid_list:
            if len(hwid_list) >= max_dev:
                conn.close()
                return jsonify({"status": False, "message": "Cihaz limiti dolu!"})
            else:
                new_hwid = saved_hwid + "," + hwid
                c.execute("UPDATE keys SET hwid=? WHERE id=?", (new_hwid, key_id))
    else:
        c.execute("UPDATE keys SET hwid=? WHERE id=?", (hwid, key_id))
    
    c.execute("DELETE FROM online_logs WHERE key_value=?", (user_key,))
    c.execute("INSERT INTO online_logs (key_value, hwid, last_seen) VALUES (?, ?, ?)", 
              (user_key, hwid, datetime.now().strftime("%Y-%m-%d %H:%M:%S")))
    
    conn.commit()
    conn.close()
    return jsonify({"status": True, "message": "SUCCESS", "days": 30})

@app.route('/')
def panel():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute("SELECT * FROM keys ORDER BY id DESC")
    keys = c.fetchall()
    threshold = (datetime.now() - timedelta(minutes=2)).strftime("%Y-%m-%d %H:%M:%S")
    c.execute("SELECT COUNT(*) FROM online_logs WHERE last_seen > ?", (threshold,))
    online_count = c.fetchone()[0]
    c.execute("SELECT * FROM online_logs WHERE last_seen > ?", (threshold,))
    online_users = c.fetchall()
    conn.close()
    
    html = """
    <!DOCTYPE html>
    <html>
    <head>
        <title>NYXORIS KEY PANEL</title>
        <meta charset="UTF-8">
        <style>
            body { font-family: Arial; background: #111; color: #0f0; padding: 20px; }
            h1 { color: #f00; }
            table { width: 100%; border-collapse: collapse; margin-top: 20px; }
            th, td { border: 1px solid #333; padding: 8px; text-align: left; }
            th { background: #222; color: #0f0; }
            tr:hover { background: #222; }
            input, button { padding: 8px; margin: 5px; background: #222; color: #0f0; border: 1px solid #0f0; }
            button:hover { background: #0f0; color: #000; cursor: pointer; }
            .online { color: #0f0; font-weight: bold; }
        </style>
    </head>
    <body>
        <h1>🎮 NYXORIS KEY YÖNETİM PANELİ</h1>
        <p>Şu an online: <span class="online">{{ online_count }} kişi</span></p>
        
        <h2>Yeni Key Ekle</h2>
        <form method="POST" action="/add_key">
            <input type="text" name="key_value" placeholder="KEY (ör: NYXORIS-2026)" required>
            <input type="number" name="max_devices" placeholder="Cihaz Limiti" value="1" required>
            <input type="number" name="days" placeholder="Kaç Gün Geçerli" value="30" required>
            <button type="submit">KEY EKLE</button>
        </form>
        
        <h2>Mevcut Keyler</h2>
        <table>
            <tr>
                <th>ID</th><th>Key</th><th>HWID</th><th>Cihaz Limiti</th><th>Bitiş</th><th>Durum</th><th>İşlem</th>
            </tr>
            {% for k in keys %}
            <tr>
                <td>{{ k[0] }}</td>
                <td>{{ k[1] }}</td>
                <td style="font-size:10px;">{{ k[2] or '-' }}</td>
                <td>{{ k[3] }}</td>
                <td>{{ k[5] or 'Sınırsız' }}</td>
                <td>{{ '✅ AKTİF' if k[6] == 1 else '❌ PASİF' }}</td>
                <td>
                    <a href="/toggle/{{ k[0] }}"><button>AÇ/KAPA</button></a>
                    <a href="/delete/{{ k[0] }}"><button>SİL</button></a>
                </td>
            </tr>
            {% endfor %}
        </table>
        
        <h2>Online Kullanıcılar (Son 2 dakika)</h2>
        <table>
            <tr><th>Key</th><th>HWID</th><th>Son Görülme</th></tr>
            {% for u in online_users %}
            <tr><td>{{ u[1] }}</td><td style="font-size:10px;">{{ u[2] }}</td><td>{{ u[3] }}</td></tr>
            {% endfor %}
        </table>
    </body>
    </html>
    """
    return render_template_string(html, keys=keys, online_count=online_count, online_users=online_users)

@app.route('/add_key', methods=['POST'])
def add_key():
    key_value = request.form.get('key_value', '').strip()
    max_devices = int(request.form.get('max_devices', 1))
    days = int(request.form.get('days', 30))
    expires = (datetime.now() + timedelta(days=days)).strftime("%Y-%m-%d %H:%M:%S")
    created = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    try:
        c.execute("INSERT INTO keys (key_value, hwid, max_devices, created_at, expires_at, is_active) VALUES (?, '', ?, ?, ?, 1)",
                  (key_value, max_devices, created, expires))
        conn.commit()
    except:
        pass
    conn.close()
    return redirect(url_for('panel'))

@app.route('/delete/<int:key_id>')
def delete_key(key_id):
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute("DELETE FROM keys WHERE id=?", (key_id,))
    conn.commit()
    conn.close()
    return redirect(url_for('panel'))

@app.route('/toggle/<int:key_id>')
def toggle_key(key_id):
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute("SELECT is_active FROM keys WHERE id=?", (key_id,))
    row = c.fetchone()
    if row:
        new_status = 0 if row[0] == 1 else 1
        c.execute("UPDATE keys SET is_active=? WHERE id=?", (new_status, key_id))
        conn.commit()
    conn.close()
    return redirect(url_for('panel'))

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)