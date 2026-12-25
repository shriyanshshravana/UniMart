# UniMart – Your Campus Marketplace

![Flutter](https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14.3-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/Release-v1.0.0-6246EA)
![Mode](https://img.shields.io/badge/Backend-Frontend%20Demo-77778B)

**UniMart** is a student-focused mobile marketplace built with Flutter and Material Design 3. Designed exclusively for college campus communities, it lets students buy, sell, exchange, rent, and borrow textbooks, electronics, calculators, notes, hostel essentials, and more through a clean, modern interface powered by local sample data.

---

## Download UniMart

[![Download Android APK](https://img.shields.io/badge/Download-Android%20APK%20v1.0.0-6246EA?style=for-the-badge&logo=android&logoColor=white)](https://github.com/shriyanshshravana/UniMart/releases/download/v1.0.0/app-release.apk)

Click the button above to download **`app-release.apk` (54.3 MB)** directly, or view release notes on the [v1.0.0 Release Page](https://github.com/shriyanshshravana/UniMart/releases/tag/v1.0.0).

> You can also build the APK locally in minutes using the commands in [Build APK Yourself](#build-apk-yourself).

---

## Table of Contents

- [Screenshots](#screenshots)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Application Architecture](#application-architecture)
- [Getting Started](#getting-started)
- [Build APK Yourself](#build-apk-yourself)
- [Demo Information](#demo-information)
- [Limitations](#limitations)
- [Future Improvements](#future-improvements)
- [Contributing](#contributing)
- [License](#license)
- [Author](#author)

---

## Screenshots

Screenshots will be added soon.

| Home Dashboard | Explore & Categories | Product Details | Wishlist |
| :---: | :---: | :---: | :---: |
| *Coming soon* | *Coming soon* | *Coming soon* | *Coming soon* |

| Sell Product | Chat & Negotiation | Exchange & Barter | Dark Mode |
| :---: | :---: | :---: | :---: |
| *Coming soon* | *Coming soon* | *Coming soon* | *Coming soon* |

---

## Features

All screens are implemented as interactive frontend workflows backed by local Riverpod state and `SharedPreferences`:

- **Discovery & Home Dashboard:** Greeting header, campus indicator, quick shortcuts (Exchange, Rent, AI Tools, Wishlist), promotional deals banner, 13 campus categories, Recently Listed, Trending, Budget-Friendly Finds, and Recommended grid.
- **Explore, Categories & Campus Deals:** Full 13-category grid with dynamic product counts, list/grid view toggle, and discounted deals showcase.
- **Smart Search & Advanced Filters:** Case-insensitive search, recent & popular search chips, price range slider, min/max price inputs, condition & category filters, and sorting (Newest, Price Low-to-High, Price High-to-Low, Most Popular).
- **Product Details:** Multi-image carousel, discount & condition badges, specifications table, seller info card, Make an Offer dialog, Wishlist toggle, Similar Products, and More from This Seller.
- **Sell, Edit & Manage Listings:** Full listing form with validation, local gallery picker (`image_picker`) with fallback placeholder images, Edit Product, Delete confirmation dialog, and status controls (`Available`, `Reserved`, `Sold`).
- **Wishlist:** Dedicated two-column responsive wishlist grid with instant add/remove updates and empty state handling.
- **Demo Authentication UI:** Login, Registration, Forgot Password, and one-tap Demo Account Selection screens with local session persistence.
- **Seller & Personal Profiles:** Initial-letter circular avatars (`UserAvatar`, zero profile photos), verified badges, follow/unfollow toggle, dynamic ratings/reviews, Edit Profile, and personal dashboard with live computed stats.
- **Chat & Simulated Messaging:** Conversation list with unread badges and product thumbnails, individual messaging screen, offer bubbles, meetup attachment demo, auto-scroll, and simulated 1-second automatic seller replies.
- **Exchange & Barter:** Browse swap listings, publish new exchange listings, inspect proposed swaps, and accept/reject requests locally.
- **Rent & Borrow:** Category filters, rent vs. free borrow listings, booking screen with live date/duration cost calculation, and interactive request management (`Accept`, `Reject`, `Mark Returned`).
- **Orders & Payment Gateway Demo:** Purchase confirmation screen, `Requests` / `Sales` / `Completed` tabs, order timeline, simulated checkout supporting UPI / Card / Net Banking / Wallet, coupon codes, and Success / Failed / Cancelled receipt flows.
- **Reviews & Ratings:** Star rating distribution bars, review submission with validation, and dynamic seller average rating recalculation.
- **Notifications:** Unread indicators, Mark All as Read, and deep navigation to related chats, orders, products, exchanges, and rentals.
- **Student Verification Demo:** Simulated college email and ID card upload flow that activates the verified badge locally.
- **Admin Dashboard Demo:** Overview stats, user verification/suspend controls, listing removal, reported products, complaints, and suspicious account review.
- **AI Smart Tools Demo:** Simulated local Price Suggestion, Description Generator, and Image-Based Categorisation tools.
- **Dark Mode, Empty States & Skeletons:** Complete light/dark Material 3 theme, edge-to-edge SafeArea handling, reusable empty states, and animated skeleton loaders.

---

## Technology Stack

| Layer | Package / Technology | Version |
| --- | --- | --- |
| Framework | Flutter (`stable`) | `3.50.3` |
| Language | Dart | `3.14.3` |
| Design System | `material_ui` (Material Design 3) | `^1.1.0` |
| State Management | `flutter_riverpod` | `^3.5.0` |
| Typography | `google_fonts` (Inter) | `^9.0.0` |
| Local Persistence | `shared_preferences` | `^2.5.6` |
| Image Selection | `image_picker` | `^1.2.4` |
| Formatting | `intl` (INR currency & dates) | `^0.20.3` |
| Icons | `cupertino_icons` + Material Icons | `^1.0.8` |
| Linting | `flutter_lints` | `^6.0.0` |

---

## Project Structure

```text
UniMart/
├── android/                  # Android platform project & Gradle configuration
├── ios/                      # iOS platform project
├── lib/
│   ├── main.dart             # App entrypoint & SharedPreferences bootstrap
│   ├── app/
│   │   ├── app.dart          # MaterialApp, named routing & system UI overlay
│   │   ├── routes.dart       # Centralized route name constants
│   │   └── theme/            # Color tokens, typography & light/dark themes
│   ├── core/
│   │   ├── constants/        # Spacing, radii, demo defaults & preference keys
│   │   ├── utils/            # Currency, date & discount formatters
│   │   └── widgets/          # Buttons, badges, dialogs, empty states & skeletons
│   ├── data/
│   │   ├── models/           # Immutable domain models
│   │   ├── dummy_data/       # Sample users, 13 categories, 26 products & mock data
│   │   └── state/            # Riverpod 3.x Notifiers & providers
│   ├── shared/
│   │   ├── navigation/       # Persistent 5-tab MainShell bottom navigation
│   │   └── widgets/          # ProductCard, CategoryCard, SellerInfoCard, UserAvatar
│   └── features/
│       ├── admin/            # Admin dashboard demo
│       ├── ai_features/      # Simulated AI helper tools
│       ├── auth/             # Demo login, register, reset & account selector
│       ├── categories/       # Category grid & filtered listings
│       ├── chat/             # Chat list & messaging with demo auto-reply
│       ├── dashboard/        # Personal stats & recent activity dashboard
│       ├── exchange/         # Exchange & barter dashboard, form & requests
│       ├── explore/          # Marketplace discovery feed
│       ├── home/             # Splash screen, home dashboard & campus deals
│       ├── notifications/    # Local notification center
│       ├── orders/           # Confirmation, payment demo, orders & timeline
│       ├── products/         # Product details & My Listings management
│       ├── profile/          # My Profile, Edit Profile & Seller Profile
│       ├── rentals/          # Rent & borrow dashboard, details & booking
│       ├── reviews/          # Ratings breakdown & review form
│       ├── search/           # Smart search & advanced filters
│       ├── sell/             # Add & edit product forms
│       ├── settings/         # Dark mode, notifications, privacy & logout
│       ├── verification/     # Simulated student ID verification
│       └── wishlist/         # Saved products grid
├── test/
│   └── widget_test.dart      # Automated widget, state & SafeArea tests
├── pubspec.yaml
└── README.md
```

---

## Application Architecture

UniMart uses a **feature-based layered architecture**:

- **Presentation (`lib/features/`, `lib/shared/`):** Stateless and Consumer widgets focused on UI, responsive layout (`SafeArea`, `Expanded`, `mainAxisExtent`), and navigation.
- **State (`lib/data/state/`):** Riverpod 3.x `Notifier` / `NotifierProvider` classes manage products, wishlist, recent searches, chats, exchanges, rentals, orders, reviews, notifications, theme mode, demo auth session, and profile edits.
- **Local Persistence (`SharedPreferences`):** Lightweight user preferences (dark mode, wishlist IDs, recent searches, followed sellers, profile fields, verification status, demo login session, and settings) persist locally across restarts.
- **Navigation (`lib/app/routes.dart`, `lib/app/app.dart`):** Named routes via `onGenerateRoute` with subtle fade/slide transitions, while `MainShell` preserves tab state across Home, Explore, Sell, Chat, and Profile using `IndexedStack`.

---

## Getting Started

### Prerequisites

- **Flutter SDK** (`3.50.3` or compatible)
- **Dart SDK** (`3.14.3` or compatible)
- **Android Studio** or VS Code with Flutter & Dart extensions
- **Android SDK** (API 36+) and an emulator or physical Android device

### Installation

```bash
git clone https://github.com/shriyanshshravana/UniMart.git
cd UniMart
flutter pub get
flutter run
```

### Run Verification Checks

```bash
flutter analyze
flutter test
```

---

## Build APK Yourself

Generate a standalone Android release APK:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Generated APK location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

For smaller architecture-specific APKs:

```bash
flutter build apk --release --split-per-abi
```

---

## Demo Information

This application uses local sample data and simulated client-side flows:

- **Demo Login Email:** `shriyansh@unimart.demo`
- **Demo Password:** `demo123`
- **Demo Coupon Codes (Payment Demo):** `CAMPUS10`, `UNIMART10`, `STUDENT50`
- **Simulated Chat Reply:** Any non-empty message sent in a conversation automatically receives the demo seller reply `"Thanks for purchasing this product"` after ~1 second.
- **Sample Data:** Includes 26 campus products priced in INR (₹), 13 categories, 7 student profiles using initial-letter avatars, 5 chat conversations, 10 notifications, exchange listings, rental/borrow items, orders, and reviews.

---

## Limitations

- **Frontend-only demo:** There is no backend server, database, REST API, Firebase integration, or cloud storage.
- **Simulated authentication:** Login, registration, password reset, and student verification run purely locally.
- **Simulated payments:** The checkout screen demonstrates payment UI flows and generates local transaction IDs without processing real money or payment credentials.
- **Simulated messaging & AI tools:** Chat replies and AI helper outputs are generated locally in-app.
- **Release signing:** The Android release build currently uses debug signing keys for demo distribution (`android/app/build.gradle.kts`). Replace with a proper release keystore before publishing to a store.
- **Network images:** Sample product photos load from royalty-free Unsplash URLs (with category-tinted fallback placeholders when offline).

---

## Future Improvements

Planned enhancements (not yet implemented):

- Real backend API and cloud database integration
- Verified college email / SSO student authentication
- Real-time messaging with WebSockets and push notifications
- Live payment gateway integration with escrow/order verification
- Cloud image upload and compression for user listings
- Machine learning powered pricing and personalized recommendations
- Proper Play Store release signing configuration and automated CI/CD

---

## Contributing

Contributions, bug reports, and UI suggestions are welcome:

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make your changes and verify with `flutter analyze` and `flutter test`.
4. Commit your changes: `git commit -m "Add your feature"`
5. Push to your fork and open a Pull Request.

---

## License

No license file is currently specified in this repository. Reuse, redistribution, or modification permissions should not be assumed without explicit permission from the repository owner.

---

## Author

**Shriyansh Shravana**  
Repository: [https://github.com/shriyanshshravana/UniMart](https://github.com/shriyanshshravana/UniMart)
