import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/flutter_toast.dart';
import '../../cart/ui/cubit/cart_cubit.dart';

/// يضيف قطعة واحدة للـ cart ويعرض toast بالنتيجة.
/// بيستخدم في الـ Product list والـ Wishlist والـ Search.
Future<void> addToCartWithToast(BuildContext context, String productId) async {
  final error = await context.read<CartCubit>().addToCart(productId);
  if (!context.mounted) return;
  ToastUtils.showToast(
    context,
    message: error ?? 'Added to cart',
    isError: error != null,
  );
}
