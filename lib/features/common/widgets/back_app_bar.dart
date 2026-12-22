import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/app_styles.dart';
import 'cart_icon_button.dart';

/// الـ app bar بتاع Product details و Cart:
/// سهم رجوع، عنوان في النص، أيقونة search، وأيقونة cart.
class BackAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showCart;

  const BackAppBar({super.key, required this.title, this.showCart = true});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(AppIcons.back, size: 26.sp),
        color: AppColors.primary,
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppStyles.appBarTitle,
      ),
      actions: [
        IconButton(
          icon: Icon(AppIcons.search, size: 26.sp),
          color: AppColors.primary,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.searchRoute),
        ),
        if (showCart) const CartIconButton(size: 26),
        // الأيقونة الأخيرة تقف على الـ margin 16
        SizedBox(width: showCart ? 16.w : 8.w),
      ],
    );
  }
}
