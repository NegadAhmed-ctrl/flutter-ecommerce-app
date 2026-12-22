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
- flutter_bloc (Cubit), dio, shared_preferences, cached_network_image, flutter_screenutil (designSize 430x932), equatable, auto_size_text
- `lib/core/utils`: colors, styles, routes, validators, api constants, toast, dialogs
- `lib/features/common`: shared widgets
- `lib/features/<feature>/data` (models + repo), `lib/features/<feature>/ui` (screens), `ui/cubit` (cubit + state)
- States are `Initial / Loading / Success / Error` classes. Follow `products_cubit.dart` and `commerce_repo.dart` as the pattern.

## API
- Base URL: https://ecommerce.routemisr.com/api/v1
- Protected endpoints (cart, wishlist): send the token in a header named `token`, not `Authorization: Bearer`. Check each endpoint's real response before writing its model.

## Current state
- Home: categories and Electronics products from the API. Cart icon opens Cart, "view all" opens the Categories tab, tapping a category opens that tab with it selected. Tapping a product opens its details.
- Shared (Stage 2): Poppins via google_fonts, `AppColors.textDark` for text, `ApiClient` (one Dio, `token` header interceptor, `errorMessage`), `MainHeader` in Home, Categories and Product list.
- Auth (Stage 1) is done: `AuthRepo`, `AuthCubit`, `CacheHelper` (init, saveToken, getToken, clearToken). Login and Register call the API and save the token before `AuthSuccess`. Errors read `errors.msg` first, then `message`.
- Splash is the `initialRoute`: saved token -> Home, otherwise Login. There is no logout yet (Stage 6).
- CategoriesTab: real categories (shared `CategoriesCubit`) + subcategories (`SubcategoriesCubit`, ignores stale responses). Subcategory tiles show an icon (no image in the API). Tile tap opens ProductListScreen filtered by subcategory; "Shop Now" opens all products of the category.
- ProductListScreen(categoryId, subcategoryId?, title): products by `category[in]`, subcategory filtered in the app, loading/error/empty states, uses `ProductCard`.
- ProductDetailsScreen(product): real data, image slider, Read More, quantity, total. Opened with `MaterialPageRoute`; `productRoute` removed. Heart works (FavoriteButton).
- Cart (Stage 4): `features/cart` (CartModel, CartRepo, CartCubit above MaterialApp, CartScreen). Loaded when Home opens. Add from Details (with quantity) and from "+" on ProductCard; change quantity and delete in CartScreen. Total comes from the API. Check Out shows "Coming soon".
- Wishlist (Stage 5): `features/wishlist` (WishlistRepo, WishlistCubit above MaterialApp with `toggle` and `reset`, WishlistTab). Loaded when Home opens. `FavoriteButton` is the heart in Home, Product list, Details and Wishlist; it changes at once and rolls back with a toast on failure. `HorizontalItemCard` is the shared Cart/Wishlist card frame.
- Account: does not exist.

## Known bugs
- `/categories/{id}/subcategories` returns Men's Fashion's 2 subcategories for every id (API bug). Use `/subcategories?category={id}`.

## Stages
Details for each stage are in `STAGES.md`; read only the one I name.
- [x] 1. Auth: AuthRepo + AuthCubit, CacheHelper for the token, Login/Register on the API, Splash decides Login or Home
- [x] 2. Categories tab: real categories + subcategories
- [x] 3. Products list + Product details with the tapped product
- [x] 4. Cart: add, remove, change quantity, real total
- [x] 5. Wishlist
- [ ] 6. Account + Search, then a final check against Figma

Tick a stage when it is done and update "Current state".
