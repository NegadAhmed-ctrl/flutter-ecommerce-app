import 'package:dio/dio.dart';

import '../../../core/utils/api_constants.dart';
import 'models/category_model.dart';
import 'models/product_model.dart';

class CommerceRepo {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  Future<List<CategoryModel>> getCategories() async {
    return _get(
      ApiConstants.categories,
      (e) => CategoryModel.fromJson(e),
    );
  }

  Future<List<ProductModel>> getProducts({String? categoryId}) async {
    return _get(
      ApiConstants.products,
      (e) => ProductModel.fromJson(e),
      query: categoryId == null ? null : {'category[in]': categoryId},
    );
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
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception('Network error, please try again');
    }
  }
}
