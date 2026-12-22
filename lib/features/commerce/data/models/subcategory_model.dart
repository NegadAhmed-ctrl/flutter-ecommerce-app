// الـ API مش بيرجع صورة للـ subcategory
class SubcategoryModel {
  final String id;
  final String name;
  final String categoryId;

  SubcategoryModel({
    required this.id,
    required this.name,
    required this.categoryId,
  });

  factory SubcategoryModel.fromJson(Map<String, dynamic> json) {
    return SubcategoryModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      categoryId: json['category'] ?? '',
    );
  }
}
