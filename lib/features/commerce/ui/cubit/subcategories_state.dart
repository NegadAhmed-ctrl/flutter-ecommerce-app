import '../../data/models/subcategory_model.dart';

abstract class SubcategoriesState {}

class SubcategoriesInitial extends SubcategoriesState {}

class SubcategoriesLoading extends SubcategoriesState {}

class SubcategoriesSuccess extends SubcategoriesState {
  final List<SubcategoryModel> subcategories;
  SubcategoriesSuccess(this.subcategories);
}

class SubcategoriesError extends SubcategoriesState {
  final String message;
  SubcategoriesError(this.message);
}
