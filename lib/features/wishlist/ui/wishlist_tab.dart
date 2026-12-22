import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../commerce/data/models/product_model.dart';
import '../../commerce/ui/product_details_screen.dart';
import '../../common/utils/add_to_cart.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/favorite_button.dart';
import '../../common/widgets/horizontal_item_card.dart';
import '../../common/widgets/main_header.dart';
import 'cubit/wishlist_cubit.dart';
import 'cubit/wishlist_state.dart';

class WishlistTab extends StatelessWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        children: [
          const MainHeader(),
          SizedBox(height: 16.h),
          Expanded(
            child: BlocBuilder<WishlistCubit, WishlistState>(
              builder: (context, state) {
                if (state is WishlistError) {
                  return MainErrorWidget(
                    message: state.message,
                    onRetry: () => context.read<WishlistCubit>().getWishlist(),
                  );
                }
                if (state is! WishlistSuccess) {
                  return const MainLoadingWidget();
                }
                if (state.products.isEmpty) {
                  return const _EmptyWishlist();
                }
                return ListView.separated(
                  itemCount: state.products.length,
                  separatorBuilder: (_, __) => SizedBox(height: 16.h),
                  itemBuilder: (context, index) =>
                      _WishlistItemCard(
                        key: ValueKey(state.products[index].id),
                        product: state.products[index],
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistItemCard extends StatelessWidget {
  final ProductModel product;

  const _WishlistItemCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return HorizontalItemCard(
      imageUrl: product.imageCover,
      title: product.title,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      ),
      // القلب على نفس سطر الاسم فوق على اليمين، والضغط عليه بيشيل المنتج
      action: FavoriteButton(product: product),
      bottom: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.hasDiscount)
                    Text(
                      AppFormatters.price(product.price),
                      style: AppStyles.oldPrice,
                    ),
                  Text(
                    AppFormatters.price(product.finalPrice),
                    style: AppStyles.sectionTitle,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 110.w,
            height: 38.h,
            child: ElevatedButton(
              onPressed: () => addToCartWithToast(context, product.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Add to Cart',
                  style: AppStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.favorite,
              size: 80.sp,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
            SizedBox(height: 16.h),
            Text('Your wishlist is empty', style: AppStyles.sectionTitle),
            SizedBox(height: 6.h),
            Text(
              'Tap the heart on any product to save it here.',
              textAlign: TextAlign.center,
              style: AppStyles.muted,
            ),
          ],
        ),
      ),
    );
  }
}
