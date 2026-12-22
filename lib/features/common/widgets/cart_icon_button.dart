import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_routes.dart';
import '../../cart/ui/cubit/cart_cubit.dart';
import '../../cart/ui/cubit/cart_state.dart';

/// أيقونة الـ cart وعليها عدد المنتجات من CartCubit.
/// الرقم بيختفي لو الـ cart فاضية أو لسه ما اتحملتش.
class CartIconButton extends StatelessWidget {
  final double size;

  const CartIconButton({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    // context.select: rebuild بس لما العدد يتغير
    final count = context.select<CartCubit, int>((cubit) {
      final state = cubit.state;
      return state is CartSuccess ? state.cart.numOfCartItems : 0;
    });
    return IconButton(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cartRoute),
      // padding صغير عشان الأيقونة تقف قريب من الـ margin
      padding: EdgeInsets.only(left: 8.w, top: 8.h, bottom: 8.h),
      constraints: const BoxConstraints(),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.primary,
        textColor: AppColors.white,
        label: Text(count > 99 ? '99+' : '$count'),
        child: Icon(AppIcons.cart, color: AppColors.primary, size: size.sp),
      ),
    );
  }
}
