import '../../../../core/utils/api_constants.dart';

class ProductModel {
  final String id;
  final String title;
  final String description;
  final num price;
  final num? priceAfterDiscount;
  final String imageCover;
  final List<String> images;
  final double ratingsAverage;
  final int ratingsQuantity;
  final int sold;
  final String categoryName;
  final String brandName;
  final List<String> subcategoryIds;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.priceAfterDiscount,
    required this.imageCover,
    required this.images,
    required this.ratingsAverage,
    required this.ratingsQuantity,
    required this.sold,
    required this.categoryName,
    required this.brandName,
    required this.subcategoryIds,
  });

  /// فيه خصم بس لو priceAfterDiscount أكبر من 0 وأقل من السعر.
  /// (بعض المنتجات في الـ API راجعة بـ priceAfterDiscount = 0)
  bool get hasDiscount {
    final discounted = priceAfterDiscount;
    return discounted != null && discounted > 0 && discounted < price;
  }

  /// السعر اللي يتعرض فعلاً (بعد الخصم لو موجود)
  num get finalPrice => hasDiscount ? priceAfterDiscount! : price;

  /// صور الـ slider، ولو مفيش images نستخدم الـ cover
  List<String> get galleryImages => images.isNotEmpty ? images : [imageCover];

  /// /wishlist بيرجع "1680400287765-1.jpeg" بدل الرابط الكامل
  static String _fullImageUrl(String image) {
    if (image.isEmpty || image.startsWith('http')) return image;
    return '${ApiConstants.productImagesUrl}$image';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final List subcategories = json['subcategory'] ?? [];
    final List images = json['images'] ?? [];
    return ProductModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? 0,
      priceAfterDiscount: json['priceAfterDiscount'],
      imageCover: json['imageCover'] ?? '',
      images: images.map((e) => _fullImageUrl(e.toString())).toList(),
      ratingsAverage: (json['ratingsAverage'] ?? 0).toDouble(),
      ratingsQuantity: (json['ratingsQuantity'] ?? 0).toInt(),
      sold: (json['sold'] ?? 0).toInt(),
      categoryName: json['category']?['name'] ?? '',
      brandName: json['brand']?['name'] ?? '',
      subcategoryIds: subcategories
          .whereType<Map>()
          .map((e) => (e['_id'] ?? '').toString())
          .toList(),
    );
  }
}
