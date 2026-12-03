# Honkai Star Retail — Backend API

A JSON REST API for the Flutter shop app. Built with Express + MySQL using a
standard **layered architecture** so each file has one job.

## Architecture

```
HTTP request
   │
routes/          URL + method + which middleware runs (auth, role)
   │
controllers/     read req, call a service, send the response (thin)
   │
services/        business rules + validation (no req/res, easy to test)
   │
repositories/    the ONLY place that writes SQL
   │
database/pool    one shared MySQL connection pool
```

Supporting folders:

- `config/env.js` — all environment variables, validated in one place.
- `middleware/` — `authenticate` (JWT), `requireRole` (admin gate), `errorHandler`.
- `utils/` — `ApiError`, `asyncHandler` (forwards async errors), `token` (JWT).

## Why it is built this way

- **Pool, not a single connection** — survives dropped sockets, handles
  concurrent requests. Standard for production Node.
- **Response bug fixed** — the old code sent `200 OK` before the DB finished.
  Now every response is sent only after the query resolves (async/await).
- **Products live in the database** — they used to be hard-coded inside the
  Flutter app, so admin edits were lost on restart. Now `products` is the
  single source of truth, seeded once from `database/seed_items.json`.
- **Checkout is a transaction** — stock is decremented and the order is written
  together; if anything fails, the whole thing rolls back. No lost stock.
- **Admin routes are role-gated** — create / update / delete products require a
  valid token whose `role` is `admin`.

## Setup

```bash
cd backend
npm install
# Make sure MySQL is running on localhost:3306 (config in .env)
npm run seed     # creates DB + tables + default admin + 120 products
npm run dev      # or: npm start
```

The server also runs schema + seed automatically on boot (`bin/www`).

## Environment (.env)

See `.env`. Key values: `SECRET_KEY`, `DB_*`, `ADMIN_*`.
Default admin: `admin@honkai.com` / `admin123` (change in production).

## API

Base path: `/api`

### Auth — `/api/auth`
| Method | Path | Auth | Body |
|---|---|---|---|
| POST | `/register` | — | `{ name, email, password, phone }` |
| POST | `/login` | — | `{ email, password }` → `{ token, user }` |
| POST | `/google` | — | `{ email, name }` → `{ token, user }` |
| PUT | `/profile` | Bearer | `{ name, email }` |

### Products — `/api/products`
| Method | Path | Auth | Notes |
|---|---|---|---|
| GET | `/` | — | main shop items |
| GET | `/?event=firefly` | — | items for one event |
| GET | `/?all=true` | — | everything |
| GET | `/:id` | — | one product |
| POST | `/` | admin | create |
| PUT | `/:id` | admin | update |
| DELETE | `/:id` | admin | delete |

### Orders — `/api/orders`
| Method | Path | Auth | Body |
|---|---|---|---|
| POST | `/checkout` | Bearer | `{ items: [{ productId, quantity }], payment }` |
| GET | `/` | Bearer | current user's order history |

All responses are JSON. Success data is under `data`; errors are
`{ message }` with the right HTTP status.
