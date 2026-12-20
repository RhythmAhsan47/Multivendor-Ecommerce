import os, json, secrets
from pathlib import Path
from functools import wraps
from datetime import datetime
from flask import (
    Flask,
    abort,
    flash,
    g,
    redirect,
    render_template,
    request,
    session,
    url_for,
)
from werkzeug.security import check_password_hash, generate_password_hash
import bcrypt
from dotenv import load_dotenv
load_dotenv()
from mysql.connector import IntegrityError
from werkzeug.utils import secure_filename
from patterns import (
    CheckoutValidationChain,
    DatabaseManager,
    OrderAuditObserver,
    OrderEventPublisher,
    OrderPlacedObserver,
    PaymentMethodFactory,
    ProductSortStrategyFactory,
)
BASE_DIR = Path(__file__).resolve().parent
DB_NAME = os.environ.get('DB_NAME', 'ecommerce_db')
app = Flask(__name__)
app.config.update(
    SECRET_KEY=os.environ.get(
        'NOSU_SECRET_KEY', 'change-this-key-before-deployment'
    ),
    MAX_CONTENT_LENGTH=5 * 1024 * 1024,
)
ALLOWED_IMAGES = {'png', 'jpg', 'jpeg', 'webp', 'gif'}
order_events = OrderEventPublisher()
order_events.subscribe(OrderPlacedObserver())
order_events.subscribe(OrderAuditObserver())



"""singletono"""
def get_db():
    if 'db' not in g:
        g.db = DatabaseManager().connect()
    return g.db




@app.teardown_appcontext
def close_db(error=None):
    db = g.pop('db', None)
    if db is not None:
        db.close()


def init_db():
    # The MySQL tables are created by importing database/ecommerce_db.sql.
    # Do not read a second, missing schema file or silently create a different DB.
    db = get_db()
    try:
        db.execute("ALTER TABLE app_categories ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'Active'")
        db.commit()
    except Exception as exc:
        # MySQL reports an error when the column already exists; that is expected.
        if 'duplicate column' not in str(exc).lower() and '1060' not in str(exc):
            app.logger.debug('Category status column check: %s', exc)


@app.before_request
def ensure_database():
    if not getattr(app, '_db_initialized', False):
        init_db()
        app._db_initialized = True
    if 'csrf_token' not in session:
        session['csrf_token'] = secrets.token_urlsafe(24)


@app.context_processor
def inject_globals():
    return {
        'current_user': current_user(),
        'csrf_token': session.get('csrf_token', ''),
        'cart_count': sum(int(value) for value in session.get('cart', {}).values()),
        'money': money,
        'now_year': datetime.now().year,
    }


def money(value):
    return '৳' + format(float(value or 0), ',.2f')


def verify_password(stored_hash, password):
    if stored_hash.startswith(('$2a$', '$2b$', '$2y$')):
        try:
            normalized = stored_hash.replace('$2y$', '$2b$', 1).encode('utf-8')
            return bcrypt.checkpw(password.encode('utf-8'), normalized)
        except ValueError:
            return False
    return check_password_hash(stored_hash, password)


def current_user():
    uid = session.get('user_id')
    if not uid:
        return None
    return get_db().execute(
        'SELECT id, name, email, role FROM app_users WHERE id = ? AND active = 1',
        (uid,),
    ).fetchone()






def require_login(fn):

    @wraps(fn)
    def wrapped(*args, **kwargs):
        if not current_user():
            flash('Please sign in to continue.', 'info')
            return redirect(url_for('login', next=request.path))
        return fn(*args, **kwargs)
    return wrapped

def require_role(role):

    def decorator(fn):

        @wraps(fn)
        def wrapped(*args, **kwargs):
            u = current_user()
            if not u or u['role'] != role:
                flash('You do not have permission to open that page.', 'error')
                return redirect(url_for('login'))
            return fn(*args, **kwargs)
        return wrapped
    return decorator






@app.before_request
def csrf_check():
    if request.method == 'POST':
        supplied = request.form.get('_csrf_token', '')
        if not supplied or supplied != session.get('csrf_token'):
            abort(400, description='Your form session expired. Refresh the page and try again.')


@app.get('/')
def index():
    db = get_db()
    cats = db.execute(
        '''
        SELECT c.*, COUNT(p.id) AS product_count
        FROM app_categories c
        LEFT JOIN app_products p ON p.category_id = c.id AND p.active = 1
        WHERE c.status = 'Active'
        GROUP BY c.id
        ORDER BY c.name
        '''
    ).fetchall()
    products = db.execute(
        '''
        SELECT p.*, c.name AS category_name
        FROM app_products p
        LEFT JOIN app_categories c ON c.id = p.category_id
        WHERE p.active = 1
        ORDER BY p.id DESC
        LIMIT 8
        '''
    ).fetchall()
    deals = db.execute(
        '''
        SELECT p.*, c.name AS category_name
        FROM app_products p
        LEFT JOIN app_categories c ON c.id = p.category_id
        WHERE p.active = 1
          AND p.sale_price IS NOT NULL
          AND p.sale_price < p.price
        ORDER BY (p.price - p.sale_price) DESC
        LIMIT 4
        '''
    ).fetchall()
    return render_template('index.html', categories=cats, products=products, deals=deals)


@app.get('/shop')
def shop():
    db = get_db()
    q = request.args.get('q', '').strip()
    category = request.args.get('category', '').strip()
    sort = request.args.get('sort', 'featured')
    sql = '''
        SELECT p.*, c.name AS category_name
        FROM app_products p
        LEFT JOIN app_categories c ON c.id = p.category_id
        WHERE p.active = 1
    '''
    params = []
    if q:
        sql += ' AND (p.name LIKE ? OR p.description LIKE ? OR p.sku LIKE ? OR p.seller_name LIKE ?)' 
        params += [f'%{q}%'] * 4
    if category.isdigit():
        sql += ' AND p.category_id=?'
        params.append(int(category))


        
    order = ProductSortStrategyFactory.get_strategy(sort).order_by()
    sql += ' ORDER BY ' + order


    products = db.execute(sql, params).fetchall()
    cats = db.execute("SELECT * FROM app_categories WHERE status='Active' ORDER BY name").fetchall()
    return render_template('shop.html', products=products, categories=cats, q=q, category=category, sort=sort)


@app.get('/product/<int:product_id>')
def product(product_id):
    db = get_db()
    p = db.execute(
        '''
        SELECT p.*, c.name AS category_name
        FROM app_products p
        LEFT JOIN app_categories c ON c.id = p.category_id
        WHERE p.id = ? AND p.active = 1
        ''',
        (product_id,),
    ).fetchone()
    if not p:
        abort(404)
    reviews = db.execute(
        '''
        SELECT r.*, u.name AS reviewer
        FROM app_reviews r
        JOIN app_users u ON u.id = r.user_id
        WHERE r.product_id = ?
        ORDER BY r.created_at DESC
        ''',
        (product_id,),
    ).fetchall()
    variants = db.execute(
        'SELECT id, name, sku, price, stock FROM app_product_variants WHERE product_id=? AND active=1 ORDER BY name',
        (product_id,),
    ).fetchall()
    related = db.execute(
        '''
        SELECT p.*, c.name AS category_name
        FROM app_products p
        LEFT JOIN app_categories c ON c.id = p.category_id
        WHERE p.category_id = ? AND p.id <> ? AND p.active = 1
        LIMIT 4
        ''',
        (p['category_id'], product_id),
    ).fetchall()
    return render_template('product.html', product=p, variants=variants, reviews=reviews, related=related)


@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        email = request.form.get('email', '').strip().lower()
        password = request.form.get('password', '')
        if not name or not email or len(password) < 8:
            flash('Enter your name, a valid email, and a password of at least 8 characters.', 'error')
        else:
            db = get_db()
            try:
                cur = db.execute(
                    """
                    INSERT INTO app_users (
                        name, email, password_hash, role, active, created_at
                    ) VALUES (?, ?, ?, 'customer', 1, datetime('now'))
                    """,
                    (name, email, generate_password_hash(password)),
                )
                db.commit()
                session['user_id'] = cur.lastrowid
                session['cart'] = {}
                flash('Your account is ready. Welcome to NOSU Ecom!', 'success')
                return redirect(url_for('index'))
            except IntegrityError:
                flash('An account with that email already exists.', 'error')
    return render_template('auth.html', mode='register')


@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        email = request.form.get('email', '').strip().lower()
        password = request.form.get('password', '')
        user = get_db().execute('SELECT * FROM app_users WHERE email=? AND active=1', (email,)).fetchone()
        if user and verify_password(user['password_hash'], password):
            session.clear()
            session['user_id'] = user['id']
            session['csrf_token'] = secrets.token_urlsafe(24)
            session['cart'] = {}
            flash('Signed in successfully.', 'success')
            if user['role'] == 'admin':
                return redirect(url_for('admin_dashboard'))
            if user['role'] == 'seller':
                return redirect(url_for('seller_dashboard'))
            next_url = request.args.get('next', '')
            if next_url.startswith('/') and (not next_url.startswith('//')):
                return redirect(next_url)
            return redirect(url_for('index'))
        flash('Email or password is incorrect.', 'error')
    return render_template('auth.html', mode='login')


@app.post('/logout')
def logout():
    session.clear()
    flash('You have signed out.', 'success')
    return redirect(url_for('index'))


@app.post('/cart/add/<int:product_id>')
def cart_add(product_id):
    db = get_db()
    product_row = db.execute('SELECT id,stock FROM app_products WHERE id=? AND active=1', (product_id,)).fetchone()
    if not product_row:
        abort(404)
    variant_id_raw = request.form.get('variant_id', '').strip()
    variant = None
    if variant_id_raw:
        if not variant_id_raw.isdigit():
            abort(400)
        variant = db.execute(
            'SELECT id,product_id,name,price,stock,active FROM app_product_variants WHERE id=? AND product_id=? AND active=1',
            (int(variant_id_raw), product_id),
        ).fetchone()
        if not variant:
            flash('Please choose an available variant for this product.', 'error')
            return redirect(url_for('product', product_id=product_id))
    elif db.execute('SELECT id FROM app_product_variants WHERE product_id=? AND active=1 LIMIT 1', (product_id,)).fetchone():
        flash('Please choose a product variant first.', 'error')
        return redirect(url_for('product', product_id=product_id))
    stock = int(variant['stock'] if variant else product_row['stock'])
    if stock < 1:
        flash('This option is currently out of stock.', 'error')
    else:
        cart = session.get('cart', {})
        key = f'{product_id}:v{variant["id"]}' if variant else str(product_id)
        try:
            requested = max(1, int(request.form.get('quantity', 1) or 1))
        except (TypeError, ValueError):
            requested = 1
        cart[key] = min(int(cart.get(key, 0)) + requested, stock)
        session['cart'] = cart
        flash('Added to your cart.', 'success')
    return redirect(request.referrer or url_for('shop'))


def parse_cart_key(key):
    """Return (product_id, variant_id) for a session cart key."""
    text = str(key)
    if ':v' in text:
        product_text, variant_text = text.split(':v', 1)
        if product_text.isdigit() and variant_text.isdigit():
            return int(product_text), int(variant_text)
        return None, None
    return (int(text), None) if text.isdigit() else (None, None)


@app.get('/cart')
def cart():
    db = get_db()
    items = []
    total = 0
    cart_data = session.get('cart', {})
    for key, qty in cart_data.items():
        product_id, variant_id = parse_cart_key(key)
        if not product_id:
            continue
        product_row = db.execute('SELECT * FROM app_products WHERE id=? AND active=1', (product_id,)).fetchone()
        if not product_row:
            continue
        variant = None
        if variant_id is not None:
            variant = db.execute('SELECT * FROM app_product_variants WHERE id=? AND product_id=? AND active=1', (variant_id, product_id)).fetchone()
            if not variant:
                continue
        stock = int(variant['stock'] if variant else product_row['stock'])
        q = min(max(1, int(qty)), max(1, stock))
        if variant:
            price = float(variant['price'])
        else:
            price = float(product_row['sale_price'] if product_row['sale_price'] is not None and product_row['sale_price'] < product_row['price'] else product_row['price'])
        line = price * q
        total += line
        items.append({'product': product_row, 'variant': variant, 'cart_key': key, 'quantity': q, 'price': price, 'line_total': line})
    return render_template('cart.html', items=items, total=total)


@app.post('/cart/update')
def cart_update():
    cart = session.get('cart', {})
    db = get_db()
    for form_key, value in request.form.items():
        if not form_key.startswith('qty_'):
            continue
        key = form_key[4:]
        product_id, variant_id = parse_cart_key(key)
        if not product_id:
            continue
        try:
            qty = int(value)
        except (TypeError, ValueError):
            qty = 1
        if variant_id is not None:
            stock_row = db.execute('SELECT stock FROM app_product_variants WHERE id=? AND product_id=? AND active=1', (variant_id, product_id)).fetchone()
        else:
            stock_row = db.execute('SELECT stock FROM app_products WHERE id=? AND active=1', (product_id,)).fetchone()
        if qty <= 0 or not stock_row:
            cart.pop(key, None)
        else:
            cart[key] = min(qty, max(1, int(stock_row['stock'])))
    session['cart'] = cart
    flash('Cart updated.', 'success')
    return redirect(url_for('cart'))


@app.post('/cart/remove/<path:item_key>')
def cart_remove(item_key):
    cart = session.get('cart', {})
    cart.pop(item_key, None)
    session['cart'] = cart
    flash('Item removed from your cart.', 'success')
    return redirect(url_for('cart'))


@app.route('/checkout', methods=['GET', 'POST'])
@require_login
def checkout():
    db = get_db()
    items = []
    total = 0
    for key, qty in session.get('cart', {}).items():
        product_id, variant_id = parse_cart_key(key)
        if not product_id:
            continue
        p = db.execute('SELECT * FROM app_products WHERE id=? AND active=1', (product_id,)).fetchone()
        if not p:
            continue
        variant = None
        if variant_id is not None:
            variant = db.execute('SELECT * FROM app_product_variants WHERE id=? AND product_id=? AND active=1', (variant_id, product_id)).fetchone()
            if not variant:
                continue
        p = dict(p)
        p['variant_id'] = variant['id'] if variant else None
        p['variant_name'] = variant['name'] if variant else None
        p['cart_key'] = key
        p['stock'] = int(variant['stock'] if variant else p['stock'])
        price = float(variant['price']) if variant else float(p['sale_price'] if p['sale_price'] is not None and p['sale_price'] < p['price'] else p['price'])
        qty = int(qty)
        if qty > 0:
            items.append((p, qty, price))
            total += qty * price
    if not items:
        flash('Your cart is empty.', 'info')
        return redirect(url_for('cart'))
    if request.method == 'POST':
        delivery = {
            'name': request.form.get('recipient', '').strip(),
            'phone': request.form.get('phone', '').strip(),
            'address': request.form.get('address', '').strip(),
            'city': request.form.get('city', '').strip(),
        }
        payment_value = request.form.get('payment_method', 'Cash on delivery')
        validation_error = CheckoutValidationChain().validate(delivery, items, payment_value)
        if validation_error:
            flash(validation_error, 'error')
            if 'stock' in validation_error.lower():
                return redirect(url_for('cart'))
        else:

            payment = PaymentMethodFactory.create(payment_value)


            order_number = 'NOSU-' + secrets.token_hex(4).upper()
            try:
                db.execute('BEGIN')
                cur = db.execute(
                    """
                    INSERT INTO app_orders (
                        user_id, order_number, recipient, phone, address,
                        city, total, status, payment_method, created_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 'Pending', ?, datetime('now'))
                    """,
                    (
                        current_user()['id'], order_number, delivery['name'],
                        delivery['phone'], delivery['address'], delivery['city'],

                        total, payment.name,
                    ),
                )
                order_id = cur.lastrowid
                for product_row, quantity, price in items:
                    db.execute(
                        '''
                        INSERT INTO app_order_items (
                            order_id, product_id, product_name, quantity, unit_price
                        ) VALUES (?, ?, ?, ?, ?)
                        ''',
                        (order_id, product_row['id'], (product_row['name'] + (' — ' + product_row['variant_name'] if product_row.get('variant_name') else '')), quantity, price),
                    )
                    if product_row.get('variant_id'):
                        db.execute('UPDATE app_product_variants SET stock=stock-? WHERE id=? AND product_id=? AND stock>=?', (quantity, product_row['variant_id'], product_row['id'], quantity))
                    else:
                        db.execute('UPDATE app_products SET stock=stock-? WHERE id=? AND stock>=?', (quantity, product_row['id'], quantity))
                db.commit()
                session['cart'] = {}
                order_events.publish(order_number, current_user()['id'], total)
                flash('Order placed successfully!', 'success')
                return redirect(url_for('orders'))
            except Exception:
                db.rollback()
                app.logger.exception('Checkout failed')
                flash('Could not place the order. Please try again.', 'error')
    return render_template(
        'checkout.html',
        items=items,
        total=total,
        payment_methods=PaymentMethodFactory.available_methods(),
    )


@app.get('/profile')
@require_login
def profile():
    return render_template('profile.html', user=current_user())


@app.get('/orders')
@require_login
def orders():
    # Order history is scoped to the signed-in buyer, never to the session cart.
    rows = get_db().execute(
        'SELECT * FROM app_orders WHERE user_id=? ORDER BY id DESC',
        (current_user()['id'],),
    ).fetchall()
    return render_template('orders.html', orders=rows)


@app.get('/wishlist')
@require_login
def wishlist():
    rows = get_db().execute(
        '''
        SELECT p.*
        FROM app_wishlist w
        JOIN app_products p ON p.id = w.product_id
        WHERE w.user_id = ? AND p.active = 1
        ORDER BY w.id DESC
        ''',
        (current_user()['id'],),
    ).fetchall()
    return render_template('wishlist.html', products=rows)


@app.post('/wishlist/toggle/<int:product_id>')
@require_login
def wishlist_toggle(product_id):
    db = get_db()
    p = db.execute('SELECT id FROM app_products WHERE id=?', (product_id,)).fetchone()
    if not p:
        abort(404)
    existing = db.execute(
        'SELECT id FROM app_wishlist WHERE user_id = ? AND product_id = ?',
        (current_user()['id'], product_id),
    ).fetchone()
    if existing:
        db.execute('DELETE FROM app_wishlist WHERE id=?', (existing['id'],))
        flash('Removed from app_wishlist.', 'success')
    else:
        db.execute(
            "INSERT INTO app_wishlist (user_id, product_id, created_at) VALUES (?, ?, datetime('now'))",
            (current_user()['id'], product_id),
        )
        flash('Saved to wishlist.', 'success')
    db.commit()
    return redirect(request.referrer or url_for('wishlist'))


@app.post('/review/<int:product_id>')
@require_login
def review_add(product_id):
    rating = request.form.get('rating', '5')
    comment = request.form.get('comment', '').strip()
    try:
        rating = int(rating)
    except ValueError:
        rating = 0
    if rating not in range(1, 6):
        flash('Choose a rating from 1 to 5.', 'error')
    elif not get_db().execute('SELECT id FROM app_products WHERE id=?', (product_id,)).fetchone():
        abort(404)
    else:
        db = get_db()
        db.execute(
            """
            INSERT INTO app_reviews (user_id, product_id, rating, comment, created_at)
            VALUES (?, ?, ?, ?, datetime('now'))
            """,
            (current_user()['id'], product_id, rating, comment),
        )
        db.commit()
        flash('Thanks for sharing your review.', 'success')
    return redirect(url_for('product', product_id=product_id))


@app.route('/become-seller', methods=['GET', 'POST'])
@require_login
def become_seller():
    u = current_user()
    if u['role'] == 'admin' or u['role'] == 'seller':
        return redirect(url_for('seller_dashboard' if u['role'] == 'seller' else 'admin_dashboard'))
    if request.method == 'POST':
        shop_name = request.form.get('shop_name', '').strip()
        if len(shop_name) < 3:
            flash('Shop name must be at least 3 characters.', 'error')
        else:
            db = get_db()
            db.execute(
                "INSERT INTO app_sellers (user_id, shop_name, approved, created_at) VALUES (?, ?, 0, datetime('now'))",
                (u['id'], shop_name),
            )
            db.execute("UPDATE app_users SET role='seller' WHERE id=?", (u['id'],))
            db.commit()
            flash('Seller profile created. You can now manage your products.', 'success')
            return redirect(url_for('seller_dashboard'))
    return render_template('become_seller.html')


@app.get('/seller')
@require_role('seller')
def seller_dashboard():
    db = get_db()
    seller = db.execute('SELECT * FROM app_sellers WHERE user_id=?', (current_user()['id'],)).fetchone()
    if not seller:
        flash('Seller profile is missing. Please contact the administrator.', 'error')
        return redirect(url_for('index'))
    products = db.execute('SELECT * FROM app_products WHERE seller_id=? ORDER BY id DESC', (seller['id'],)).fetchall()
    stats = {'products': len(products), 'stock': sum((p['stock'] for p in products))}
    return render_template('seller_dashboard.html', seller=seller, products=products, stats=stats)


@app.get('/seller/orders')
@require_role('seller')
def seller_orders():
    db = get_db()
    seller = db.execute(
        'SELECT * FROM app_sellers WHERE user_id=?', (current_user()['id'],)
    ).fetchone()
    if not seller:
        flash('Seller profile is missing. Please contact the administrator.', 'error')
        return redirect(url_for('index'))
    rows = db.execute(
        """
        SELECT o.id, o.order_number, o.recipient, o.phone, o.address, o.city,
               o.total, o.status, o.payment_method, o.created_at,
               u.name AS customer_name, u.email AS customer_email,
               SUM(oi.quantity * oi.unit_price) AS seller_total,
               GROUP_CONCAT(CONCAT(oi.product_name, ' × ', oi.quantity)
                            SEPARATOR ', ') AS item_summary
        FROM app_orders o
        JOIN app_order_items oi ON oi.order_id=o.id
        JOIN app_products p ON p.id=oi.product_id AND p.seller_id=?
        LEFT JOIN app_users u ON u.id=o.user_id
        GROUP BY o.id, o.order_number, o.recipient, o.phone, o.address, o.city,
                 o.total, o.status, o.payment_method, o.created_at, u.name, u.email
        ORDER BY o.id DESC
        """,
        (seller['id'],),
    ).fetchall()
    return render_template('seller_orders.html', seller=seller, orders=rows)


@app.post('/seller/orders/<int:order_id>/status')
@require_role('seller')
def seller_order_status(order_id):
    db = get_db()
    seller = db.execute(
        'SELECT id FROM app_sellers WHERE user_id=?', (current_user()['id'],)
    ).fetchone()
    if not seller:
        abort(403)
    status = request.form.get('status', '').strip()
    allowed = {'Processing', 'Shipped', 'Delivered', 'Cancelled'}
    if status not in allowed:
        flash('Choose a valid order status.', 'error')
        return redirect(url_for('seller_orders'))
    belongs_to_seller = db.execute(
        """
        SELECT o.id FROM app_orders o
        JOIN app_order_items oi ON oi.order_id=o.id
        JOIN app_products p ON p.id=oi.product_id
        WHERE o.id=? AND p.seller_id=? LIMIT 1
        """,
        (order_id, seller['id']),
    ).fetchone()
    if not belongs_to_seller:
        abort(404)
    order = db.execute('SELECT status FROM app_orders WHERE id=?', (order_id,)).fetchone()
    if not order:
        abort(404)
    if order['status'] in {'Delivered', 'Cancelled', 'Returned'}:
        flash('This order is already closed and cannot be changed.', 'error')
        return redirect(url_for('seller_orders'))
    db.execute('UPDATE app_orders SET status=? WHERE id=?', (status, order_id))
    db.commit()
    flash('Order status updated.', 'success')
    return redirect(url_for('seller_orders'))


@app.route('/seller/variants', methods=['GET', 'POST'])
@require_role('seller')
def seller_variants():
    db = get_db()
    seller = db.execute('SELECT * FROM app_sellers WHERE user_id=?', (current_user()['id'],)).fetchone()
    if not seller:
        flash('Seller profile is missing.', 'error')
        return redirect(url_for('index'))

    if request.method == 'POST':
        action = request.form.get('action', 'create').strip()
        try:
            if action == 'create':
                product_id = int(request.form.get('product_id', 0))
                product = db.execute('SELECT id, name FROM app_products WHERE id=? AND seller_id=?', (product_id, seller['id'])).fetchone()
                if not product:
                    abort(404)
                name = request.form.get('name', '').strip()
                sku = request.form.get('sku', '').strip() or None
                price = float(request.form.get('price') or 0)
                stock = int(request.form.get('stock') or 0)
                if not name or price < 0 or stock < 0:
                    raise ValueError('Enter a variant name, valid price and non-negative stock.')
                db.execute('INSERT INTO app_product_variants (product_id,name,sku,price,stock,active,created_at) VALUES (?,?,?,?,?,1,CURRENT_TIMESTAMP)', (product_id, name, sku, price, stock))
                variant_id = db.execute('SELECT LAST_INSERT_ID()').fetchone()[0]
                db.execute('INSERT INTO app_variant_activity (variant_id,product_id,action,details,created_at) VALUES (?,?,?,?,CURRENT_TIMESTAMP)', (variant_id, product_id, 'create', name))
                flash('Product variant added.', 'success')
            else:
                variant_id = int(request.form.get('id', 0))
                variant = db.execute('SELECT v.id, v.product_id, v.name FROM app_product_variants v JOIN app_products p ON p.id=v.product_id WHERE v.id=? AND p.seller_id=?', (variant_id, seller['id'])).fetchone()
                if not variant:
                    abort(404)
                if action == 'update':
                    price = float(request.form.get('price') or 0)
                    stock = int(request.form.get('stock') or 0)
                    sku = request.form.get('sku', '').strip() or None
                    if price < 0 or stock < 0:
                        raise ValueError('Price and stock cannot be negative.')
                    db.execute('UPDATE app_product_variants SET price=?,stock=?,sku=? WHERE id=?', (price, stock, sku, variant_id))
                    log_action = 'update'
                    flash('Variant details saved.', 'success')
                elif action == 'toggle':
                    db.execute('UPDATE app_product_variants SET active=CASE WHEN active=1 THEN 0 ELSE 1 END WHERE id=?', (variant_id,))
                    log_action = 'toggle'
                    flash('Variant visibility updated.', 'success')
                elif action == 'delete':
                    db.execute('DELETE FROM app_product_variants WHERE id=?', (variant_id,))
                    log_action = 'delete'
                    flash('Variant deleted.', 'success')
                else:
                    raise ValueError('Unknown variant action.')
                if action != 'delete':
                    db.execute('INSERT INTO app_variant_activity (variant_id,product_id,action,details,created_at) VALUES (?,?,?,?,CURRENT_TIMESTAMP)', (variant_id, variant['product_id'], log_action, variant['name']))
                else:
                    db.execute('INSERT INTO app_variant_activity (variant_id,product_id,action,details,created_at) VALUES (?,?,?,?,CURRENT_TIMESTAMP)', (variant_id, variant['product_id'], log_action, variant['name']))
            db.commit()
        except ValueError as exc:
            db.rollback()
            flash(str(exc) or 'Check the variant details.', 'error')
        return redirect(url_for('seller_variants'))

    products = db.execute('SELECT id,name FROM app_products WHERE seller_id=? ORDER BY name', (seller['id'],)).fetchall()
    variants = db.execute('SELECT v.*,p.name AS product_name FROM app_product_variants v JOIN app_products p ON p.id=v.product_id WHERE p.seller_id=? ORDER BY p.name,v.id DESC', (seller['id'],)).fetchall()
    return render_template('seller_variants.html', seller=seller, products=products, variants=variants)


@app.route('/seller/products/new', methods=['GET', 'POST'])
@require_role('seller')
def seller_product_new():
    db = get_db()
    seller = db.execute('SELECT * FROM app_sellers WHERE user_id=?', (current_user()['id'],)).fetchone()
    cats = db.execute("SELECT * FROM app_categories WHERE status='Active' ORDER BY name").fetchall()
    if request.method == 'POST':
        name = request.form.get('name', '').strip()
        desc = request.form.get('description', '').strip()
        category = request.form.get('category_id', '')
        price = request.form.get('price', '')
        sale = request.form.get('sale_price', '')
        stock = request.form.get('stock', '0')
        sku = request.form.get('sku', '').strip()
        try:
            category = int(category)
            price = float(price)
            stock = int(stock)
            sale = float(sale) if sale.strip() else None
            if not name or price <= 0 or stock < 0 or (sale is not None and (sale <= 0 or sale > price)):
                raise ValueError
            image = ''
            f = request.files.get('image')
            if f and f.filename:
                filename = secure_filename(f.filename)
                ext = filename.rsplit('.', 1)[-1].lower() if '.' in filename else ''
                if ext not in ALLOWED_IMAGES:
                    raise ValueError('image')
                filename = f"seller_{seller['id']}_{secrets.token_hex(5)}.{ext}"
                target = BASE_DIR / 'static' / 'uploads' / 'products' / filename
                target.parent.mkdir(parents=True, exist_ok=True)
                f.save(target)
                image = 'uploads/products/' + filename
            cur = db.execute(
                """
                INSERT INTO app_products (
                    category_id, name, description, sku, price, sale_price,
                    stock, image, seller_name, seller_id, active, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, datetime('now'))
                """,
                (
                    category, name, desc, sku or None, price, sale, stock,
                    image, seller['shop_name'], seller['id'],
                ),
            )
            db.commit()
            flash('Product published successfully.', 'success')
            return redirect(url_for('seller_dashboard'))
        except ValueError as e:
            flash('Check the product details, price, stock and image type.', 'error')
    return render_template('seller_product_new.html', categories=cats)


@app.post('/seller/products/<int:product_id>/delete')
@require_role('seller')
def seller_product_delete(product_id):
    db = get_db()
    seller = db.execute('SELECT id FROM app_sellers WHERE user_id=?', (current_user()['id'],)).fetchone()
    db.execute('UPDATE app_products SET active=0 WHERE id=? AND seller_id=?', (product_id, seller['id']))
    db.commit()
    flash('Product removed from the storefront.', 'success')
    return redirect(url_for('seller_dashboard'))


@app.get('/admin')
@require_role('admin')
def admin_dashboard():
    db = get_db()
    tab = request.args.get('tab', 'overview')
    allowed_tabs = {'overview', 'categories', 'users', 'sellers', 'products', 'variants', 'orders', 'coupons', 'reviews', 'messages', 'analytics', 'cleanup', 'audit'}
    if tab not in allowed_tabs:
        tab = 'overview'
    stats = {
        'products': db.execute('SELECT COUNT(*) FROM app_products').fetchone()[0],
        'active_products': db.execute('SELECT COUNT(*) FROM app_products WHERE active=1').fetchone()[0],
        'users': db.execute('SELECT COUNT(*) FROM app_users').fetchone()[0],
        'buyers': db.execute("SELECT COUNT(*) FROM app_users WHERE role='customer'").fetchone()[0],
        'sellers': db.execute("SELECT COUNT(*) FROM app_users WHERE role='seller'").fetchone()[0],
        'orders': db.execute('SELECT COUNT(*) FROM app_orders').fetchone()[0],
        'revenue': db.execute("SELECT COALESCE(SUM(total),0) FROM app_orders WHERE status <> 'Cancelled'").fetchone()[0],
        'pending_sellers': db.execute('SELECT COUNT(*) FROM app_sellers WHERE approved=0').fetchone()[0],
    }
    categories = db.execute('SELECT c.*, (SELECT COUNT(*) FROM app_products p WHERE p.category_id=c.id) AS product_count FROM app_categories c ORDER BY c.name').fetchall()
    users = db.execute('SELECT id,name,email,role,active,created_at FROM app_users ORDER BY id DESC').fetchall()
    sellers = db.execute("SELECT s.id AS seller_id,s.user_id,s.shop_name,s.approved,u.name,u.email,u.active,(SELECT COUNT(*) FROM app_products p WHERE p.seller_id=s.id) AS product_count FROM app_sellers s JOIN app_users u ON u.id=s.user_id ORDER BY s.id DESC").fetchall()
    products = db.execute('SELECT p.*,c.name AS category_name,COALESCE(u.name,p.seller_name) AS seller_display FROM app_products p LEFT JOIN app_categories c ON c.id=p.category_id LEFT JOIN app_sellers s ON s.id=p.seller_id LEFT JOIN app_users u ON u.id=s.user_id ORDER BY p.id DESC').fetchall()
    variants = db.execute('SELECT v.*,p.name AS product_name FROM app_product_variants v LEFT JOIN app_products p ON p.id=v.product_id ORDER BY v.id DESC').fetchall()
    variant_activity = db.execute('SELECT * FROM app_variant_activity ORDER BY id DESC LIMIT 100').fetchall()
    order_search = request.args.get('order_search', '').strip()
    if order_search:
        term = '%' + order_search + '%'
        orders = db.execute('SELECT o.*,u.name AS customer,u.email AS customer_email FROM app_orders o LEFT JOIN app_users u ON u.id=o.user_id WHERE o.order_number LIKE ? OR u.name LIKE ? OR u.email LIKE ? OR CAST(o.id AS CHAR) LIKE ? ORDER BY o.id DESC LIMIT 250', (term, term, term, term)).fetchall()
    else:
        orders = db.execute('SELECT o.*,u.name AS customer,u.email AS customer_email FROM app_orders o LEFT JOIN app_users u ON u.id=o.user_id ORDER BY o.id DESC LIMIT 250').fetchall()
    coupons = db.execute('SELECT c.*,p.name AS product_name FROM app_coupons c LEFT JOIN app_products p ON p.id=c.product_id ORDER BY c.id DESC').fetchall()
    reviews = db.execute('SELECT r.*,u.name AS reviewer,p.name AS product_name FROM app_reviews r LEFT JOIN app_users u ON u.id=r.user_id LEFT JOIN app_products p ON p.id=r.product_id ORDER BY r.id DESC').fetchall()
    messages = db.execute('SELECT m.*,s.name AS sender_name,r.name AS receiver_name FROM app_messages m LEFT JOIN app_users s ON s.id=m.sender_id LEFT JOIN app_users r ON r.id=m.receiver_id ORDER BY m.id DESC').fetchall()
    recent_orders = db.execute('SELECT o.*,u.name AS customer FROM app_orders o LEFT JOIN app_users u ON u.id=o.user_id ORDER BY o.id DESC LIMIT 8').fetchall()
    order_item_rows = db.execute('SELECT * FROM app_order_items ORDER BY id').fetchall()
    items_by_order = {}
    for item in order_item_rows:
        items_by_order.setdefault(item['order_id'], []).append(item)
    audit = db.execute('SELECT * FROM app_admin_audit ORDER BY id DESC LIMIT 200').fetchall()
    category_options = db.execute("SELECT id,name FROM app_categories WHERE status='Active' ORDER BY name").fetchall()
    product_options = db.execute('SELECT id,name FROM app_products ORDER BY name').fetchall()
    top_products = db.execute('SELECT product_name,COALESCE(SUM(quantity),0) AS units,COALESCE(SUM(quantity*unit_price),0) AS sales FROM app_order_items GROUP BY product_name ORDER BY sales DESC LIMIT 10').fetchall()
    cleanup = {
        'products_without_category': db.execute('SELECT COUNT(*) FROM app_products p LEFT JOIN app_categories c ON c.id=p.category_id WHERE p.category_id IS NOT NULL AND c.id IS NULL').fetchone()[0],
        'order_items_without_order': db.execute('SELECT COUNT(*) FROM app_order_items i LEFT JOIN app_orders o ON o.id=i.order_id WHERE o.id IS NULL').fetchone()[0],
        'wishlist_without_user_or_product': db.execute('SELECT COUNT(*) FROM app_wishlist w LEFT JOIN app_users u ON u.id=w.user_id LEFT JOIN app_products p ON p.id=w.product_id WHERE u.id IS NULL OR p.id IS NULL').fetchone()[0],
        'reviews_without_user_or_product': db.execute('SELECT COUNT(*) FROM app_reviews r LEFT JOIN app_users u ON u.id=r.user_id LEFT JOIN app_products p ON p.id=r.product_id WHERE u.id IS NULL OR p.id IS NULL').fetchone()[0],
    }
    return render_template('admin_dashboard.html', tab=tab, stats=stats, categories=categories, users=users, sellers=sellers, products=products, variants=variants, orders=orders, coupons=coupons, reviews=reviews, messages=messages, recent_orders=recent_orders, audit=audit, category_options=category_options, product_options=product_options, cleanup=cleanup, top_products=top_products, items_by_order=items_by_order, variant_activity=variant_activity)


def admin_audit(action, target_type, target_id=None, details=''):
    db = get_db()
    db.execute('INSERT INTO app_admin_audit (admin_id,action,target_type,target_id,details,created_at) VALUES (?,?,?,?,?,CURRENT_TIMESTAMP)', (current_user()['id'], action, target_type, target_id, details))


@app.post('/admin/manage')
@require_role('admin')
def admin_manage():
    db = get_db()
    action = request.form.get('action', '').strip()
    tab = request.form.get('tab', 'overview')
    try:
        if action == 'category_create':
            name = request.form.get('name', '').strip()
            if not name: raise ValueError('Enter a category name.')
            if db.execute('SELECT id FROM app_categories WHERE LOWER(name)=LOWER(?)', (name,)).fetchone(): raise ValueError('That category already exists.')
            next_id = db.execute('SELECT COALESCE(MAX(id),0)+1 FROM app_categories').fetchone()[0]
            db.execute("INSERT INTO app_categories (id,name,status) VALUES (?,?, 'Active')", (next_id, name))
            admin_audit('create', 'category', next_id, name); flash('Category created.', 'success'); tab = 'categories'
        elif action == 'category_update':
            cid=int(request.form.get('id',0)); name=request.form.get('name','').strip()
            if not name: raise ValueError('Enter a category name.')
            if db.execute('SELECT id FROM app_categories WHERE LOWER(name)=LOWER(?) AND id<>?',(name,cid)).fetchone(): raise ValueError('That category already exists.')
            db.execute('UPDATE app_categories SET name=? WHERE id=?',(name,cid)); admin_audit('update','category',cid,name); flash('Category updated.','success'); tab='categories'
        elif action == 'category_toggle':
            cid=int(request.form.get('id',0)); db.execute("UPDATE app_categories SET status=CASE WHEN status='Active' THEN 'Inactive' ELSE 'Active' END WHERE id=?",(cid,)); admin_audit('toggle','category',cid); flash('Category status updated.','success'); tab='categories'
        elif action == 'category_delete':
            cid=int(request.form.get('id',0)); count=db.execute('SELECT COUNT(*) FROM app_products WHERE category_id=?',(cid,)).fetchone()[0]
            if count: raise ValueError('This category is assigned to products. Reassign or remove those products first.')
            db.execute('DELETE FROM app_categories WHERE id=?',(cid,)); admin_audit('delete','category',cid); flash('Category deleted.','success'); tab='categories'
        elif action == 'user_toggle':
            uid=int(request.form.get('id',0))
            if uid==current_user()['id']: raise ValueError('You cannot deactivate your own admin account.')
            db.execute('UPDATE app_users SET active=CASE WHEN active=1 THEN 0 ELSE 1 END WHERE id=?',(uid,)); admin_audit('toggle','user',uid); flash('Account status updated.','success'); tab='users'
        elif action == 'user_delete':
            uid=int(request.form.get('id',0))
            if uid==current_user()['id']: raise ValueError('You cannot delete your own admin account.')
            if db.execute("SELECT id FROM app_users WHERE id=? AND role='admin'",(uid,)).fetchone(): raise ValueError('Admin accounts cannot be deleted here.')
            if db.execute('SELECT id FROM app_orders WHERE user_id=? LIMIT 1',(uid,)).fetchone(): raise ValueError('This account has orders. Deactivate it instead to preserve order history.')
            db.execute('DELETE FROM app_wishlist WHERE user_id=?',(uid,)); db.execute('DELETE FROM app_reviews WHERE user_id=?',(uid,)); db.execute('DELETE FROM app_messages WHERE sender_id=? OR receiver_id=?',(uid,uid)); db.execute('DELETE FROM app_sellers WHERE user_id=?',(uid,)); db.execute('DELETE FROM app_users WHERE id=?',(uid,)); admin_audit('delete','user',uid); flash('User deleted.','success'); tab='users'
        elif action in ('seller_approve','seller_restrict'):
            sid=int(request.form.get('id',0)); approved=1 if action=='seller_approve' else 0
            db.execute('UPDATE app_sellers SET approved=? WHERE id=?',(approved,sid)); db.execute('UPDATE app_users SET active=? WHERE id=(SELECT user_id FROM app_sellers WHERE id=?)',(approved,sid)); admin_audit(action,'seller',sid); flash('Seller status updated.','success'); tab='sellers'
        elif action == 'seller_delete':
            sid=int(request.form.get('id',0)); seller=db.execute('SELECT user_id FROM app_sellers WHERE id=?',(sid,)).fetchone()
            if seller:
                db.execute('UPDATE app_products SET active=0 WHERE seller_id=?',(sid,)); db.execute('DELETE FROM app_sellers WHERE id=?',(sid,)); db.execute("UPDATE app_users SET role='customer' WHERE id=?",(seller['user_id'],))
            admin_audit('delete','seller',sid); flash('Seller profile removed; product listings were hidden.','success'); tab='sellers'
        elif action in ('product_toggle','product_delete'):
            pid = int(request.form.get('id', 0))
            if action == 'product_toggle':
                db.execute('UPDATE app_products SET active=CASE WHEN active=1 THEN 0 ELSE 1 END WHERE id=?', (pid,))
                flash('Product visibility updated.', 'success')
            else:
                has_orders = db.execute('SELECT id FROM app_order_items WHERE product_id=? LIMIT 1', (pid,)).fetchone()
                if has_orders:
                    raise ValueError('This product appears in order history. Hide it instead to preserve records.')
                db.execute('DELETE FROM app_wishlist WHERE product_id=?', (pid,))
                db.execute('DELETE FROM app_reviews WHERE product_id=?', (pid,))
                db.execute('DELETE FROM app_product_variants WHERE product_id=?', (pid,))
                db.execute('DELETE FROM app_products WHERE id=?', (pid,))
                flash('Product permanently deleted.', 'success')
            admin_audit(action, 'product', pid)
            tab = 'products'
        elif action in {'variant_create', 'variant_toggle', 'variant_update', 'variant_delete'}:
            raise ValueError('Product variants are managed by each seller in Seller Studio.')
        elif action == 'order_status':
            oid=int(request.form.get('id',0)); status=request.form.get('status','')
            if status not in {'Pending','Processing','Shipped','Delivered','Cancelled','Returned'}: raise ValueError('Choose a valid order status.')
            db.execute('UPDATE app_orders SET status=? WHERE id=?',(status,oid)); admin_audit('set_status','order',oid,status); flash('Order status updated.','success'); tab='orders'
        elif action == 'coupon_create':
            code=request.form.get('code','').strip().upper(); kind=request.form.get('discount_type','percentage'); value=float(request.form.get('discount_value') or 0); product=request.form.get('product_id') or None
            if not code or kind not in {'percentage','fixed'} or value<=0 or (kind=='percentage' and value>100): raise ValueError('Enter a valid coupon code and discount.')
            db.execute('INSERT INTO app_coupons (code,discount_type,discount_value,product_id,active,created_at) VALUES (?,?,?,?,1,CURRENT_TIMESTAMP)',(code,kind,value,int(product) if product else None)); cid=db.execute('SELECT LAST_INSERT_ID()').fetchone()[0]; admin_audit('create','coupon',cid,code); flash('Coupon created.','success'); tab='coupons'
        elif action == 'coupon_toggle':
            cid=int(request.form.get('id',0)); db.execute('UPDATE app_coupons SET active=CASE WHEN active=1 THEN 0 ELSE 1 END WHERE id=?',(cid,)); admin_audit('toggle','coupon',cid); flash('Coupon status updated.','success'); tab='coupons'
        elif action == 'coupon_delete':
            cid=int(request.form.get('id',0)); db.execute('DELETE FROM app_coupons WHERE id=?',(cid,)); admin_audit('delete','coupon',cid); flash('Coupon deleted.','success'); tab='coupons'
        elif action == 'review_delete':
            rid=int(request.form.get('id',0)); db.execute('DELETE FROM app_reviews WHERE id=?',(rid,)); admin_audit('delete','review',rid); flash('Review deleted.','success'); tab='reviews'
        elif action == 'message_delete':
            mid=int(request.form.get('id',0)); db.execute('DELETE FROM app_messages WHERE id=?',(mid,)); admin_audit('delete','message',mid); flash('Message deleted.','success'); tab='messages'
        elif action == 'cleanup_orphans':
            db.execute('DELETE FROM app_order_items WHERE order_id NOT IN (SELECT id FROM app_orders)'); db.execute('DELETE FROM app_wishlist WHERE user_id NOT IN (SELECT id FROM app_users) OR product_id NOT IN (SELECT id FROM app_products)'); db.execute('DELETE FROM app_reviews WHERE user_id NOT IN (SELECT id FROM app_users) OR product_id NOT IN (SELECT id FROM app_products)'); db.execute('DELETE FROM app_messages WHERE sender_id NOT IN (SELECT id FROM app_users) OR receiver_id NOT IN (SELECT id FROM app_users)'); db.execute('UPDATE app_products SET category_id=NULL WHERE category_id IS NOT NULL AND category_id NOT IN (SELECT id FROM app_categories)'); admin_audit('cleanup','database',None,'Removed orphan records'); flash('Orphaned records cleaned.','success'); tab='cleanup'
        elif action == 'clear_audit':
            db.execute('DELETE FROM app_admin_audit'); flash('Admin activity log cleared.','success'); tab='audit'
        else: raise ValueError('Unknown admin action.')
        db.commit()
    except ValueError as exc:
        db.rollback(); flash(str(exc), 'error')
    except Exception:
        db.rollback(); app.logger.exception('Admin action failed'); flash('The action could not be completed. Check the database and try again.', 'error')
    return redirect(url_for('admin_dashboard', tab=tab))


@app.get('/admin/analytics')
@require_role('admin')
def admin_analytics():
    return redirect(url_for('admin_dashboard', tab='analytics'))

@app.errorhandler(404)
def not_found(error):
    return render_template(
        'error.html',
        code=404,
        message='The page you are looking for could not be found.',
    ), 404


@app.errorhandler(400)
def bad_request(error):
    return render_template(
        'error.html',
        code=400,
        message=getattr(error, 'description', 'The request could not be processed.'),
    ), 400


@app.cli.command('init-db')
def init_db_command():
    init_db()
    print(f'NOSU_Ecom connected to MySQL database: {DB_NAME}')


@app.cli.command('create-admin')
def create_admin_command():
    init_db()
    import getpass
    name = input('Admin name: ').strip()
    email = input('Admin email: ').strip().lower()
    password = getpass.getpass('Admin password (8+ chars): ')
    if len(password) < 8:
        print('Password must be at least 8 characters.')
        return
    db = get_db()
    try:
        db.execute(
            """
            INSERT INTO app_users (name, email, password_hash, role, active, created_at)
            VALUES (?, ?, ?, 'admin', 1, datetime('now'))
            """,
            (name, email, generate_password_hash(password)),
        )
        db.commit()
        print('Admin account created.')
    except IntegrityError:
        print('That email already exists.')
if __name__ == '__main__':
    with app.app_context():
        init_db()
    app.run(
        host=os.environ.get('HOST', '127.0.0.1'),
        port=int(os.environ.get('PORT', '5000')),
        debug=os.environ.get('FLASK_DEBUG', '0') == '1',
    )
