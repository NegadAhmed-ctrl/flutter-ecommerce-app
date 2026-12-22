class AppFormatters {
  /// 1200 -> "1,200"
  static String number(num value) {
    final text = value % 1 == 0 ? value.toInt().toString() : value.toString();
    final parts = text.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }

  /// 1200 -> "EGP 1,200"
  static String price(num value) => 'EGP ${number(value)}';
}
