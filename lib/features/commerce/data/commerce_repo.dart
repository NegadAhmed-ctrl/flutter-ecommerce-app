import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';
import 'models/category_model.dart';
import 'models/product_model.dart';
import 'models/subcategory_model.dart';

class CommerceRepo {
  final Dio _dio = ApiClient.dio;

  Future<List<CategoryModel>> getCategories() async {
    return _get(
      ApiConstants.categories,
      (e) => CategoryModel.fromJson(e),
    );
  }

  // ملحوظة: /categories/{id}/subcategories بيرجع نفس الـ 2 subcategories
  // لأي category (bug في الـ API)، فبنستخدم /subcategories?category={id}
  Future<List<SubcategoryModel>> getSubcategories(String categoryId) async {
    return _get(
      ApiConstants.subcategories,
      (e) => SubcategoryModel.fromJson(e),
      query: {'category': categoryId},
    );
  }

  Future<List<ProductModel>> getProducts({String? categoryId}) async {
    return _get(
      ApiConstants.products,
      (e) => ProductModel.fromJson(e),
      query: categoryId == null ? null : {'category[in]': categoryId},
    );
  }

  /// كل المنتجات (56 منتج على صفحتين): الـ API بيرجع 40 بس في الصفحة
  /// افتراضياً، فبنلف على الصفحات لحد metadata.numberOfPages.
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final products = <ProductModel>[];
      var page = 1;
      var numberOfPages = 1;
      do {
        final res = await _dio.get(
          ApiConstants.products,
          queryParameters: {'page': page},
        );
        final List data = res.data['data'] ?? [];
        products.addAll(
          data.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)),
        );
        numberOfPages = (res.data['metadata']?['numberOfPages'] ?? 1).toInt();
        page++;
      } while (page <= numberOfPages);
      return products;
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  Future<List<T>> _get<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final res = await _dio.get(path, queryParameters: query);
      final List data = res.data['data'] ?? [];
      return data.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }
}
