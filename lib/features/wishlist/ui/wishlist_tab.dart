import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../cart/ui/cubit/cart_cubit.dart';
import '../../commerce/data/models/product_model.dart';
import '../../commerce/ui/product_details_screen.dart';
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
                      _WishlistItemCard(product: state.products[index]),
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

  const _WishlistItemCard({required this.product});

  Future<void> _addToCart(BuildContext context) async {
    final error = await context.read<CartCubit>().addToCart(product.id);
    if (!context.mounted) return;
    ToastUtils.showToast(
      context,
      message: error ?? 'Added to cart',
      isError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizontalItemCard(
      imageUrl: product.imageCover,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.subtitle.copyWith(fontSize: 15.sp),
                ),
              ),
              SizedBox(width: 8.w),
              // القلب هنا مليان، والضغط عليه بيشيل المنتج
              FavoriteButton(product: product),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppFormatters.price(product.finalPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.subtitle.copyWith(fontSize: 15.sp),
                    ),
                    if (product.hasDiscount)
                      Text(
                        AppFormatters.price(product.price),
                        style: AppStyles.body.copyWith(
                          fontSize: 11.sp,
                          color: AppColors.primary.withValues(alpha: 0.6),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: 100.w,
                height: 36.h,
                child: ElevatedButton(
                  onPressed: () => _addToCart(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  child: Text(
                    'Add to Cart',
                    style: AppStyles.body.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80.sp,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
          SizedBox(height: 16.h),
          Text('Your wishlist is empty', style: AppStyles.subtitle),
          SizedBox(height: 6.h),
          Text(
            'Tap the heart on any product to save it here.',
            textAlign: TextAlign.center,
            style: AppStyles.body.copyWith(
              color: AppColors.textDark.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
