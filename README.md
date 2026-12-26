# Honkai Star Retail

A full-stack **Honkai: Star Rail** themed retail & inventory management application built with **Flutter** (Mobile & Web) and a layered **Node.js / Express + MySQL** REST API.

- **Live Mobile Demo (Netlify):** [https://honkai-star-retail.netlify.app](https://honkai-star-retail.netlify.app) *(renders inside an interactive phone frame on desktop, fullscreen on mobile devices)*

---

## Features

- **Customer Storefront**
  - Browse main catalogue (Resources & Light Cones) and limited-time Warp Event collections (`Firefly`, `Kafka`, `Jingliu`, `Aventurine`).
  - Real-time search, category filters, and detailed product views.
  - Shopping cart with stock validation and transactional checkout (**QRIS** & **Virtual Account**).
  - Profile management and customizable display settings (Dark/Light Celestial theme, font presets, typography scale, galaxy glow intensity, reduce motion, high contrast).
- **Admin Command Center (IPC Terminal)**
  - Role-gated inventory dashboard (`admin` JWT required) with live stats and low-stock alerts (`stock <= 5`).
  - Full CRUD for products (create, edit, delete, assign event tags, and pick artwork).
- **Authentication & Security**
  - Email/password registration & login with `bcrypt` password hashing and JWT bearer auth.
  - Google Sign-In support.
  - Atomic MySQL transactions on checkout so stock decrements and order creation never go out of sync.

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter (Dart 3), Provider, HTTP, SharedPreferences, Google Fonts, Lucide Icons |
| **Backend** | Node.js, Express 4, MySQL (`mysql2` connection pool), JWT (`jsonwebtoken`), `bcrypt` |
| **Database** | MySQL 8+ (auto-bootstrapped schema & idempotent product seeder) |

---

## Project Structure

```text
.
├── backend/                  # Express + MySQL REST API (layered architecture)
│   ├── bin/www               # Server entrypoint (runs schema init + seed on boot)
│   ├── config/env.js         # Centralized environment configuration
│   ├── controllers/          # Thin HTTP request/response handlers
│   ├── database/             # MySQL pool, schema bootstrap, seed & seed_items.json
│   ├── middleware/           # JWT authenticate, role guard, central error handler
│   ├── repositories/         # Isolated SQL data-access layer
│   ├── routes/               # Express route definitions mounted under /api
│   ├── services/             # Business rules, validation & DB transactions
│   ├── utils/                # ApiError, asyncHandler, JWT helpers
│   ├── .env.example          # Environment variable template
│   └── README.md             # Backend API documentation
├── frontend/                 # Flutter client (Android, iOS, Web, Desktop)
│   ├── assets/images/        # Game item icons, banners & UI visuals
│   ├── lib/
│   │   ├── api/              # HTTP client & build-time API configuration
│   │   ├── core/             # Theme, color palettes, typography & formatters
│   │   ├── data/             # Repository + offline fallback datasource
│   │   ├── models/           # Domain models (Item, UserAccount, AppSettings)
│   │   ├── providers/        # Provider state (Auth, Cart, Inventory, Settings)
│   │   ├── screens/          # Auth, User storefront & Admin dashboard screens
│   │   └── widgets/          # Shared Galaxy UI kit & product cards
│   ├── web/                  # Web entrypoint & PWA manifest
│   └── README.md             # Frontend documentation
├── .gitattributes
├── .gitignore
└── README.md
```

---

## Quick Start

### Prerequisites

- **Node.js** 18+ and **npm**
- **MySQL** 8+ running locally (default: `localhost:3306`)
- **Flutter SDK** 3.x (Dart `>=3.0.0 <4.0.0`)

### 1. Run the Backend

```bash
cd backend
cp .env.example .env    # Edit DB credentials & SECRET_KEY as needed
npm install
npm run dev             # Auto-creates DB, tables, demo accounts & 120 products
```

The API will listen on `http://localhost:3000/api` (health check: `GET /api/health`).

### 2. Run the Frontend

```bash
cd frontend
flutter pub get

# Local Web (defaults to http://localhost:3000)
flutter run -d chrome

# Android Emulator (defaults to http://10.0.2.2:3000)
flutter run -d android

# Custom / Deployed Backend URL
flutter run --dart-define=API_URL=https://your-backend-url.example.com
```

---

## Demo Accounts

Seeded automatically on first backend boot (also available as one-tap demo chips on the login screen):

| Role | Email | Password |
|---|---|---|
| **User** | `user@honkai.com` | `user123` |
| **Admin** | `admin@honkai.com` | `admin123` |

> Change default credentials and `SECRET_KEY` via `backend/.env` before deploying to production.

---

## API Overview

Base URL: `/api` — see [`backend/README.md`](backend/README.md) for full request/response details.

- **Health**: `GET /api/health`
- **Auth**: `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/google`, `PUT /api/auth/profile`
- **Products**: `GET /api/products` (`?event=<tag>`, `?all=true`), `GET /api/products/:id`, `POST / PUT / DELETE /api/products` *(admin)*
- **Orders**: `POST /api/orders/checkout`, `GET /api/orders` *(authenticated)*

---

## Deployment

### Frontend (Netlify — Flutter Web)
The web build automatically wraps itself inside a realistic smartphone chassis (`393×852`) on desktop browsers while switching to native fullscreen on mobile phones. When hosted without `API_URL`, it runs in **Hybrid Auto Demo Mode** so every feature (auth, catalogue, checkout, admin CRUD) works out of the box.

To rebuild and connect a live backend:
```bash
cd frontend
flutter build web --release --dart-define=API_URL=https://your-backend.onrender.com
```

### Backend (Render + Cloud MySQL)
A [`render.yaml`](render.yaml) blueprint is included for deploying `backend/` to Render. For managed MySQL providers (TiDB Cloud, Aiven, Railway), enable TLS and skip database creation via environment variables:
- `DB_SSL=true`
- `DB_SKIP_CREATE=true`

