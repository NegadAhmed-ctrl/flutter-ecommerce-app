import 'package:shared_preferences/shared_preferences.dart';

/// بيحفظ الـ token وبيانات اليوزر. الباسورد عمره ما بيتحفظ.
class CacheHelper {
  static const String _tokenKey = 'token';
  static const String _nameKey = 'name';
  static const String _emailKey = 'email';
  static const String _phoneKey = 'phone';
  static late SharedPreferences _prefs;

  // لازم تتنادي مرة واحدة في main قبل runApp
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> saveToken(String token) {
    return _prefs.setString(_tokenKey, token);
  }

  static String? getToken() => _prefs.getString(_tokenKey);

  static Future<void> saveName(String name) => _prefs.setString(_nameKey, name);

  static Future<void> saveEmail(String email) =>
      _prefs.setString(_emailKey, email);

  /// الـ phone بيتعرف بس من الـ register أو التعديل (الـ login مش بيرجعه)
  static Future<void> savePhone(String? phone) {
    if (phone == null || phone.isEmpty) return _prefs.remove(_phoneKey);
    return _prefs.setString(_phoneKey, phone);
  }

  static String? getName() => _prefs.getString(_nameKey);

  static String? getEmail() => _prefs.getString(_emailKey);

  static String? getPhone() => _prefs.getString(_phoneKey);

  /// بيمسح كل بيانات اليوزر (للـ logout)
  static Future<void> clearUserData() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_nameKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_phoneKey);
  }
}
