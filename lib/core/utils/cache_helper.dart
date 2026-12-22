import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static const String _tokenKey = 'token';
  static late SharedPreferences _prefs;

  // لازم تتنادي مرة واحدة في main قبل runApp
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> saveToken(String token) {
    return _prefs.setString(_tokenKey, token);
  }

  static String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  static Future<bool> clearToken() {
    return _prefs.remove(_tokenKey);
  }
}
