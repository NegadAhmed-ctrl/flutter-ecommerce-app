import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';
import '../../commerce/data/models/product_model.dart';

/// الـ GET بيرجع products كاملة، أما الـ POST والـ DELETE بيرجعوا ids بس.
class WishlistRepo {
  final Dio _dio = ApiClient.dio;

  Future<List<ProductModel>> getWishlist() async {
    try {
      final res = await _dio.get(ApiConstants.wishlist);
      final List data = res.data['data'] ?? [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  Future<void> add(String productId) async {
    try {
      await _dio.post(ApiConstants.wishlist, data: {'productId': productId});
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  Future<void> remove(String productId) async {
    try {
      await _dio.delete('${ApiConstants.wishlist}/$productId');
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }
}
