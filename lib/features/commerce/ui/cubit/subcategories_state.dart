import '../../data/models/subcategory_model.dart';

abstract class SubcategoriesState {}

class SubcategoriesInitial extends SubcategoriesState {}

class SubcategoriesLoading extends SubcategoriesState {}

class SubcategoriesSuccess extends SubcategoriesState {
  final List<SubcategoryModel> subcategories;

  /// subcategoryId -> صورة أول منتج فيها
  final Map<String, String> covers;

  /// false = منتجات القسم لسه بتتحمل (الأسماء بتظهر قبل الصور)
  final bool coversLoaded;

  SubcategoriesSuccess(
    this.subcategories, {
    this.covers = const {},
    this.coversLoaded = false,
  });
}

class SubcategoriesError extends SubcategoriesState {
  final String message;
  SubcategoriesError(this.message);
}
