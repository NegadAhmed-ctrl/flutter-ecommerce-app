class AppValidators {
  static String? validateFullName(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'this field is required';
    } else if (val.trim().length < 3) {
      return 'name must be at least 3 characters';
    }
    return null;
  }

  static String? validateUsername(String? val) {
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,}$');
    if (val == null || val.trim().isEmpty) {
      return 'this field is required';
    } else if (!usernameRegex.hasMatch(val)) {
      return 'enter valid username';
    }
    return null;
  }

  static String? validateEmail(String? val) {
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (val == null || val.trim().isEmpty) {
      return 'this field is required';
    } else if (!emailRegex.hasMatch(val.trim())) {
      return 'enter valid email';
    }
    return null;
  }

  static String? validatePhoneNumber(String? val) {
    final phoneRegex = RegExp(r'^01[0125][0-9]{8}$');
    if (val == null || val.trim().isEmpty) {
      return 'this field is required';
    } else if (!phoneRegex.hasMatch(val.trim())) {
      return 'enter valid phone number';
    }
    return null;
  }

  static String? validatePassword(String? val) {
    if (val == null || val.isEmpty) {
      return 'this field is required';
    } else if (val.length < 8) {
      return 'password must be at least 8 characters';
    }
    return null;
  }

  static String? validateConfirmPassword(String? val, String password) {
    if (val == null || val.isEmpty) {
      return 'this field is required';
    } else if (val != password) {
      return 'passwords do not match';
    }
    return null;
  }
}
