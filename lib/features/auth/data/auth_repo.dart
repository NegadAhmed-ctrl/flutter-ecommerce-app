import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/api_constants.dart';
import 'models/auth_response.dart';

class AuthRepo {
  final Dio _dio = ApiClient.dio;

  Future<AuthResponse> login(String email, String password) {
    return _post(ApiConstants.signIn, {
      'email': email,
      'password': password,
    });
  }

  Future<AuthResponse> register(
    String name,
    String email,
    String phone,
    String password,
  ) {
    return _post(ApiConstants.signUp, {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'rePassword': password,
    });
  }

  Future<AuthResponse> _post(String path, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post(path, data: body);
      return AuthResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiClient.errorMessage(e));
    }
  }
}
