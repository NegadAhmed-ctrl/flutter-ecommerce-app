import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';
import 'models/cart_model.dart';

/// الـ token بيتحط تلقائي من الـ interceptor في ApiClient.
class CartRepo {
  final Dio _dio = ApiClient.dio;

  Future<CartModel> getCart() async {
    try {
      final res = await _dio.get(ApiConstants.cart);
      return CartModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  /// بترجع الـ count الجديد للمنتج ده في الـ cart
  /// (لو كان موجود قبل كده الـ API بيزود عليه 1).
  Future<int> addToCart(String productId) async {
    try {
      final res = await _dio.post(
        ApiConstants.cart,
        data: {'productId': productId},
      );
      final cart = CartModel.fromJson(res.data as Map<String, dynamic>);
      final item = cart.items.where((i) => i.productId == productId);
      return item.isEmpty ? 1 : item.first.count;
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  Future<void> updateCount(String productId, int count) async {
    try {
      await _dio.put(
        '${ApiConstants.cart}/$productId',
        data: {'count': count},
      );
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  Future<void> removeItem(String productId) async {
    try {
      await _dio.delete('${ApiConstants.cart}/$productId');
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }
}
