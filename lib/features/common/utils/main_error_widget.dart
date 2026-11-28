import 'package:flutter/material.dart';
import '../../../core/utils/app_styles.dart';

class MainErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const MainErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppStyles.body, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
