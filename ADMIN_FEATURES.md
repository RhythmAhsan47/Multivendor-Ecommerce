# Admin panel feature checklist

The Flask admin panel is available at `/admin` after an admin signs in.

- Overview dashboard with user, buyer, seller, product, order, revenue and pending-seller totals.
- Category creation, renaming, activation/deactivation, and safe deletion checks.
- User/buyer listing, activation/deactivation, and safe deletion checks.
- Seller application approval, restriction, and removal.
- Product visibility moderation without destroying order history.
- Product variant creation, SKU/price/stock editing, activation/deactivation, deletion, and variant activity history.
- Order search by order number, ID, customer or email; order item breakdown; status updates.
- Coupon creation, activation/deactivation and deletion.
- Review and message moderation/deletion.
- Marketplace analytics and top-product sales totals.
- Orphan-record health checks and cleanup.
- Admin activity audit log with an option to clear it.

All added admin tables start empty. The panel works with the Flask storefront's `app_*` tables. The original MySQL schema is preserved in the SQL import file and is also empty of preloaded user/product records.
