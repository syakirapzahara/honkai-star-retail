# Honkai Star Retail — Backend API

A JSON REST API for the Honkai Star Retail Flutter application. Built with **Express + MySQL** using a clean **layered architecture** so each layer has a single responsibility.

## Architecture

```text
HTTP request
   │
routes/          URL + HTTP method + middleware (auth, role)
   │
controllers/     parse req, call service, send JSON response (thin)
   │
services/        business rules, input validation & DB transactions
   │
repositories/    the ONLY layer that executes SQL
   │
database/pool    one shared MySQL connection pool
```

Supporting modules:

- `config/env.js` — centralized, validated environment configuration.
- `middleware/` — `authenticate` (JWT Bearer), `requireRole` (role guard), `errorHandler` & `notFound`.
- `utils/` — `ApiError`, `asyncHandler`, and JWT `token` helpers.

## Design Highlights

- **Shared connection pool** — reuses connections safely across concurrent requests.
- **Database as source of truth** — products live in MySQL and are idempotently seeded from `database/seed_items.json`.
- **Transactional checkout** — stock deduction (`SELECT ... FOR UPDATE`) and order creation commit atomically or roll back completely.
- **Role-gated admin routes** — creating, updating, and deleting products require a valid `admin` JWT.

## Setup

```bash
cd backend
cp .env.example .env    # Configure MySQL credentials & SECRET_KEY
npm install
npm run seed            # Optional: manually create DB + tables + default accounts + products
npm run dev             # Development server with nodemon (or: npm start)
```

> The server also runs schema initialization and product seeding automatically on boot (`bin/www`).

## Environment Variables

Copy `.env.example` to `.env` (never commit `.env`):

| Variable | Description | Default |
|---|---|---|
| `NODE_ENV` | Runtime mode (`development` / `production`) | `development` |
| `PORT` | HTTP listening port | `3000` |
| `SECRET_KEY` | JWT signing secret *(required)* | — |
| `JWT_EXPIRES_IN` | JWT expiration duration | `1h` |
| `BCRYPT_ROUNDS` | bcrypt hashing cost factor | `10` |
| `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`, `DB_POOL_LIMIT` | MySQL connection settings | `localhost:3306` / `Honkai_Star_Retail` |
| `ADMIN_NAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `ADMIN_PHONE` | Default seeded admin account | `admin@honkai.com` / `admin123` |
| `DEMO_USER_NAME`, `DEMO_USER_EMAIL`, `DEMO_USER_PASSWORD` | Default seeded demo user account | `user@honkai.com` / `user123` |

## API Reference

Base path: `/api`

### Health
| Method | Path | Auth | Response |
|---|---|---|---|
| GET | `/health` | — | `{ status: "ok" }` |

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
| GET | `/` | — | Main shop items (`event_tag IS NULL`) |
| GET | `/?event=firefly` | — | Items for a specific event tag |
| GET | `/?all=true` | — | Full catalogue (used by Admin) |
| GET | `/:id` | — | Single product by ID |
| POST | `/` | Admin | Create product |
| PUT | `/:id` | Admin | Update product |
| DELETE | `/:id` | Admin | Delete product |

### Orders — `/api/orders`
| Method | Path | Auth | Body |
|---|---|---|---|
| POST | `/checkout` | Bearer | `{ items: [{ productId, quantity }], payment: "qris" \| "va" }` |
| GET | `/` | Bearer | Authenticated user's order history |

All responses are JSON. Success payloads are wrapped in `{ data }` (or `{ token, user }` for auth); errors return `{ message }` with the corresponding HTTP status code.
