import 'package:flutter/material.dart';
import 'app_colors.dart';

class DialogUtils {
  static void showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
    );
  }

  static void hideLoading(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  static void showMessage(
    BuildContext context, {
    required String message,
    String? title,
    String? posActionTitle,
    VoidCallback? posAction,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: title != null ? Text(title) : null,
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              posAction?.call();
            },
            child: Text(posActionTitle ?? 'OK'),
          ),
        ],
      ),
    );
  }
}
