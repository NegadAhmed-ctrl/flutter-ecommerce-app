import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';
import '../../commerce/data/models/product_model.dart';
import 'models/cart_model.dart';

/// الـ token بيتحط تلقائي من الـ interceptor في ApiClient.
class CartRepo {
  final Dio _dio = ApiClient.dio;

  /// productId -> السعر بعد الخصم. الأسعار مش بتتغير وإحنا فاتحين الـ app،
  /// فبنجيب سعر كل منتج مرة واحدة بس.
  final Map<String, num> _finalPrices = {};

  Future<CartModel> getCart() async {
    try {
      final res = await _dio.get(ApiConstants.cart);
      final cart = CartModel.fromJson(res.data as Map<String, dynamic>);
      return _withFinalPrices(cart);
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }

  // رد الـ cart فيه السعر الأصلي بس، فبنجيب السعر بعد الخصم من بيانات
  // كل منتج (طلبات في نفس الوقت، وبس للمنتجات اللي لسه ماجبناش سعرها).
  Future<CartModel> _withFinalPrices(CartModel cart) async {
    final missing = cart.items
        .map((i) => i.productId)
        .where((id) => !_finalPrices.containsKey(id))
        .toSet();
    await Future.wait(missing.map(_loadFinalPrice));
    return cart.copyWith(
      items: cart.items
          .map((i) => i.withFinalPrice(_finalPrices[i.productId] ?? i.price))
          .toList(),
    );
  }

  Future<void> _loadFinalPrice(String productId) async {
    try {
      final res = await _dio.get('${ApiConstants.products}/$productId');
      final product = ProductModel.fromJson(
        res.data['data'] as Map<String, dynamic>,
      );
      _finalPrices[productId] = product.finalPrice;
    } on DioException {
      // لو فشل، المنتج ده هيتعرض بالسعر الأصلي ونحاول تاني في الـ getCart الجاية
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
