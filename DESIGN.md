# Design reference (Figma: Route E-Commerce App)

Read only the section for the current stage.
Sizes were measured from screenshots, so treat them as accurate to about 4 px. Frame: 430x932, same as `designSize`, so use `.w / .h / .r / .sp` directly. Items marked (check) must be confirmed in Figma.

## Shared
- Font: Poppins (check). The project does not include it yet; headings are medium weight, body is regular.
- Primary blue: #004182. Headings and body text are a dark navy, about #06004F (check), not the primary blue. Muted text is the navy at about 60% opacity.
- Card border: 1 px, primary at about 30% opacity. Card radius: 15.
- Side margin: 16. Content width: 398.
- **Top header** (Home, Categories, Product list, Wishlist): blue Route logo on the left; under it a search field 346x50, fully rounded, blue border, light hint "what do you search for?", then the cart icon. Account has the logo only, without search.
- **Back app bar** (Product details, Cart): back arrow, centered title, search icon, cart icon. No bottom nav.
- **Bottom nav**: blue, about 56 high, rounded top corners. Home, Categories, Wishlist, Account. Active icon is blue inside a white 40 circle.
- **Quantity pill**: blue, about 122x42, fully rounded: minus circle, number, plus circle, all white.
- **Heart button**: white circle with a soft shadow; outline heart = not saved, filled blue heart = saved.

## Home
- Banner 398x200, radius 15, 3 page dots inside.
- "Categories" title with a small "view all" on the right.
- Categories: 2 rows, horizontal scroll, circles of 100, name centered below, up to 2 lines.
- "Home Appliance" title, then a horizontal list of image cards about 158 wide, gap 16, heart at top right.

## Categories
- Left sidebar 137 wide, background about #EDF1F5, thin border, down to the bottom nav. Item pitch about 66.
- Selected item: white background and a rounded blue bar at the left, about 7x72.
- Right side: title = selected category, banner about 237x94 with title and "Shop Now" button, then a 3-column grid.
- Grid tile: image 70x70, radius about 10, name below. Row pitch about 112.
- API: sidebar = categories, grid = subcategories of the selected category. Subcategories may come without images; decide on a fallback.

## Product list
- 2 columns, card about 191x237, gap 16. Image on top, about 128 high, heart at top right.
- Below: title (1 line), description (1 line, ellipsis), price "EGP 1,200" with the old price struck through beside it, "Review (4.8)" with a yellow star, blue circle "+" at bottom right that adds to cart.

## Product details
- Image slider 398x300, radius 15, border, heart at top right. Active indicator is a wide blue pill, the others are small outlined dots.
- Row: title left, price right.
- Row: outlined pill "3,230 Sold", star with "4.8 (7,500)", quantity pill on the right.
- "Description" with a "Read More" toggle.
- "Size": numbers, selected one white in a blue 35 circle. "Color": 35 circles, white check on the selected one.
- Bottom: "Total price" label with the amount under it, and "Add to cart" button 270x48, radius 20, with a cart icon. Total = price x quantity.
- Size and color look like design-only data. Check the product response; if they are absent, hide them rather than invent values.

## Cart
- Item card 398x113, radius 15. Image about 120 wide on the left.
- Right: title with a trash icon, color dot with "Orange | Size: 40", price, quantity pill at the bottom right.
- Bottom: "Total price" with the amount, "Check Out" button 270x48 with an arrow.
- The design has no empty state; add a simple one.

## Wishlist
- Shared header and bottom nav.
- Item card 398x113, image about 120 wide. Right: title with filled heart, color dot and name, price with the old price struck through, "Add to Cart" button about 100x36, radius 15.
- Tapping the heart removes the item. Add an empty state.

## Account
- Logo, "Welcome, <name>", email in muted text.
- Five fields, each with a label above and an edit (pencil) icon inside: Your full name, Your E-mail, Your password (hidden), Your mobile number, Your Address.
- Field 398x about 54, radius 15, light border. Pitch about 112.
- The design has no logout; add one, because the token is saved.
- Never store the password to show it here; show fixed dots.

## Likely endpoints (test each one before writing its model)
- GET /categories/{id}/subcategories
- GET /products/{id}
- GET, POST /cart; PUT, DELETE /cart/{id}
- GET, POST /wishlist; DELETE /wishlist/{id}
- PUT /users/updateMe
