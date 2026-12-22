import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/app_styles.dart';

/// Logo + search field + cart icon.
/// بيستخدم في Home و Categories و Product list و Wishlist.
class MainHeader extends StatelessWidget {
  const MainHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.routeLogo,
          height: 30.h,
          color: AppColors.primary,
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              // الضغط على الـ search field بيفتح شاشة الـ Search
              child: GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.searchRoute),
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.search,
                        color: AppColors.primary,
                        size: 26.sp,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'what do you search for?',
                          style: AppStyles.hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            IconButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.cartRoute),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(AppIcons.cart, color: AppColors.primary, size: 28.sp),
            ),
          ],
        ),
      ],
    );
  }
}
