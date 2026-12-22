# Route E-Commerce App (Flutter)

Final project of the Route Academy diploma. I am a student: the goal is that I understand the code, not only that it works.

## How to work with me
- Reply in Egyptian Arabic (Arabic script) or English. Never Franco-Arab. English technical terms are fine.
- One stage at a time. Do not start the next stage until I say so.
- You only implement. I get the explanation in a separate chat, so do not write tutorials. When done, reply with: files created or changed (one line each), anything that differs from what I asked, and how to test it.
- Follow the class, method and file names I give you exactly, so the code matches the explanation I read.
- Read only the files the current stage needs.
- Before building a screen, read the "Shared" section and that screen's section in `DESIGN.md`.
- Run `flutter analyze` after each stage and fix what it reports in the files you touched.
- Do not add packages or change the folder structure beyond what `STAGES.md` says without asking.

## Stack and structure
- flutter_bloc (Cubit), dio, shared_preferences, cached_network_image, flutter_screenutil (designSize 430x932), equatable, auto_size_text, iconsax_plus (icons). Poppins is bundled in `assets/fonts` (400, 500, 700); google_fonts was removed so the font works offline.
- `lib/core/utils`: colors, styles, routes, validators, api constants, toast, dialogs
- `lib/features/common`: shared widgets
- `lib/features/<feature>/data` (models + repo), `lib/features/<feature>/ui` (screens), `ui/cubit` (cubit + state)
- States are `Initial / Loading / Success / Error` classes. Follow `products_cubit.dart` and `commerce_repo.dart` as the pattern.

## API
- Base URL: https://ecommerce.routemisr.com/api/v1
- Protected endpoints (cart, wishlist): send the token in a header named `token`, not `Authorization: Bearer`. Check each endpoint's real response before writing its model.

## Current state
All 6 stages are done.
- Auth: Login/Register on the API. `CacheHelper` saves the token, name, email, and phone (phone only after register or an update; never the password). Splash: token -> Home, otherwise Login.
- `ApiClient`: one Dio, adds the `token` header, `errorMessage()`. A 401 on a request that carried the current token calls `SessionManager.logout(message: 'Please login again')` once. A 401 without a token (wrong password on signin) stays a normal error.
- `SessionManager` (`core/utils/session_manager.dart`): `navigatorKey` on MaterialApp; `logout()` clears all user data, resets CartCubit and WishlistCubit, and goes to Login with no back stack.
- Home: banner, categories, Electronics products. `MainHeader` (logo, search opens SearchScreen, cart icon) in Home, Categories, Product list, Wishlist.
- Categories tab: real categories + subcategories (`/subcategories?category=`). Tile opens ProductListScreen filtered by subcategory; "Shop Now" opens all products of the category.
- ProductListScreen and ProductDetailsScreen: real data, opened with `MaterialPageRoute`.
- Cart (`features/cart`): prices and total after discount (see Known bugs). Cart and Wishlist (`features/wishlist`): cubits above MaterialApp, loaded when Home opens, both have `reset()`. `FavoriteButton` is the only heart. `addToCartWithToast` is shared.
- Account tab (`features/account`): name, email, phone from the cache ("Not available" if missing), editable through PUT /users/updateMe (only the changed field). Password and address show "Coming soon". Logout with confirmation.
- Search (`features/search`): loads all product pages once, filters by title and category name in the app, 300 ms debounce. Opened from MainHeader and the search icons in Details and Cart.
- Tests: `test/widget_test.dart` tests `AppValidators`.
- UI (Figma pass): all icons come from `AppIcons` (`core/utils/app_icons.dart`, iconsax_plus: Linear outlined, Bold only for selected items). Text sizes in `AppStyles`: `appBarTitle` 20, `sectionTitle` 18 (section titles, product name, price), `button` 20, `body`/`bodyLarge` 14/16, `muted`, `oldPrice`. `BackAppBar` is the shared app bar for Details and Cart. `HorizontalItemCard` holds the title + action (trash/heart) row for Cart and Wishlist.
- Categories: banner = category image with a dark gradient; subcategory tiles show the first product's `imageCover` (one products request per category, cached in `SubcategoriesCubit`), otherwise `AppIcons.forCategory`.
- Finishing pass: `CartIconButton` (`features/common/widgets`) is the only cart icon (MainHeader + BackAppBar), with a count badge from CartCubit, hidden at 0. Check Out / Add to cart buttons fill the width (`Expanded`), Check Out uses a plain → arrow. The app name on the phone is "Route" (Android label, iOS CFBundleDisplayName); the package name is unchanged.
- Do not use `phosphor_flutter`: version 2.1.0 does not compile on Flutter 3.44 (`IconData` is final), and `flutter analyze` does not show it. Run `flutter test` or a build after adding a package.

## Known bugs
- Cart price: the `/cart` response and its `totalCartPrice` use the original price, without the discount. The app shows `priceAfterDiscount` (loaded from `GET /products/{id}`) and calculates the total itself. **Check this again when Check Out is built: the server may charge the original price.**
- Some products return `priceAfterDiscount: 0`; `ProductModel.hasDiscount` treats only `0 < priceAfterDiscount < price` as a discount.
- `/wishlist` returns `images` as bare file names (`1680400287765-1.jpeg`); `ProductModel.fromJson` adds `ApiConstants.productImagesUrl` in front of any image without `http`.
- `/categories/{id}/subcategories` returns Men's Fashion's 2 subcategories for every id (API bug). Use `/subcategories?category={id}`.

## Stages
Details for each stage are in `STAGES.md`; read only the one I name.
- [x] 1. Auth: AuthRepo + AuthCubit, CacheHelper for the token, Login/Register on the API, Splash decides Login or Home
- [x] 2. Categories tab: real categories + subcategories
- [x] 3. Products list + Product details with the tapped product
- [x] 4. Cart: add, remove, change quantity, real total
- [x] 5. Wishlist
- [x] 6. Account + Search, then a final check against Figma

Tick a stage when it is done and update "Current state".
