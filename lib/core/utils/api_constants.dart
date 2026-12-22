class ApiConstants {
  static const String baseUrl = 'https://ecommerce.routemisr.com/api/v1';
  static const String signUp = '/auth/signup';
  static const String signIn = '/auth/signin';
  static const String categories = '/categories';
  static const String subcategories = '/subcategories';
  static const String products = '/products';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String updateMe = '/users/updateMe';

  /// فولدر صور المنتجات: /wishlist بيرجع images أسماء ملفات من غير الرابط
  static const String productImagesUrl =
      'https://ecommerce.routemisr.com/Route-Academy-products/';
}
