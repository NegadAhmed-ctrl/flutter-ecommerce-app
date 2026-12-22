# Route E-Commerce

A Flutter shopping app connected to a live REST API: sign in, browse categories, search, save favourites and manage a cart.

| Home | Categories | Products | Details |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.webp" width="200" alt="Home screen"> | <img src="docs/screenshots/categories.webp" width="200" alt="Categories screen"> | <img src="docs/screenshots/products.webp" width="200" alt="Product list"> | <img src="docs/screenshots/details.webp" width="200" alt="Product details"> |

| Cart | Wishlist | Search |
|:---:|:---:|:---:|
| <img src="docs/screenshots/cart.webp" width="200" alt="Cart screen"> | <img src="docs/screenshots/wishlist.webp" width="200" alt="Wishlist screen"> | <img src="docs/screenshots/search.webp" width="200" alt="Search results"> |

## Features

- Register, log in and stay signed in between launches
- Categories, subcategories and product lists from the API
- Product details with an image gallery, discount price and quantity
- Cart stored on the user's account, with a live count badge
- Wishlist hearts that stay in sync on every screen
- Search by product title or category
- Account page: edit name, email and phone, and log out

## Tech stack

Flutter · Dart · flutter_bloc (Cubit) · Dio · shared_preferences · cached_network_image · flutter_screenutil

## How it is built

```
UI  ->  Cubit  ->  Repository  ->  REST API
```

Screens only draw states. Cubits hold the logic, and repositories are the only classes that talk to the API.

```
lib/
  core/
    network/      one shared Dio client
    utils/        colors, styles, icons, cache, session, validators
  features/
    auth/  commerce/  cart/  wishlist/  search/  account/  splash/
    common/       shared widgets
```

## Problems worth a look

- **Expired sessions.** An interceptor adds the token to each request. A 401 logs the user out only if that request carried the current token, so a wrong password stays a normal error and several failed requests cause one logout. ([api_client.dart](lib/core/network/api_client.dart))
- **Instant wishlist.** A heart changes on tap and goes back if the request fails. Repeated taps on the same product are ignored while its request runs, and late responses cannot overwrite newer changes. ([wishlist_cubit.dart](lib/features/wishlist/ui/cubit/wishlist_cubit.dart))
- **Fast category switching.** Responses for a category that is no longer selected are dropped. ([subcategories_cubit.dart](lib/features/commerce/ui/cubit/subcategories_cubit.dart))
- **Discounts in the cart.** The cart endpoint returns only the original price, so the app loads each product's discounted price once and calculates the total from it. ([cart_repo.dart](lib/features/cart/data/cart_repo.dart))

## Run it

```bash
flutter pub get
flutter run
```

Tests: `flutter test`

## Not built yet

- Checkout and payment
- Password reset, password change and addresses
- Pagination in the product list

## Credits

Built as a training project for the Route Academy mobile diploma. The UI design and the API are by Route Academy; the Flutter implementation is mine, written with help from Claude Code.
