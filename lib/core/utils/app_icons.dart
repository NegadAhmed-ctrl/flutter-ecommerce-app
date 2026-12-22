import 'package:flutter/widgets.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

/// كل أيقونات الـ app في مكان واحد عشان يبقى ليها نفس الستايل:
/// outlined رفيعة (Iconsax Linear)، والـ Bold بس للحاجة المختارة.
class AppIcons {
  AppIcons._();

  // Navigation
  static const IconData home = IconsaxPlusLinear.home_2;
  static const IconData homeActive = IconsaxPlusBold.home_2;
  static const IconData categories = IconsaxPlusLinear.category;
  static const IconData categoriesActive = IconsaxPlusBold.category;
  static const IconData wishlist = IconsaxPlusLinear.heart;
  static const IconData wishlistActive = IconsaxPlusBold.heart;
  static const IconData account = IconsaxPlusLinear.user;
  static const IconData accountActive = IconsaxPlusBold.user;

  // Actions
  static const IconData back = IconsaxPlusLinear.arrow_left;
  static const IconData search = IconsaxPlusLinear.search_normal_1;
  static const IconData searchOff = IconsaxPlusLinear.search_zoom_out;
  static const IconData cart = IconsaxPlusLinear.shopping_cart;
  static const IconData addToCart = IconsaxPlusLinear.shopping_cart;
  static const IconData favorite = IconsaxPlusLinear.heart;
  static const IconData favoriteFilled = IconsaxPlusBold.heart;
  static const IconData delete = IconsaxPlusLinear.trash;
  static const IconData minus = IconsaxPlusLinear.minus_cirlce;
  static const IconData plus = IconsaxPlusLinear.add_circle;
  static const IconData add = IconsaxPlusLinear.add;
  static const IconData star = IconsaxPlusBold.star_1;
  static const IconData edit = IconsaxPlusLinear.edit_2;
  static const IconData logout = IconsaxPlusLinear.logout;
  static const IconData arrowForward = IconsaxPlusLinear.arrow_right_1;
  static const IconData brokenImage = IconsaxPlusLinear.gallery_slash;
  static const IconData emptyBox = IconsaxPlusLinear.box;
  static const IconData brand = IconsaxPlusLinear.tag;
  static const IconData category = IconsaxPlusLinear.category_2;
  static const IconData eye = IconsaxPlusLinear.eye;
  static const IconData eyeSlash = IconsaxPlusLinear.eye_slash;

  /// أيقونة مناسبة للقسم، للـ subcategory اللي مفيهاش منتج نعرض صورته
  static IconData forCategory(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('women')) return IconsaxPlusLinear.woman;
    if (name.contains('men')) return IconsaxPlusLinear.man;
    if (name.contains('electronic')) return IconsaxPlusLinear.monitor;
    if (name.contains('mobile')) return IconsaxPlusLinear.mobile;
    if (name.contains('beauty') || name.contains('health')) {
      return IconsaxPlusLinear.brush_1;
    }
    if (name.contains('baby') || name.contains('toy')) {
      return IconsaxPlusLinear.happyemoji;
    }
    if (name.contains('book')) return IconsaxPlusLinear.book_1;
    if (name.contains('music')) return IconsaxPlusLinear.music;
    if (name.contains('market')) return IconsaxPlusLinear.shopping_bag;
    if (name.contains('home')) return IconsaxPlusLinear.home_2;
    return IconsaxPlusLinear.shop;
  }
}
