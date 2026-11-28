# Flutter E-Commerce App

E-commerce mobile app built with Flutter as part of the Route Mobile Development Diploma. Work in progress.

## Features
- Splash, login and register screens with form validation
- Home screen with banner, categories and products
- Categories tab, product list and product details screens
- Cart screen

## Tech stack
- Flutter / Dart
- State management: `flutter_bloc` (Cubit)
- Networking: `dio` with the Route e-commerce API
- `flutter_screenutil`, `cached_network_image`, `shared_preferences`

## Project structure
```
lib/
  core/utils/          # colors, styles, theme, routes, validators, API constants
  features/
    auth/              # login, register, auth models
    commerce/          # repo, models, cubits, home, categories, products, cart
    common/            # shared widgets (buttons, text fields, loading, error)
    splash/
```

## Run
```bash
flutter pub get
flutter run
```
