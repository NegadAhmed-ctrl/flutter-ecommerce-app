import '../../../commerce/data/models/product_model.dart';

abstract class SearchState {}

class SearchInitial extends SearchState {}

/// بنحمل كل المنتجات مرة واحدة أول ما الشاشة تفتح
class SearchLoading extends SearchState {}

class SearchSuccess extends SearchState {
  final String query;
  final List<ProductModel> results;
  SearchSuccess(this.query, this.results);
}

class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}
