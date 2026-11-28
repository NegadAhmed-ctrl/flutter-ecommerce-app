class ProductModel {
  final String id;
  final String title;
  final String description;
  final num price;
  final num? priceAfterDiscount;
  final String imageCover;
  final double ratingsAverage;
  final String categoryName;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.priceAfterDiscount,
    required this.imageCover,
    required this.ratingsAverage,
    required this.categoryName,
  });

  /// السعر اللي يتعرض فعلاً (بعد الخصم لو موجود)
  num get finalPrice => priceAfterDiscount ?? price;

  bool get hasDiscount => priceAfterDiscount != null;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? 0,
      priceAfterDiscount: json['priceAfterDiscount'],
      imageCover: json['imageCover'] ?? '',
      ratingsAverage: (json['ratingsAverage'] ?? 0).toDouble(),
      categoryName: json['category']?['name'] ?? '',
    );
  }
}
