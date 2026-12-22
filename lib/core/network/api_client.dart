import 'package:dio/dio.dart';

import '../utils/api_constants.dart';
import '../utils/cache_helper.dart';
import '../utils/session_manager.dart';

/// Dio واحد بيستخدمه كل الـ repos في الـ app.
class ApiClient {
  ApiClient._();

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );

    // الـ interceptor بيشتغل قبل كل request:
    // لو فيه token متخزن بيحطه في header اسمه "token" (مش Authorization)
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = CacheHelper.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['token'] = token;
          }
          handler.next(options);
        },
        onError: (e, handler) {
          final sentToken = e.requestOptions.headers['token'];
          // 401 يعني الـ token بقى مش صالح، بس لو الطلب كان معاه token.
          // (الـ signin بباسورد غلط بيرجع 401 برضه، بس من غير token، فده
          // بيفضل error عادي يظهر في toast).
          // المقارنة بالـ token المحفوظ: أول 401 بيمسح الـ token، فلو كذا
          // طلب رجعوا 401 مع بعض، الباقيين مش هيطابقوا وهيتجاهلوا.
          if (e.response?.statusCode == 401 &&
              sentToken != null &&
              sentToken == CacheHelper.getToken()) {
            SessionManager.logout(message: 'Please login again');
          }
          handler.next(e);
        },
      ),
    );
    return dio;
  }

  /// بتحول الـ DioException لرسالة مفهومة لليوزر.
  static String errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      // validation errors: {"message":"fail","errors":{"msg":"..."}}
      final errors = data['errors'];
      if (errors is Map && errors['msg'] != null) {
        return errors['msg'].toString();
      }
      // other errors: {"message":"Incorrect email or password"}
      if (data['message'] != null) {
        return data['message'].toString();
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out, please try again';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      default:
        return 'Something went wrong, please try again';
    }
  }
}
