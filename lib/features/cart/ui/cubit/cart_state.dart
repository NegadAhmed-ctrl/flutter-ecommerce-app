import '../../data/models/cart_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

/// أول تحميل للـ cart (لسه مفيش بيانات نعرضها)
class CartLoading extends CartState {}

class CartSuccess extends CartState {
  final CartModel cart;

  /// true وقت add / update / remove: الـ cart القديمة لسه بتتعرض
  /// بس الزراير بتتقفل لحد ما الـ request يخلص
  final bool isUpdating;

  CartSuccess(this.cart, {this.isUpdating = false});
}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}
