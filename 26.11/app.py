import sqlite3
import os
import json
from datetime import datetime, date
from dateutil.relativedelta import relativedelta
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs, unquote
from pathlib import Path
import mimetypes
import base64
import uuid

DB_PATH = Path(__file__).parent / 'chudo_obuv.db'
IMAGES_DIR = Path(__file__).parent / 'images'
PORT = 8080

# Цвета из руководства по стилю
BG_MAIN = '#FFFFFF'
BG_SECONDARY = '#D2F6E7'
ACCENT = '#70B2AF'
HIGHLIGHT = '#ff8080'
FONT = 'Calibri, Arial, sans-serif'

def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def calculate_discounted_price(product_id, base_price, calc_date=None):
    """25% скидка, если по товару нет заказов в предыдущем календарном месяце"""
    if calc_date is None:
        calc_date = date.today()
    first_of_this = calc_date.replace(day=1)
    last_of_prev = first_of_this - relativedelta(days=1)
    first_of_prev = last_of_prev.replace(day=1)
    
    conn = get_db()
    cur = conn.cursor()
    cur.execute('''
        SELECT COUNT(*) as cnt
        FROM order_items oi
        JOIN orders o ON o.id = oi.order_id
        WHERE oi.product_id = ?
          AND o.order_date >= ?
          AND o.order_date <= ?
    ''', (product_id, first_of_prev.isoformat(), last_of_prev.isoformat()))
    cnt = cur.fetchone()['cnt']
    conn.close()
    if cnt == 0:
        return round(base_price * 0.75, 2), True
    return base_price, False

def get_total_stock(product_id):
    conn = get_db()
    cur = conn.cursor()
    cur.execute('SELECT COALESCE(SUM(quantity), 0) as total FROM product_sizes WHERE product_id = ?', (product_id,))
    total = cur.fetchone()['total']
    conn.close()
    return total

def stock_label(total):
    if total > 5:
        return 'много'
    return 'мало'

def get_products_for_catalog():
    conn = get_db()
    cur = conn.cursor()
    cur.execute('''
        SELECT p.id, p.name, p.price, p.image_path, p.composition, p.description,
               c.name as category, m.name as manufacturer
        FROM products p
        JOIN categories c ON c.id = p.category_id
        JOIN manufacturers m ON m.id = p.manufacturer_id
        ORDER BY c.name, p.name
    ''')
    rows = cur.fetchall()
    conn.close()
    
    result = []
    calc_date = date(2026, 12, 1)  # дата расчёта по заданию
    for r in rows:
        total = get_total_stock(r['id'])
        disc_price, has_disc = calculate_discounted_price(r['id'], r['price'], calc_date)
        result.append({
            'id': r['id'],
            'name': r['name'],
            'category': r['category'],
            'manufacturer': r['manufacturer'],
            'composition': r['composition'] or '',
            'price': r['price'],
            'disc_price': disc_price,
            'has_discount': has_disc,
            'total_stock': total,
            'stock_label': stock_label(total),
            'image': r['image_path'] or 'images/picture.png',
            'highlight': total <= 3
        })
    return result

def get_user_by_login(login):
    conn = get_db()
    cur = conn.cursor()
    cur.execute('''
        SELECT u.*, r.name as role_name
        FROM users u
        JOIN roles r ON r.id = u.role_id
        WHERE u.login = ?
    ''', (login,))
    row = cur.fetchone()
    conn.close()
    return dict(row) if row else None

def html_header(title, user=None):
    logo_b64 = ''
    logo_path = IMAGES_DIR / 'logo.png'
    if logo_path.exists():
        with open(logo_path, 'rb') as f:
            logo_b64 = base64.b64encode(f.read()).decode()
    
    user_info = ''
    if user:
        fio = f"{user['last_name']} {user['first_name']} {user.get('middle_name') or ''}".strip()
        user_info = f'<div class="user-info">Пользователь: {fio} ({user["role_name"]}) | <a href="/logout">Выход</a></div>'
    
    return f'''<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{title} — Чудо Обувь</title>
<link rel="icon" href="/images/icon.png" type="image/png">
<style>
* {{ box-sizing: border-box; margin: 0; padding: 0; }}
body {{
    font-family: {FONT};
    background: {BG_MAIN};
    color: #222;
    min-height: 100vh;
}}
.header {{
    background: {BG_SECONDARY};
    padding: 12px 24px;
    display: flex;
    align-items: center;
    gap: 20px;
    border-bottom: 3px solid {ACCENT};
}}
.header img.logo {{
    height: 56px;
    width: auto;
    object-fit: contain;
}}
.header h1 {{
    font-size: 1.5rem;
    color: #1a5a58;
    flex: 1;
}}
.user-info {{ font-size: 0.9rem; color: #333; }}
.user-info a {{ color: {ACCENT}; }}
.container {{ max-width: 1200px; margin: 0 auto; padding: 24px; }}
.page-title {{
    font-size: 1.4rem;
    margin-bottom: 20px;
    color: #1a5a58;
    border-bottom: 2px solid {ACCENT};
    padding-bottom: 8px;
}}
.catalog {{
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
    gap: 20px;
}}
.card {{
    background: {BG_MAIN};
    border: 1px solid #ddd;
    border-radius: 8px;
    overflow: hidden;
    box-shadow: 0 2px 6px rgba(0,0,0,0.08);
    transition: transform 0.15s;
}}
.card:hover {{ transform: translateY(-3px); box-shadow: 0 4px 12px rgba(0,0,0,0.12); }}
.card.highlight {{
    background: {HIGHLIGHT};
    border-color: #e06060;
}}
.card img {{
    width: 100%;
    height: 180px;
    object-fit: contain;
    background: #f8f8f8;
    display: block;
}}
.card-body {{ padding: 14px; }}
.card-body .cat {{
    font-size: 0.8rem;
    color: {ACCENT};
    font-weight: 600;
    text-transform: uppercase;
}}
.card-body h3 {{ font-size: 1.05rem; margin: 6px 0; line-height: 1.3; }}
.card-body .manuf {{ font-size: 0.85rem; color: #666; margin-bottom: 6px; }}
.card-body .comp {{
    font-size: 0.8rem;
    color: #555;
    margin-bottom: 8px;
    max-height: 3.2em;
    overflow: hidden;
}}
.price-row {{
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 10px;
}}
.price {{ font-size: 1.15rem; font-weight: 700; color: #1a5a58; }}
.price .old {{
    font-size: 0.85rem;
    text-decoration: line-through;
    color: #999;
    font-weight: 400;
    margin-right: 6px;
}}
.stock {{
    font-size: 0.9rem;
    padding: 3px 10px;
    border-radius: 12px;
    background: {BG_SECONDARY};
}}
.stock.malo {{ background: #ffe0e0; }}
.login-box {{
    max-width: 400px;
    margin: 80px auto;
    background: {BG_SECONDARY};
    padding: 32px;
    border-radius: 12px;
    box-shadow: 0 4px 16px rgba(0,0,0,0.1);
}}
.login-box h2 {{ text-align: center; margin-bottom: 24px; color: #1a5a58; }}
.login-box label {{ display: block; margin-bottom: 6px; font-weight: 600; }}
.login-box input {{
    width: 100%;
    padding: 10px 12px;
    border: 1px solid #aaa;
    border-radius: 6px;
    font-size: 1rem;
    font-family: {FONT};
    margin-bottom: 16px;
}}
.login-box button {{
    width: 100%;
    padding: 12px;
    background: {ACCENT};
    color: white;
    border: none;
    border-radius: 6px;
    font-size: 1.05rem;
    font-family: {FONT};
    cursor: pointer;
    font-weight: 600;
}}
.login-box button:hover {{ background: #5a9a97; }}
.error {{ color: #c00; margin-bottom: 12px; text-align: center; }}
.footer {{
    text-align: center;
    padding: 16px;
    font-size: 0.85rem;
    color: #888;
    border-top: 1px solid #eee;
    margin-top: 40px;
}}
</style>
</head>
<body>
<div class="header">
    {'<img class="logo" src="data:image/png;base64,' + logo_b64 + '" alt="Логотип Чудо Обувь">' if logo_b64 else ''}
    <h1>Чудо Обувь</h1>
    {user_info}
</div>
'''

def html_footer():
    return '''
<div class="footer">
    &copy; 2026 Торговая компания «Чудо Обувь» — Система оформления заказов обуви
</div>
</body>
</html>
'''

class AppHandler(BaseHTTPRequestHandler):
    sessions = {}

    def log_message(self, format, *args):
        print(f"[{datetime.now().strftime('%H:%M:%S')}] {args[0]}")

    def get_session_user(self):
        cookie = self.headers.get('Cookie', '')
        for part in cookie.split(';'):
            part = part.strip()
            if part.startswith('sid='):
                sid = part[4:]
                return self.sessions.get(sid)
        return None

    def send_html(self, html, code=200):
        data = html.encode('utf-8')
        self.send_response(code)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.send_header('Content-Length', len(data))
        self.end_headers()
        self.wfile.write(data)

    def send_redirect(self, location):
        self.send_response(302)
        self.send_header('Location', location)
        self.end_headers()

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        qs = parse_qs(parsed.query)

        if path.startswith('/images/'):
            fname = unquote(path[8:])
            fpath = IMAGES_DIR / fname
            if fpath.exists() and fpath.is_file():
                ctype = mimetypes.guess_type(str(fpath))[0] or 'application/octet-stream'
                data = fpath.read_bytes()
                self.send_response(200)
                self.send_header('Content-Type', ctype)
                self.send_header('Content-Length', len(data))
                self.end_headers()
                self.wfile.write(data)
                return
            self.send_error(404)
            return

        user = self.get_session_user()

        if path == '/logout':
            cookie = self.headers.get('Cookie', '')
            for part in cookie.split(';'):
                if part.strip().startswith('sid='):
                    sid = part.strip()[4:]
                    self.sessions.pop(sid, None)
            self.send_response(302)
            self.send_header('Location', '/')
            self.send_header('Set-Cookie', 'sid=; Max-Age=0; Path=/')
            self.end_headers()
            return

        if path == '/' or path == '/login':
            if user:
                self.send_redirect('/catalog')
                return
            err = qs.get('error', [''])[0]
            html = html_header('Вход в систему')
            html += f'''
<div class="login-box">
    <h2>Вход в систему</h2>
    {'<div class="error">Неверный логин. Проверьте список пользователей.</div>' if err else ''}
    <form method="POST" action="/login">
        <label for="login">Логин</label>
        <input type="text" id="login" name="login" required autofocus placeholder="Введите логин">
        <button type="submit">Войти</button>
    </form>
    <p style="margin-top:16px;font-size:0.85rem;color:#666;text-align:center">
        Пароль не требуется. Используйте логин из списка пользователей системы.
    </p>
</div>
'''
            html += html_footer()
            self.send_html(html)
            return

        if path == '/catalog':
            if not user:
                self.send_redirect('/')
                return
            products = get_products_for_catalog()
            html = html_header('Каталог товаров', user)
            html += '<div class="container"><h2 class="page-title">Список товаров (каталог моделей обуви)</h2>'
            html += '<div class="catalog">'
            for p in products:
                img_src = '/' + p['image'] if p['image'].startswith('images/') else p['image']
                if not (Path(__file__).parent / p['image']).exists():
                    img_src = '/images/picture.png'
                price_html = f'<span class="price">'
                if p['has_discount']:
                    price_html += f'<span class="old">{p["price"]:.0f} ₽</span>'
                price_html += f'{p["disc_price"]:.0f} ₽</span>'
                hl = ' highlight' if p['highlight'] else ''
                st_cls = ' malo' if p['stock_label'] == 'мало' else ''
                html += f'''
<div class="card{hl}">
    <img src="{img_src}" alt="{p['name']}" onerror="this.src='/images/picture.png'">
    <div class="card-body">
        <div class="cat">{p['category']}</div>
        <h3>{p['name']}</h3>
        <div class="manuf">Производство: {p['manufacturer']}</div>
        <div class="comp">Состав: {p['composition'][:120]}{'…' if len(p['composition'])>120 else ''}</div>
        <div class="price-row">
            {price_html}
            <span class="stock{st_cls}">{p['stock_label']} ({p['total_stock']})</span>
        </div>
    </div>
</div>
'''
            html += '</div></div>'
            html += html_footer()
            self.send_html(html)
            return

        self.send_error(404)

    def do_POST(self):
        parsed = urlparse(self.path)
        path = parsed.path
        length = int(self.headers.get('Content-Length', 0))
        body = self.rfile.read(length).decode('utf-8')
        params = parse_qs(body)

        if path == '/login':
            login = params.get('login', [''])[0].strip()
            user = get_user_by_login(login)
            if user:
                sid = str(uuid.uuid4())
                self.sessions[sid] = user
                self.send_response(302)
                self.send_header('Location', '/catalog')
                self.send_header('Set-Cookie', f'sid={sid}; Path=/; HttpOnly')
                self.end_headers()
            else:
                self.send_redirect('/?error=1')
            return
        self.send_error(404)

def main():
    print(f'База данных: {DB_PATH} (существует: {DB_PATH.exists()})')
    print(f'Изображения: {IMAGES_DIR}')
    print(f'Запуск приложения «Чудо Обувь» на http://localhost:{PORT}')
    print('Логины для входа: isivanov, papetrov, asidorova, dsmirnov, ovasileva, ...')
    server = HTTPServer(('0.0.0.0', PORT), AppHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print('\nОстановка сервера.')
        server.server_close()

if __name__ == '__main__':
    main()