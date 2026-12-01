# ☕ Atelier Roast — Coffee Shop & POS System

A full-featured **Flutter** Point of Sale (POS) & Customer Ordering application built with **BLoC / Cubit** state management and **Firebase Cloud Firestore** for real-time synchronization between customers and baristas.

---

## ✨ Key Features

### 📱 Customer Experience
- **Splash Screen**: Animated loading progress with seamless navigation.
- **Interactive Menu**:
  - Real-time products & categories synced from Firebase Firestore (`Coffee`, `Hot Drinks`, `Cold Drinks`, `Pastries`).
  - Instant search bar & category pill filtering.
- **Dynamic Item Customizer**:
  - Displays product-specific modifier groups (`Cup Size`, `Milk Base`, `Bag Weight`, etc.) configured per product in Firestore.
  - Live price calculation & special barista instructions (`0/120` chars).
- **Cart & Checkout**:
  - Add/remove items, adjust quantities, and auto-calculate subtotal & 5% tax.
  - Promo code support (e.g., `ROAST10` for 10% off).
  - Payment options at pickup: **Card at Counter (Visa / Mastercard)** or **Cash at Counter**.
- **Live Order Tracking & QR Code**:
  - Sequential order codes (`#A-248`, `#A-249`, ...) generated atomically via Firestore Transactions.
  - Scannable **QR Code** (`qr_flutter`) for fast cashier lookup.
  - Real-time preparation timeline (`Order Received` → `Preparing` → `Ready for Pickup`).
- **Bilingual Support (English & Arabic)**:
  - Instant `EN / عربي` language toggle with full `LTR / RTL` layout switching.

---

### 🧑‍🍳 Staff POS Dashboard (Role-Based Access)
Accessible via the **Staff POS** tab in the bottom navigation bar using **Barista Passkey** (4-digit PIN authentication loaded from Firestore `staff` collection):

- **Staff Permission Levels**:
  - **Level 3 — Lead Barista / Manager**: Full access (`Terminal`, `Live Queue` with Decline, `Stock` with Add New Product, `Sales Reports`).
  - **Level 2 — Brew Bar**: `Terminal`, `Live Queue` (Accept / Mark Ready), `Stock` (Toggle availability).
  - **Level 1 — Pastry / Junior**: `Terminal` & `Live Queue` (Accept / Mark Ready).
- **POS Terminal Dashboard**: Live metrics (Total Orders, Gross Revenue, Pending Queue, In Preparation, Fulfilled) & recent activity.
- **POS Register (`+ New Order`)**: Fast counter order creation directly from the staff panel.
- **Camera QR Scanner (`mobile_scanner`)**: Scan customer order QR codes to jump straight to the **Order Expedite** screen.
- **Order Expedite Station**: Item-by-item kitchen fulfillment checklist, customer notes, status updates, and payment summary.
- **Menu & 86'd Stock Management**: Real-time `In Stock / Out of Stock` toggles synced with the customer menu, plus **Add New Product** with custom modifier groups, terroir specs, and profit margin calculator.
- **Sales & Performance Reports**: Live gross sales, average order value, top sellers, and Card vs. Cash breakdown.

---

## 🛠️ Tech Stack

- **Framework**: Flutter (Dart)
- **State Management**: `flutter_bloc` (Cubit)
- **Backend & Database**: `firebase_core`, `cloud_firestore`
- **QR Code**: `qr_flutter` (generation), `mobile_scanner` (camera scanning)
- **UI & Assets**: `google_fonts`, `flutter_svg`

---

## 📁 Project Structure

```text
lib/
├── core/
│   └── localization/
│       └── locale_cubit.dart        # EN / AR translations & RTL/LTR state
├── feature/
│   ├── appbar/                      # Custom app bar
│   ├── barista_passkey/             # Staff PIN login & Firestore auth
│   ├── cart_screen/                 # Cart state & UI
│   ├── checkout_screen/             # Checkout & payment selection
│   ├── home_screen/                 # Main navigation shell
│   ├── item_customizer/             # Dynamic product modifier screen
│   ├── menu_screen/                 # Customer menu, search & categories
│   ├── navbar/                      # Bottom navigation bar & cubit
│   ├── orders_screen/               # Live order tracking & QR code
│   ├── splash_screen/               # Initial splash screen
│   └── staff_pos/                   # POS Dashboard, Queue, Expedite, Stock, Reports, Scanner
├── app.dart                         # App root & MultiBlocProvider
├── firebase_options.dart            # Firebase configuration
└── main.dart                        # Entry point
```

---

## 🔥 Firestore Collections

| Collection | Purpose |
| :--- | :--- |
| `products` | Menu items, prices, images, availability (`isAvailable`), and `modifierGroups` |
| `categories` | Ordered menu categories (`Coffee`, `Hot Drinks`, `Cold Drinks`, `Pastries`) |
| `orders` | Live customer & POS orders with items, totals, status (`new`, `preparing`, `ready`) |
| `counters` | Atomic sequential order numbering (`counters/orders.lastOrderNumber`) |
| `staff` | Staff profiles, roles, 4-digit PINs, and permission levels (`1`, `2`, `3`) |

---

## 🔐 Demo Staff Credentials

| Name | Role | Level | PIN |
| :--- | :--- | :---: | :---: |
| **Maya S.** | Lead Barista | 3 | `1234` |
| **Leo K.** | Brew Bar | 2 | `2222` |
| **Elena R.** | Pastry | 1 | `3333` |

---

## 🚀 Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/Notch99/POS.git
   cd POS
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```
