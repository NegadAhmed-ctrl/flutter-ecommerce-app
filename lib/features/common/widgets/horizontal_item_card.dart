import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';

/// الكارت المشترك بين الـ Cart والـ Wishlist:
/// صورة 120 عرض على الشمال، وعلى اليمين: الاسم وجنبه [action] فوق على
/// اليمين (trash أو قلب)، وتحت [bottom] (السعر والزرار).
class HorizontalItemCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final Widget action;
  final Widget bottom;
  final VoidCallback? onTap;

  const HorizontalItemCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.action,
    required this.bottom,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = Border.all(color: AppColors.primary.withValues(alpha: 0.3));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        height: 120.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          border: border,
        ),
        child: Row(
          children: [
            Container(
              width: 120.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15.r),
                border: border,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  height: double.infinity,
                  placeholder: (_, __) =>
                      Container(color: Colors.grey.shade200),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Icon(AppIcons.brokenImage),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, 8.h, 8.w, 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.subtitle.copyWith(height: 1.3),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        action,
                      ],
                    ),
                    const Spacer(),
                    bottom,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
