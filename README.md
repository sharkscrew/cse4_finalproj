# Military Inventory System — Flutter App

Flutter client for the Military Inventory System, matching the dark-themed React UI.

## Prerequisites

- Flutter SDK 3.12+
- Military Inventory API running (`MilitaryInventorySystem/server`)

## Backend Setup

```bash
cd c:/xampp/htdocs/MilitaryInventorySystem/server
composer install
cp .env.example .env   # configure MySQL
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

## Flutter Setup

```bash
cd c:/xampp/htdocs/cse_finalproj
flutter pub get
flutter run
```

`.env` configuration:

```
API_URL=http://127.0.0.1:8000
APP_NAME=Military Inventory System
```

## Login

| Username | Password     |
|----------|--------------|
| admin123 | password123  |

## Screens

- **Login** — dark card with green accent
- **Dashboard** — inventory status cards + stock by category donut chart
- **Inventory** — list, filter, add/edit/delete items
- **Stock** — record movements + transaction history

## API

Uses `MilitaryInventorySystem` Laravel API at `/api/dashboard`, `/api/inventory-items`, `/api/categories`, `/api/stock-transactions`.
