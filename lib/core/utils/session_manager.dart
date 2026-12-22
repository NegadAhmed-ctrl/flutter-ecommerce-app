import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/cart/ui/cubit/cart_cubit.dart';
import '../../features/wishlist/ui/cubit/wishlist_cubit.dart';
import 'app_routes.dart';
import 'cache_helper.dart';
import 'flutter_toast.dart';

/// مكان واحد للخروج من الحساب، سواء من زرار Logout أو من 401.
class SessionManager {
  SessionManager._();

  /// متسجل في MaterialApp، عشان نقدر نعمل navigation من غير context
  /// (زي جوه الـ ApiClient لما يرجع 401).
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<void> logout({String? message}) async {
    await CacheHelper.clearUserData();

    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    // الـ cubits دول فوق الـ MaterialApp، فلازم نفضيهم بنفسنا
    // عشان لو حد دخل بحساب تاني مايشوفش بيانات الأول
    context.read<CartCubit>().reset();
    context.read<WishlistCubit>().reset();

    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.loginRoute,
      (route) => false,
    );
    if (message != null) {
      ToastUtils.showToast(context, message: message, isError: true);
    }
  }
}
