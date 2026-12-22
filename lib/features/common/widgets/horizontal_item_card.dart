import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';

/// الإطار المشترك بين كارت الـ Cart وكارت الـ Wishlist:
/// كارت 113 ارتفاع، صورة 120 عرض على الشمال، والمحتوى [child] على اليمين.
class HorizontalItemCard extends StatelessWidget {
  final String imageUrl;
  final Widget child;
  final VoidCallback? onTap;

  const HorizontalItemCard({
    super.key,
    required this.imageUrl,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = Border.all(color: AppColors.primary.withValues(alpha: 0.3));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        height: 113.h,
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
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 8.h, bottom: 8.h, right: 8.w),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
