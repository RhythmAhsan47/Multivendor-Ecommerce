# NOSU_Ecom — Windows + XAMPP setup

## 1. Import the MySQL database
1. Start **Apache** and **MySQL** in XAMPP.
2. Open http://localhost/phpmyadmin.
3. Click **Import** from the top navigation (do not select an old database first).
4. Choose `database/ecommerce_db.sql` from this project and click **Import/Go**.
5. In the left sidebar, open `ecommerce_db`. Its tables start with `app_`, including `app_users`, `app_sellers`, and `app_products`.

The SQL drops and recreates `ecommerce_db`, then creates empty tables. It does not insert demo users, products, or orders. **Importing it erases any existing data in `ecommerce_db`.**

## 2. Configure the app
Copy `.env.example` to `.env`. The defaults match a standard XAMPP MySQL installation:

```env
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=ecommerce_db
NOSU_SECRET_KEY=replace-this-with-a-long-random-secret
```

If your MySQL root user has a password, enter it after `DB_PASSWORD=`. Do not change `DB_NAME` unless you also import the SQL into that exact database.

## 3. Install and run
Open PowerShell **in this NOSU_Ecom folder**, then run:

```powershell
py -m pip install -r requirements.txt
py app.py
```

Keep the terminal open. Open http://127.0.0.1:5000.

## 4. Verify signup data in phpMyAdmin
Register a new account, then refresh phpMyAdmin → `ecommerce_db` → `app_users` → **Browse**. The registered account should appear there. Seller applications are stored in `app_sellers`.

## If the frontend works but phpMyAdmin shows no account
- Confirm you opened **`ecommerce_db`**, not another database.
- Confirm the app was launched from this extracted project folder, not an older copy.
- Confirm `.env` contains `DB_NAME=ecommerce_db` and that MySQL is the same XAMPP instance.
- In the browser, signup data is written to the database configured in `.env`; it will not appear in a different database.

This project uses MySQL, not SQLite. The `database` folder intentionally contains exactly one SQL file: `ecommerce_db.sql`.
