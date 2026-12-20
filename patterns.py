"""design patterns used in NOSU_Ecom."""
import logging
import os
import mysql.connector
from mysql.connector import IntegrityError





"""singleton"""
class DatabaseManager:
    _instance = None

    def __new__(cls, database_path=None):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance

    def connect(self):
        return MySQLConnection()


class Row(dict):
    def __getitem__(self, key):
        if isinstance(key, int):
            return list(self.values())[key]
        return super().__getitem__(key)


class MySQLCursor:
    def __init__(self, cursor):
        self.cursor = cursor

    def execute(self, sql, params=None):
        sql = sql.replace('INSERT OR IGNORE', 'INSERT IGNORE')
        sql = sql.replace("datetime('now')", 'CURRENT_TIMESTAMP')
        sql = sql.replace('BEGIN', 'START TRANSACTION') if sql.strip().upper() == 'BEGIN' else sql
        sql = sql.replace('?', '%s')
        self.cursor.execute(sql, params or ())
        return self

    def fetchone(self):
        row = self.cursor.fetchone()
        return Row(row) if row is not None else None

    def fetchall(self):
        return [Row(row) for row in self.cursor.fetchall()]

    @property
    def lastrowid(self):
        return self.cursor.lastrowid

    @property
    def rowcount(self):
        return self.cursor.rowcount


class MySQLConnection:
    def __init__(self):
        self.connection = mysql.connector.connect(
            host=os.environ.get('DB_HOST', '127.0.0.1'),
            port=int(os.environ.get('DB_PORT', '3306')),
            user=os.environ.get('DB_USER', 'root'),
            password=os.environ.get('DB_PASSWORD', ''),
            database=os.environ.get('DB_NAME', 'ecommerce_db'),
            autocommit=False,
        )

    def execute(self, sql, params=None):
        cursor = self.connection.cursor(dictionary=True)
        return MySQLCursor(cursor).execute(sql, params)

    def commit(self):
        self.connection.commit()

    def rollback(self):
        self.connection.rollback()

    def close(self):
        self.connection.close()





"""strategy"""

class ProductSortStrategy:

    def order_by(self):
        return 'p.id ASC'


class NewestFirst(ProductSortStrategy):

    def order_by(self):
        return 'p.id DESC'


class LowestPriceFirst(ProductSortStrategy):

    def order_by(self):
        return 'COALESCE(p.sale_price, p.price) ASC'


class HighestPriceFirst(ProductSortStrategy):

    def order_by(self):
        return 'COALESCE(p.sale_price, p.price) DESC'


class NameOrder(ProductSortStrategy):

    def order_by(self):
        return 'p.name ASC'


class ProductSortStrategyFactory:

    @staticmethod
    def get_strategy(sort_name):
        strategies = {
            'newest': NewestFirst,
            'price_low': LowestPriceFirst,
            'price_high': HighestPriceFirst,
            'name': NameOrder,
        }
        return strategies.get(sort_name, ProductSortStrategy)()





"""factory"""

class PaymentMethod:

    def __init__(self, name):
        self.name = name


class PaymentMethodFactory:
    METHODS = ('Cash on delivery', 'Manual mobile banking (simulation)')

    @classmethod
    def available_methods(cls):
        return cls.METHODS

    @classmethod
    def create(cls, name):
        if name not in cls.METHODS:
            raise ValueError('Please choose a supported payment method.')
        return PaymentMethod(name)



"""Chain of responsibility"""
class CheckoutCheck:

    def __init__(self, next_check=None):
        self.next_check = next_check

    def validate(self, delivery, items, payment):
        error = self.check(delivery, items, payment)
        if error:
            return error
        if self.next_check:
            return self.next_check.validate(delivery, items, payment)
        return None

    def check(self, delivery, items, payment):
        return None


class DeliveryDetailsCheck(CheckoutCheck):

    def check(self, delivery, items, payment):
        if not all(delivery.values()):
            return 'Please complete all delivery fields.'
        return None


class StockCheck(CheckoutCheck):

    def check(self, delivery, items, payment):
        if any((quantity > product['stock'] for product, quantity, price in items)):
            return 'A product stock quantity changed. Please review your cart.'
        return None


class PaymentCheck(CheckoutCheck):

    def check(self, delivery, items, payment):
        if payment not in PaymentMethodFactory.available_methods():
            return 'Please choose a supported payment method.'
        return None


class CheckoutValidationChain:

    def __init__(self):
        self.first = DeliveryDetailsCheck(StockCheck(PaymentCheck()))

    def validate(self, delivery, items, payment):
        return self.first.validate(delivery, items, payment)




"""observer"""
class OrderPlacedObserver:

    def update(self, order_number, user_id, total):
        logging.getLogger('nosu.orders').info(
            'Order %s placed by user %s; total=%.2f',
            order_number,
            user_id,
            total,
        )


class OrderAuditObserver:

    def update(self, order_number, user_id, total):
        logging.getLogger('nosu.audit').info(
            'Order-created event: %s (user=%s)', order_number, user_id
        )


class OrderEventPublisher:

    def __init__(self):
        self.observers = []

    def subscribe(self, observer):
        self.observers.append(observer)

    def publish(self, order_number, user_id, total):
        for observer in self.observers:
            try:
                observer.update(order_number, user_id, total)
            except Exception:
                logging.getLogger('nosu.orders').exception('Order observer failed')
