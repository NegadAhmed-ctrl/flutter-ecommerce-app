import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../commerce/data/models/product_model.dart';
import 'favorite_button.dart';

/// كارت المنتج في الـ Product list والـ Search.
/// القلب بيقرا من WishlistCubit، والـ "+" بياخد callback.
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة بتاخد المساحة الفاضية عشان الكارت ما يعملش overflow
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(14.r)),
                      child: CachedNetworkImage(
                        imageUrl: product.imageCover,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: Colors.grey.shade200),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(AppIcons.brokenImage),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8.r,
                    right: 8.r,
                    child: FavoriteButton(product: product),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.body,
                  ),
                  Text(
                    product.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.muted.copyWith(fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  // FittedBox: لو السعر طويل يصغر بدل ما يعمل overflow
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Text(
                          AppFormatters.price(product.finalPrice),
                          style: AppStyles.body,
                        ),
                        if (product.hasDiscount) ...[
                          SizedBox(width: 8.w),
                          Text(
                            AppFormatters.number(product.price),
                            style: AppStyles.oldPrice,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Review (${product.ratingsAverage})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyles.body.copyWith(fontSize: 12.sp),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              AppIcons.star,
                              color: Colors.amber,
                              size: 16.sp,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.w),
                      InkWell(
                        onTap: onAddTap,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 30.r,
                          height: 30.r,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            AppIcons.add,
                            color: AppColors.white,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
