# StoreApp

Modern bookstore-style Ruby on Rails app with products, search (name/description/price), cart, checkout/orders, and admin management.

## Requirements
- Ruby 3.3 (see `.ruby-version`)
- Bundler
- SQLite (default)

## Setup
```bash
bundle install
bin/rails db:setup  # create, migrate, seed
```

Seeded admin:
- Username: `admin`
- Password: `password`

## Running
```bash
bin/rails server
# open http://localhost:3000
```

## Features
- Product catalog with pagination and product detail pages (images, description, price).
- Search by name/description; price search supported (numeric query, `min_price`, `max_price`).
- Shopping cart with quantity controls and remove (shoppers only); checkout creates orders.
- Orders: show/history; admins see all orders, shoppers see their own.
- Admin auth: manage products (CRUD), view all orders.
- Order management for admins:
  - Statuses: `pending`, `placed`, `completed`, `cancelled`.
  - Filter/sort orders by status/date/total on index.
  - Update status on show page; “Mark Completed” and “Cancel” available unless already completed/cancelled.
- Admin shopping is blocked: cart/add-to-cart hidden and routes guarded.

## Notes
- If you previously had a `stock` column, ensure `bin/rails db:migrate` has been run to drop it.
- Tests are not included by default; add and run with `bin/rails test` if needed.
