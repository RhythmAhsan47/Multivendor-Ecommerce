# The six design patterns in NOSU Ecom

The patterns are used by real parts of the website. The main code is in `patterns.py`; the routes that use them are in `app.py`.

## 1. Singleton — one database manager

**File:** `patterns.py`  
**Class:** `DatabaseManager`  
**Used in:** `app.py`, inside `get_db()`

`DatabaseManager.__new__()` creates the manager only once. Later calls return the same object. Each request still opens its own SQLite connection, so the pattern does not mean every page shares one open connection.

## 2. Strategy — product sorting

**File:** `patterns.py`  
**Classes:** `ProductSortStrategy`, `NewestFirst`, `LowestPriceFirst`, `HighestPriceFirst`, `NameOrder`, `ProductSortStrategyFactory`  
**Used in:** the `/shop` route in `app.py`

The selected sorting option chooses a class that supplies the SQL ordering. New sorting options can be added without putting every sorting rule in the route.

## 3. Factory — payment method selection

**File:** `patterns.py`  
**Classes:** `PaymentMethod`, `PaymentMethodFactory`  
**Used in:** the `/checkout` route in `app.py`

`PaymentMethodFactory.create()` checks the selected payment option and returns a payment object. Unsupported options are rejected in one place.

## 4. Chain of Responsibility — checkout validation

**File:** `patterns.py`  
**Classes:** `CheckoutCheck`, `DeliveryDetailsCheck`, `StockCheck`, `PaymentCheck`, `CheckoutValidationChain`  
**Used in:** the `/checkout` route in `app.py`

The delivery, stock, and payment checks run in order. The first check that finds a problem returns an error and stops the chain.

## 5. Observer — order events

**File:** `patterns.py`  
**Classes:** `OrderEventPublisher`, `OrderPlacedObserver`, `OrderAuditObserver`  
**Used in:** the `/checkout` route in `app.py`

After an order is saved, the publisher notifies its observers. Each observer handles its own logging, so the checkout route does not need to know how every listener works.

## 6. Decorator — route access checks

**File:** `app.py`  
**Functions:** `require_login()` and `require_role()`  
**Used on:** checkout, profile, orders, wishlist, seller, and admin routes

The decorators check whether someone is signed in or has the required role before the route runs.

## Quick reference

| Pattern | Main code | Website feature |
| --- | --- | --- |
| Singleton | `DatabaseManager` | Database connection setup |
| Strategy | `ProductSortStrategyFactory` and sorting classes | Shop sorting |
| Factory | `PaymentMethodFactory` | Checkout payment choice |
| Chain of Responsibility | `CheckoutValidationChain` | Checkout validation |
| Observer | `OrderEventPublisher` and observers | Order event logging |
| Decorator | `require_login`, `require_role` | Login and role protection |
