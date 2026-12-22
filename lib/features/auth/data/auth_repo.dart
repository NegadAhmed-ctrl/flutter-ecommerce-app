import 'package:dio/dio.dart';

import '../../../core/utils/api_constants.dart';
import 'models/auth_response.dart';

class AuthRepo {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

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
      final data = e.response?.data;
      if (data is Map) {
        // validation errors: {"message":"fail","errors":{"msg":"..."}}
        final errors = data['errors'];
        if (errors is Map && errors['msg'] != null) {
          throw Exception(errors['msg'].toString());
        }
        // other errors: {"statusMsg":"fail","message":"Incorrect email or password"}
        if (data['message'] != null) {
          throw Exception(data['message'].toString());
        }
      }
      throw Exception('Network error, please try again');
    }
  }
}
