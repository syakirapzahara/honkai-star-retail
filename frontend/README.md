# Honkai Star Retail — Flutter Frontend

Mobile-first Flutter client for the Honkai Star Retail storefront and IPC Admin terminal. Supports Android, iOS, Web, and Desktop targets.

## Architecture

```text
lib/
├── api/           # ApiConfig (--dart-define support) & typed HTTP client
├── core/          # AppColors, AppTheme, AppFonts, CurrencyFormatter
├── data/          # InventoryRepository (API-first with offline fallback)
├── models/        # Item, UserAccount, AppSettings
├── providers/     # AuthProvider, CartProvider, InventoryProvider, SettingsProvider
├── screens/
│   ├── auth/      # Login & Registration flows
│   ├── user/      # Storefront, Event collections, Cart, Checkout (QRIS/VA), Profile & Settings
│   └── admin/     # IPC Dashboard, Add/Edit Resource, Low Stock Alerts
└── widgets/       # Shared Galaxy UI components & product cards
```

## Getting Started

```bash
cd frontend
flutter pub get
flutter run -d chrome      # Web (defaults to http://localhost:3000)
flutter run -d android     # Android emulator (defaults to http://10.0.2.2:3000)
```

## Build-Time Configuration

Configure the backend API URL and optional Google Sign-In client ID via `--dart-define` without modifying source code:

```bash
flutter build web \
  --dart-define=API_URL=https://your-backend.example.com \
  --dart-define=GOOGLE_CLIENT_ID=your-oauth-client-id.apps.googleusercontent.com
```

Default `API_URL` when omitted:
- **Android**: `http://10.0.2.2:3000`
- **Web / Desktop / iOS**: `http://localhost:3000`
