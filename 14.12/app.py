#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ООО «Цветы» — информационная система магазина цветов
Демонстрационный экзамен / учебная практика
"""

from flask import (
    Flask, render_template, request, jsonify, session,
    redirect, url_for, send_from_directory
)
import sqlite3
from pathlib import Path
from datetime import datetime, timedelta
from functools import wraps
import random
import string
import os

app = Flask(__name__)
app.secret_key = 'cvety-secret-key-2024'
app.config['JSON_AS_ASCII'] = False

BASE = Path(__file__).parent
DB = BASE / 'data' / 'trade.db'
PRODUCTS_IMG = BASE / 'static' / 'products'


def get_db():
    conn = sqlite3.connect(DB)
    conn.row_factory = sqlite3.Row
    return conn


def login_required(roles=None):
    def decorator(f):
        @wraps(f)
        def wrapped(*args, **kwargs):
            if 'user' not in session:
                return redirect(url_for('login'))
            if roles and session['user']['role'] not in roles:
                return jsonify({'error': 'forbidden'}), 403
            return f(*args, **kwargs)
        return wrapped
    return decorator


# ─── Pages ───────────────────────────────────────────────

@app.route('/')
def index():
    if 'user' in session:
        return redirect(url_for('products'))
    return redirect(url_for('login'))


@app.route('/login', methods=['GET'])
def login():
    return render_template('login.html')


@app.route('/products')
def products():
    user = session.get('user')
    return render_template('products.html', user=user)


@app.route('/orders')
@login_required()
def orders_page():
    return render_template('orders.html', user=session['user'])


@app.route('/cart')
def cart_page():
    return render_template('cart.html', user=session.get('user'))


# ─── Auth API ────────────────────────────────────────────

@app.route('/api/login', methods=['POST'])
def api_login():
    data = request.get_json(force=True)
    login_val = (data.get('login') or '').strip()
    password = (data.get('password') or '').strip()
    captcha = (data.get('captcha') or '').strip().upper()

    # lock check
    lock_until = session.get('lock_until')
    if lock_until:
        if datetime.now().timestamp() < lock_until:
            remaining = int(lock_until - datetime.now().timestamp())
            return jsonify({'error': f'Вход заблокирован. Подождите {remaining} сек.'}), 429
        else:
            session.pop('lock_until', None)

    need_captcha = session.get('failed_attempts', 0) >= 1
    if need_captcha:
        expected = session.get('captcha_code', '')
        if not captcha or captcha != expected:
            # captcha fail → 10s lock
            session['lock_until'] = (datetime.now() + timedelta(seconds=10)).timestamp()
            session['failed_attempts'] = session.get('failed_attempts', 0) + 1
            return jsonify({
                'error': 'Неверная CAPTCHA. Вход заблокирован на 10 секунд.',
                'need_captcha': True,
                'locked': True
            }), 401

    conn = get_db()
    row = conn.execute('''
        SELECT u.*, r.RoleName FROM User u
        JOIN Role r ON r.RoleID = u.UserRole
        WHERE u.UserLogin = ? AND u.UserPassword = ?
    ''', (login_val, password)).fetchone()
    conn.close()

    if not row:
        session['failed_attempts'] = session.get('failed_attempts', 0) + 1
        return jsonify({
            'error': 'Неверный логин или пароль',
            'need_captcha': session['failed_attempts'] >= 1
        }), 401

    session.pop('failed_attempts', None)
    session.pop('captcha_code', None)
    session.pop('lock_until', None)
    session['user'] = {
        'id': row['UserID'],
        'fio': f"{row['UserSurname']} {row['UserName']} {row['UserPatronymic']}".strip(),
        'login': row['UserLogin'],
        'role': row['RoleName'],
    }
    return jsonify({'ok': True, 'user': session['user']})


@app.route('/api/logout', methods=['POST'])
def api_logout():
    session.clear()
    return jsonify({'ok': True})


@app.route('/api/guest', methods=['POST'])
def api_guest():
    session.pop('user', None)
    session['guest'] = True
    return jsonify({'ok': True})


@app.route('/api/captcha')
def api_captcha():
    chars = string.ascii_uppercase + string.digits
    code = ''.join(random.choice(chars) for _ in range(4))
    session['captcha_code'] = code
    # return code + noise description for canvas rendering on client
    return jsonify({
        'code': code,
        'noise': True,
    })


@app.route('/api/me')
def api_me():
    return jsonify({'user': session.get('user'), 'guest': session.get('guest', False)})


# ─── Products API ────────────────────────────────────────

@app.route('/api/products')
def api_products():
    search = (request.args.get('search') or '').strip().lower()
    manufacturer = request.args.get('manufacturer', 'all')
    sort = request.args.get('sort', 'name')  # name | cost_asc | cost_desc
    conn = get_db()

    sql = 'SELECT * FROM Product WHERE 1=1'
    params = []
    if manufacturer and manufacturer != 'all':
        sql += ' AND ProductManufacturer = ?'
        params.append(manufacturer)
    if search:
        sql += ''' AND (
            LOWER(ProductArticleNumber) LIKE ? OR
            LOWER(ProductName) LIKE ? OR
            LOWER(ProductDescription) LIKE ? OR
            LOWER(ProductCategory) LIKE ? OR
            LOWER(ProductManufacturer) LIKE ? OR
            LOWER(COALESCE(ProductSupplier,'')) LIKE ?
        )'''
        like = f'%{search}%'
        params.extend([like] * 6)

    if sort == 'cost_asc':
        sql += ' ORDER BY ProductCost ASC'
    elif sort == 'cost_desc':
        sql += ' ORDER BY ProductCost DESC'
    else:
        sql += ' ORDER BY ProductName ASC'

    rows = conn.execute(sql, params).fetchall()
    total = conn.execute('SELECT COUNT(*) FROM Product').fetchone()[0]
    conn.close()

    products = []
    for r in rows:
        price = float(r['ProductCost'])
        disc = int(r['ProductDiscountAmount'] or 0)
        final = round(price * (1 - disc / 100), 2)
        products.append({
            'article': r['ProductArticleNumber'],
            'name': r['ProductName'],
            'description': r['ProductDescription'],
            'category': r['ProductCategory'],
            'photo': r['ProductPhoto'],
            'manufacturer': r['ProductManufacturer'],
            'supplier': r['ProductSupplier'],
            'unit': r['ProductUnit'],
            'cost': price,
            'discount': disc,
            'maxDiscount': int(r['ProductMaxDiscount'] or 0),
            'finalCost': final,
            'quantity': int(r['ProductQuantityInStock']),
            'status': r['ProductStatus'],
            'outOfStock': int(r['ProductQuantityInStock']) <= 0,
        })
    return jsonify({
        'products': products,
        'shown': len(products),
        'total': total,
    })


@app.route('/api/manufacturers')
def api_manufacturers():
    conn = get_db()
    rows = conn.execute(
        'SELECT DISTINCT ProductManufacturer FROM Product ORDER BY ProductManufacturer'
    ).fetchall()
    conn.close()
    return jsonify([r[0] for r in rows])


@app.route('/api/products/<article>', methods=['GET'])
def api_product_get(article):
    conn = get_db()
    r = conn.execute('SELECT * FROM Product WHERE ProductArticleNumber=?', (article,)).fetchone()
    conn.close()
    if not r:
        return jsonify({'error': 'not found'}), 404
    return jsonify(dict(r))


@app.route('/api/products', methods=['POST'])
@login_required(roles=['Администратор'])
def api_product_create():
    data = request.get_json(force=True)
    required = ['article', 'name', 'category', 'manufacturer', 'cost', 'quantity']
    for f in required:
        if data.get(f) is None or data.get(f) == '':
            return jsonify({'error': f'Поле {f} обязательно'}), 400
    cost = float(data['cost'])
    qty = int(data['quantity'])
    if cost < 0 or qty < 0:
        return jsonify({'error': 'Стоимость и количество не могут быть отрицательными'}), 400

    conn = get_db()
    exists = conn.execute(
        'SELECT 1 FROM Product WHERE ProductArticleNumber=?', (data['article'],)
    ).fetchone()
    if exists:
        conn.close()
        return jsonify({'error': 'Товар с таким артикулом уже существует'}), 400

    status = 'в наличии' if qty > 0 else 'нет в наличии'
    conn.execute('''
        INSERT INTO Product (
            ProductArticleNumber, ProductName, ProductDescription, ProductCategory,
            ProductPhoto, ProductManufacturer, ProductSupplier, ProductUnit,
            ProductCost, ProductMaxDiscount, ProductDiscountAmount,
            ProductQuantityInStock, ProductStatus
        ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)
    ''', (
        data['article'], data['name'], data.get('description', ''),
        data['category'], data.get('photo'),
        data['manufacturer'], data.get('supplier'), data.get('unit', 'шт.'),
        cost, int(data.get('maxDiscount', 0)), int(data.get('discount', 0)),
        qty, status
    ))
    conn.commit()
    conn.close()
    return jsonify({'ok': True}), 201


@app.route('/api/products/<article>', methods=['PUT'])
@login_required(roles=['Администратор'])
def api_product_update(article):
    data = request.get_json(force=True)
    conn = get_db()
    exists = conn.execute(
        'SELECT * FROM Product WHERE ProductArticleNumber=?', (article,)
    ).fetchone()
    if not exists:
        conn.close()
        return jsonify({'error': 'not found'}), 404

    cost = float(data.get('cost', exists['ProductCost']))
    qty = int(data.get('quantity', exists['ProductQuantityInStock']))
    if cost < 0 or qty < 0:
        conn.close()
        return jsonify({'error': 'Стоимость и количество не могут быть отрицательными'}), 400
    status = 'в наличии' if qty > 0 else 'нет в наличии'

    conn.execute('''
        UPDATE Product SET
            ProductName=?, ProductDescription=?, ProductCategory=?,
            ProductPhoto=?, ProductManufacturer=?, ProductSupplier=?,
            ProductUnit=?, ProductCost=?, ProductMaxDiscount=?,
            ProductDiscountAmount=?, ProductQuantityInStock=?, ProductStatus=?
        WHERE ProductArticleNumber=?
    ''', (
        data.get('name', exists['ProductName']),
        data.get('description', exists['ProductDescription']),
        data.get('category', exists['ProductCategory']),
        data.get('photo', exists['ProductPhoto']),
        data.get('manufacturer', exists['ProductManufacturer']),
        data.get('supplier', exists['ProductSupplier']),
        data.get('unit', exists['ProductUnit']),
        cost,
        int(data.get('maxDiscount', exists['ProductMaxDiscount'] or 0)),
        int(data.get('discount', exists['ProductDiscountAmount'] or 0)),
        qty, status, article
    ))
    conn.commit()
    conn.close()
    return jsonify({'ok': True})


@app.route('/api/products/<article>', methods=['DELETE'])
@login_required(roles=['Администратор'])
def api_product_delete(article):
    conn = get_db()
    # cannot delete if in any order
    in_order = conn.execute(
        'SELECT 1 FROM OrderProduct WHERE ProductArticleNumber=? LIMIT 1', (article,)
    ).fetchone()
    if in_order:
        conn.close()
        return jsonify({'error': 'Нельзя удалить товар, который есть в заказе'}), 400
    c = conn.execute('DELETE FROM Product WHERE ProductArticleNumber=?', (article,))
    conn.commit()
    deleted = c.rowcount
    conn.close()
    if not deleted:
        return jsonify({'error': 'not found'}), 404
    return jsonify({'ok': True})


# ─── Orders / Cart API ───────────────────────────────────

@app.route('/api/pickup-points')
def api_pickup_points():
    conn = get_db()
    rows = conn.execute('SELECT PointID, Address FROM PickupPoint ORDER BY PointID').fetchall()
    conn.close()
    return jsonify([{'id': r['PointID'], 'address': r['Address']} for r in rows])


@app.route('/api/orders', methods=['GET'])
@login_required()
def api_orders_list():
    conn = get_db()
    rows = conn.execute('''
        SELECT o.*, p.Address AS PickupAddress
        FROM "Order" o
        LEFT JOIN PickupPoint p ON p.PointID = o.OrderPickupPoint
        ORDER BY o.OrderID DESC
    ''').fetchall()
    result = []
    for r in rows:
        items = conn.execute('''
            SELECT op.ProductArticleNumber, op.Quantity, pr.ProductName, pr.ProductCost
            FROM OrderProduct op
            JOIN Product pr ON pr.ProductArticleNumber = op.ProductArticleNumber
            WHERE op.OrderID = ?
        ''', (r['OrderID'],)).fetchall()
        result.append({
            'id': r['OrderID'],
            'status': r['OrderStatus'],
            'date': r['OrderDate'],
            'deliveryDate': r['OrderDeliveryDate'],
            'pickup': r['PickupAddress'],
            'client': r['ClientFIO'],
            'code': r['ReceiptCode'],
            'items': [dict(i) for i in items],
        })
    conn.close()
    return jsonify(result)


@app.route('/api/orders', methods=['POST'])
def api_order_create():
    data = request.get_json(force=True)
    items = data.get('items', [])  # [{article, quantity}]
    point_id = data.get('pickupPointId')
    if not items or not point_id:
        return jsonify({'error': 'Нужны товары и пункт выдачи'}), 400

    conn = get_db()
    # check stock
    for it in items:
        p = conn.execute(
            'SELECT ProductQuantityInStock, ProductName FROM Product WHERE ProductArticleNumber=?',
            (it['article'],)
        ).fetchone()
        if not p:
            conn.close()
            return jsonify({'error': f'Товар {it["article"]} не найден'}), 400
        if p['ProductQuantityInStock'] < int(it['quantity']):
            conn.close()
            return jsonify({'error': f'Недостаточно «{p["ProductName"]}» на складе'}), 400

    user = session.get('user')
    fio = data.get('clientFio') or (user['fio'] if user else None)
    now = datetime.now()
    delivery = (now + timedelta(days=6)).strftime('%Y-%m-%d')
    code = random.randint(900, 999)

    c = conn.execute('''
        INSERT INTO "Order" (OrderStatus, OrderDate, OrderDeliveryDate, OrderPickupPoint, ClientFIO, ReceiptCode, UserID)
        VALUES (?,?,?,?,?,?,?)
    ''', ('Новый', now.strftime('%Y-%m-%d'), delivery, int(point_id), fio, code,
          user['id'] if user else None))
    oid = c.lastrowid

    for it in items:
        qty = int(it['quantity'])
        conn.execute(
            'INSERT INTO OrderProduct (OrderID, ProductArticleNumber, Quantity) VALUES (?,?,?)',
            (oid, it['article'], qty)
        )
        conn.execute(
            'UPDATE Product SET ProductQuantityInStock = ProductQuantityInStock - ? WHERE ProductArticleNumber=?',
            (qty, it['article'])
        )
        # update status if zero
        conn.execute('''
            UPDATE Product SET ProductStatus = CASE
                WHEN ProductQuantityInStock <= 0 THEN 'нет в наличии' ELSE 'в наличии' END
            WHERE ProductArticleNumber=?
        ''', (it['article'],))

    conn.commit()
    conn.close()
    return jsonify({'ok': True, 'orderId': oid, 'code': code, 'deliveryDate': delivery})


# ─── Static product images ────────────────────────────────

@app.route('/product-img/<path:filename>')
def product_img(filename):
    path = PRODUCTS_IMG / filename
    if path.is_file():
        return send_from_directory(PRODUCTS_IMG, filename)
    return send_from_directory(BASE / 'static' / 'img', 'placeholder.png')


if __name__ == '__main__':
    print('ООО «Цветы» — http://127.0.0.1:5001')
    app.run(host='0.0.0.0', port=5001, debug=True)
