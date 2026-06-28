# Aura — E-Commerce Clothing App

A production-quality Flutter e-commerce app built for portfolio and demonstration purposes. Designed to feel like a real product — not a template — with a strong focus on UI/UX craft, clean architecture, and thoughtful interactions.

> No real payments are processed. The checkout flow is fully simulated.

---

## Screenshots

| Home | Product Detail | Cart | Checkout |
|------|---------------|------|----------|
| Editorial layout with varied sections | Image gallery, variants, reviews | Swipe to remove, live totals | 3-step flow with card preview |

---

## Features

### Screens
- **Splash** — Animated logo with scale + fade entrance
- **Onboarding** — 3-page full-bleed with smooth page transitions
- **Home** — Editorial layout: featured banner, category strip, new arrivals, featured drop card, product grids, promo section, recently viewed
- **Search** — Live search with history, suggestions, and category browse
- **Category listing** — Per-category product grid
- **Product detail** — Image gallery (swipeable), size/color selectors, quantity picker, animated add-to-cart, floating bar on scroll, reviews
- **Wishlist** — Grid with heart toggle animation, clear confirmation
- **Cart** — Swipe-to-delete, inline quantity editor, free shipping threshold
- **Checkout** — 3-step flow (Shipping → Payment → Review) with card preview widget
- **Confirmation** — Animated success state with order summary
- **Profile** — Stats, recent orders, settings toggle
- **Order history** — Status badges, item previews, track/reorder actions
- **Settings** — Dark mode toggle, notification preferences, account options

### Design
- Premium monochromatic palette — warm off-white + near-black, no gradients
- Inter typeface with precise weight and spacing hierarchy
- Consistent 8pt spacing system
- Full dark mode and light mode support
- Subtle shadows and minimal border radius — tactile without being overdone

### Interactions & Animations
- Hero transitions on product images
- Animated wishlist heart (scale + color fill)
- Add-to-cart button state transition with success feedback
- Shimmer skeleton loaders before content appears
- Pull-to-refresh on home feed
- Floating checkout bar that slides in on product detail scroll
- Haptic feedback throughout
- Smooth bottom navigation with press scale animation

---

## Tech Stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter 3.46 / Dart 3.13 |
| State management | [flutter_riverpod](https://riverpod.dev/) — `Notifier` + `FutureProvider` |
| Navigation | [go_router](https://pub.dev/packages/go_router) |
| Images | [cached_network_image](https://pub.dev/packages/cached_network_image) + Unsplash |
| Animations | [flutter_animate](https://pub.dev/packages/flutter_animate) |
| Skeleton loaders | [shimmer](https://pub.dev/packages/shimmer) |
| Fonts | [google_fonts](https://pub.dev/packages/google_fonts) — Inter |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/      # Spacing scale
│   ├── theme/          # Colors, typography, ThemeData (light + dark)
│   └── utils/          # Extensions, haptic helper
├── data/
│   ├── models/         # Product, CartItem, Order, Review
│   └── mock/           # 30 realistic products across 6 categories
└── presentation/
    ├── providers/       # Cart, wishlist, search, orders, recently viewed
    ├── screens/         # One folder per screen
    └── widgets/         # Shared: ProductCard, SkeletonCard, StarRating
```

---

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

Requires Flutter 3.16+ and Dart 3.0+.

---

## Mock Data

The app ships with 30 products across 6 categories:

| Category | Brands | Products |
|----------|--------|----------|
| New In | Aura Studio, Forma, Haus, Boreal | 6 |
| Clothing | Aura Studio | 6 |
| Shoes | Forma | 4 |
| Accessories | Meridian | 5 |
| Home | Haus | 5 |
| Beauty | Boreal | 4 |

All product images are sourced from [Unsplash](https://unsplash.com) via CDN URL.
