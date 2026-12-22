import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';

/// pill أزرق فيه - والرقم و +. الزرار اللي callback بتاعه null بيبان باهت.
class QuantityPill extends StatelessWidget {
  final int quantity;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const QuantityPill({
    super.key,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(21.h),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onMinus,
            customBorder: const CircleBorder(),
            child: Icon(
              AppIcons.minus,
              color: onMinus == null
                  ? AppColors.white.withValues(alpha: 0.5)
                  : AppColors.white,
              size: 28.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Text(
            '$quantity',
            style: AppStyles.subtitle.copyWith(color: AppColors.white),
          ),
          SizedBox(width: 14.w),
          InkWell(
            onTap: onPlus,
            customBorder: const CircleBorder(),
            child: Icon(
              AppIcons.plus,
              color: onPlus == null
                  ? AppColors.white.withValues(alpha: 0.5)
                  : AppColors.white,
              size: 28.sp,
            ),
          ),
        ],
      ),
    );
  }
}
