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
- Home: categories and products come from the API. Cart button, "view all" and product tap do nothing.
- Auth (Stage 1) is done: `AuthRepo`, `AuthCubit`, `CacheHelper` (init, saveToken, getToken, clearToken). Login and Register call the API and save the token before `AuthSuccess`. Errors read `errors.msg` first, then `message`.
- Splash is the `initialRoute`: saved token -> Home, otherwise Login. There is no logout yet (Stage 6).
- CategoriesTab: static data, not used in HomeScreen (a placeholder Text is shown instead).
- ProductListScreen: static data, no route. ProductDetails and Cart: static data.
- Wishlist and Account: do not exist.

## Known bugs
- `categories_tab.dart` imports use `../../../../core`; it should be `../../../core`.
- The "Home Appliance" section in `home_screen.dart` shows Electronics products (the API has no products in Home), so the title is wrong, not the id.
- Logo, search bar and cart row are duplicated in 3 screens; extract one shared widget.

## Stages
Details for each stage are in `STAGES.md`; read only the one I name.
- [x] 1. Auth: AuthRepo + AuthCubit, CacheHelper for the token, Login/Register on the API, Splash decides Login or Home
- [ ] 2. Categories tab: real categories + subcategories
- [ ] 3. Products list + Product details with the tapped product
- [ ] 4. Cart: add, remove, change quantity, real total
- [ ] 5. Wishlist
- [ ] 6. Account + Search, then a final check against Figma

Tick a stage when it is done and update "Current state".
