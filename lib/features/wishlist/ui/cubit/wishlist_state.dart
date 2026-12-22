import '../../../commerce/data/models/product_model.dart';

abstract class WishlistState {}

class WishlistInitial extends WishlistState {}

class WishlistLoading extends WishlistState {}

class WishlistSuccess extends WishlistState {
  final List<ProductModel> products;

  /// ids المنتجات اللي في الـ wishlist، عشان القلوب تعرف بسرعة (contains)
  final Set<String> ids;

  WishlistSuccess(this.products) : ids = products.map((p) => p.id).toSet();
}

class WishlistError extends WishlistState {
  final String message;
  WishlistError(this.message);
}
