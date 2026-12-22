/// شكل الرد الحقيقي (GET و PUT /cart):
/// {"numOfCartItems": 2, "cartId": "...",
///  "data": {"products": [{"count": 2, "price": 149, "product": {...}}],
///           "totalCartPrice": 298}}
/// الـ cart الفاضية: {"numOfCartItems": 0, "data": {"products": [], "totalCartPrice": 0}}
class CartModel {
  final int numOfCartItems;

  /// إجمالي السيرفر: محسوب بالسعر الأصلي من غير خصم، فمش بنعرضه
  final num totalCartPrice;
  final List<CartItemModel> items;

  CartModel({
    required this.numOfCartItems,
    required this.totalCartPrice,
    required this.items,
  });

  bool get isEmpty => items.isEmpty;

  /// الإجمالي اللي بيتعرض: بالسعر بعد الخصم
  num get total =>
      items.fold<num>(0, (sum, item) => sum + item.finalPrice * item.count);

  CartModel copyWith({List<CartItemModel>? items}) {
    return CartModel(
      numOfCartItems: numOfCartItems,
      totalCartPrice: totalCartPrice,
      items: items ?? this.items,
    );
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final List products = data['products'] ?? [];
    return CartModel(
      numOfCartItems: (json['numOfCartItems'] ?? 0).toInt(),
      totalCartPrice: data['totalCartPrice'] ?? 0,
      items: products
          .whereType<Map<String, dynamic>>()
          .map(CartItemModel.fromJson)
          .toList(),
    );
  }
}

class CartItemModel {
  final int count;

  /// سعر القطعة الأصلي من رد الـ cart (من غير خصم)
  final num price;

  /// سعر القطعة بعد الخصم، جاي من بيانات المنتج (GET /products/{id}).
  /// لو مقدرناش نجيبه بيبقى زي [price].
  final num finalPrice;
  final String productId;
  final String title;
  final String imageCover;

  CartItemModel({
    required this.count,
    required this.price,
    num? finalPrice,
    required this.productId,
    required this.title,
    required this.imageCover,
  }) : finalPrice = finalPrice ?? price;

  bool get hasDiscount => finalPrice < price;

  CartItemModel withFinalPrice(num value) {
    return CartItemModel(
      count: count,
      price: price,
      finalPrice: value,
      productId: productId,
      title: title,
      imageCover: imageCover,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    // في رد الـ POST الـ product بيبقى id بس (String)،
    // وفي GET و PUT بيبقى object فيه title و imageCover
    final product = json['product'];
    final productMap = product is Map ? product : const {};
    return CartItemModel(
      count: (json['count'] ?? 0).toInt(),
      price: json['price'] ?? 0,
      productId: product is String ? product : (productMap['_id'] ?? ''),
      title: productMap['title'] ?? '',
      imageCover: productMap['imageCover'] ?? '',
    );
  }
}
