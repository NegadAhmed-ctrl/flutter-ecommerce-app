# Stages

Do only the stage I name. Read CLAUDE.md, this stage, and the matching sections of DESIGN.md.
Use the names below exactly.

End of every stage:
1. `flutter analyze` with no new errors.
2. Tick the stage and update "Current state" in CLAUDE.md.
3. `git add` the changed files and commit as "Stage N: <title>" (run `git init` first if there is no repo).
4. Reply with: files changed (one line each), differences from this plan, how to test.

## API facts (checked on 2026-12-22)
- `GET /categories/{id}/subcategories` returns `_id`, `name`, `slug`, `category`. There is NO image.
- (checked in Stage 2) `/categories/{id}/subcategories` returns the same 2 Men's Fashion subcategories for every id. `GET /subcategories?category={id}` returns the right ones (60 in total).
- There are 10 categories, but the 50 products on page 1 (of 56) belong only to Men's Fashion, Women's Fashion and Electronics. Expect empty categories; show "No products yet".
- `GET /products` returns 40 per page by default (`limit` can raise it to 50 at most); 56 total, so 2 pages (40 + 16). Use `page` for the rest; `metadata.numberOfPages` gives the count. (Corrected in Stage 6.)
- Product also has: `images` (list), `sold`, `ratingsQuantity`, `quantity`, `subcategory` (list of objects with `_id`), `brand`. `priceAfterDiscount` is only on some products. There is no size field, and `availableColors` is only on some products.
- `GET /products?keyword=shirt` returned nothing, so do not rely on it for search.
- `/cart`, `/wishlist`, `/addresses` and `/users/updateMe` need the `token` header and return 401 without it. `/cart` and `/wishlist` responses were checked in Stage 4 (see Stages 4 and 5); `/users/updateMe` was checked in Stage 6 (see Stage 6); `/addresses` was NOT checked.
- Errors come as `message`, or as `errors.msg` with `message: "fail"`. Read `errors.msg` first.

## Stage 2: Shared UI + Categories
- `flutter pub add google_fonts`; use Poppins in `AppTheme` and `AppStyles`. Add `AppColors.textDark = Color(0xFF06004F)` for headings and body text.
- `core/network/api_client.dart`: class `ApiClient` with one shared Dio, an interceptor that adds the `token` header when a token is saved, and one method that turns a DioException into a readable message. `AuthRepo` and `CommerceRepo` use it.
- `features/common/widgets/main_header.dart`: `MainHeader` (logo, search field, cart icon). Cart icon opens the cart; search does nothing until Stage 6. Use it in Home, Categories and Product list.
- `HomeScreen`: create the repo once, not inside `build`. Replace the placeholder with `CategoriesTab`. "view all" switches to the Categories tab; tapping a category opens that tab with it selected.
- Home section: it is titled "Home Appliance" but the Home category has no products. Keep the Electronics id and rename the title to "Electronics".
- `CategoriesTab`: fix the imports, delete static data. Sidebar from `CategoriesCubit`; grid from new `SubcategoriesCubit` + `SubcategoriesState` + `SubcategoryModel`. If the user taps quickly, ignore a response that is not for the selected category.
- Subcategory tile: no image exists, so show a light tile with an icon.
- Test: every sidebar item loads its own subcategories.

## Stage 3: Product list + Details
- Extend `ProductModel` with `images`, `sold`, `ratingsQuantity`, `subcategoryIds`.
- `ProductListScreen(categoryId, subcategoryId, title)`: load products with `category[in]`, then filter by `subcategoryIds` in the app. Loading, error with retry, and empty states.
- `features/common/widgets/product_card.dart`: `ProductCard`, used in the list. Heart and "+" take callbacks; they are connected in Stages 4 and 5.
- `ProductDetailsScreen(product)`: image slider from `images`, real title, price, sold, rating, description with Read More, quantity, total = finalPrice x quantity. Remove the size and color sections: the API has no size, and color is missing on most products.
- Navigate with `MaterialPageRoute` and constructor parameters. Remove `productRoute` from the routes map.
- Test: open two different products and check that the data differs.

## Stage 4: Cart
- `features/cart/data/models/cart_model.dart`, `features/cart/data/cart_repo.dart`, `features/cart/ui/cubit/cart_cubit.dart` + `cart_state.dart`. Move `cart_screen.dart` to `features/cart/ui/`.
- `CartRepo`: `getCart()`, `addToCart(productId)` = POST /cart `{productId}`, `updateCount(productId, count)` = PUT /cart/{id} `{count}`, `removeItem(productId)` = DELETE /cart/{id}.
- After add, update or remove, call `getCart()` and use that response.
- Real responses (checked in Stage 4 with a test account):
  - `GET /cart` empty (new user, or after removing everything, or after `DELETE /cart`): **200**, `{"status":"success","numOfCartItems":0,"data":{"products":[],"totalCartPrice":0}}`. There is no 404 and no `cartId`.
  - `GET /cart`: `{"numOfCartItems":2,"cartId":"…","data":{"_id","cartOwner","products":[{"count":2,"_id":"<line id>","price":149,"product":{…}}],"totalCartPrice":298}}`. `product` is an object with `_id`, `title`, `imageCover`, `category`, `brand`, `ratingsAverage`, `quantity`, `subcategory` (no `price`, `description` or `images`; the unit price is the item's `price`).
  - `POST /cart {productId}`: same shape plus `message`, but `product` is only the id string. Adding a product that is already in the cart adds 1 to its `count`.
  - `PUT /cart/{productId} {count}`: same shape as GET (`product` is an object). `count: 0` removes the item.
  - `DELETE /cart/{productId}`: same shape. `DELETE /cart` clears the cart and returns `{"message":"success"}`.
  - Invalid product id: 500 `{"statusMsg":"error","message":"Cast to ObjectId failed…"}`.
- `CartCubit` is provided above `MaterialApp` so every screen shares it. Load the cart when Home opens.
- Details: "Add to cart" adds, then sets the count if the quantity is above 1. "+" on `ProductCard` adds one. Show a toast on success and error, and block repeated taps while a request runs.
- Total comes from the API response, not calculated in the screen. Empty state. No color or size text. "Check Out" shows "Coming soon".
- Test: add, change quantity, delete, restart the app; the cart is still correct.

## Stage 5: Wishlist
- Real responses (checked in Stage 4 with a test account):
  - `GET /wishlist` empty: 200 `{"status":"success","count":0,"data":[]}`.
  - `GET /wishlist`: `{"status":"success","count":2,"data":[<full product objects>]}`. Each item has the same fields as `/products` (`_id`, `title`, `description`, `price`, `imageCover`, `images`, `sold`, `ratingsAverage`, `ratingsQuantity`, `subcategory`, `category`, `brand`), so `ProductModel.fromJson` works for them.
  - `POST /wishlist {productId}`: `{"status":"success","message":"Product added successfully to your wishlist","data":["<id>","<id>"]}`: ids only, the whole list after adding. Adding the same product again does not duplicate it.
  - `DELETE /wishlist/{productId}`: `{"status":"success","message":"Product removed successfully to your wishlist","data":["<id>"]}`: ids only, the list after removing.
- `features/wishlist/data/wishlist_repo.dart`, `features/wishlist/ui/cubit/wishlist_cubit.dart` + `wishlist_state.dart`, `features/wishlist/ui/wishlist_tab.dart`.
- GET /wishlist, POST /wishlist `{productId}`, DELETE /wishlist/{id}. The add and delete responses may contain ids only, so refresh with GET.
- `WishlistCubit` above `MaterialApp`; state holds the products and a `Set<String>` of ids. `toggle(product)` updates the heart at once and restores it with a toast if the request fails.
- Hearts in Home, Product list and Details all read from this cubit.
- `WishlistTab` replaces the placeholder: uses `MainHeader`, "Add to Cart" uses `CartCubit`, empty state.
- Test: tap a heart in the list; it is filled in Details and the product is in the Wishlist tab.

## Stage 6: Account + Search + final check
- Real responses (checked in Stage 6 with a test account):
  - `PUT /users/updateMe` accepts one field alone (`{"name"}`, `{"email"}` or `{"phone"}`) or several. Response: 200 `{"message":"success","user":{"name","email","role"}}`. There is no `phone` in the response.
  - The server does not check the name length (`"ab"` was accepted), so the app validates it. Phone must be Egyptian (`errors.msg: "accept only egypt phone numbers"`). An email that is taken returns 400 `errors.msg: "E-mail already in use"`.
  - The old token keeps working after an update (cart and wishlist still return 200), and signin works with the new email.
  - Invalid token: 401 `{"statusMsg":"fail","message":"Invalid Token. please login again"}`. Wrong password on signin is also 401 (`"Incorrect email or password"`), but that request has no token.
- `CacheHelper`: also save name, email and phone (never the password). Save them on login and register; phone is only known after register or an update.
- `features/account/ui/account_tab.dart`: as in DESIGN.md. Name, email and phone are editable through PUT /users/updateMe; send only the changed field and update the cache on success. Password and address show "Coming soon".
- Logout: confirm, clear all saved user data, reset the Cart and Wishlist cubits, go to Login and remove the back stack.
- A 401 on a protected request: clear the token and go to Login with a "Please login again" toast.
- `features/search/ui/search_screen.dart` + `SearchCubit`: load all product pages once, filter by title and category name in the app, 300 ms debounce. `MainHeader` search and the app bar search icons open it.
- Final check: compare each screen with DESIGN.md, remove dead code and static data, list what is still missing.
- Test: log out and back in, search for a word from a product title you can see.
