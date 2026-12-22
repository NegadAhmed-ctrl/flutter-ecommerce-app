import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';

/// PUT /users/updateMe بيقبل حقل واحد بس (name أو email أو phone).
/// الرد: {"message":"success","user":{"name","email","role"}} (من غير phone).
/// الـ token القديم بيفضل شغال بعد التعديل.
class AccountRepo {
  final Dio _dio = ApiClient.dio;

  /// بترجع الـ name والـ email زي ما السيرفر حفظهم
  Future<Map<String, dynamic>> updateMe(Map<String, String> fields) async {
    try {
      final res = await _dio.put(ApiConstants.updateMe, data: fields);
      return Map<String, dynamic>.from(res.data['user'] ?? {});
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }
}
