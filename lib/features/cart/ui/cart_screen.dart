import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/quantity_pill.dart';
import '../data/models/cart_model.dart';
import 'cubit/cart_cubit.dart';
import 'cubit/cart_state.dart';

/// الـ CartCubit متوفر فوق الـ MaterialApp، فالشاشة دي بتقرا منه بس.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Cart', style: AppStyles.subtitle),
        actions: [
          // الـ search هيشتغل في Stage 6
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.primary),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state is CartError) {
              return MainErrorWidget(
                message: state.message,
                onRetry: () => context.read<CartCubit>().getCart(),
              );
            }
            if (state is! CartSuccess) {
              return const MainLoadingWidget();
            }
            if (state.cart.isEmpty) {
              return const _EmptyCart();
            }
            return Column(
              children: [
                // خط رفيع فوق الـ list وقت الـ update
                SizedBox(
                  height: 3.h,
                  child: state.isUpdating
                      ? const LinearProgressIndicator(color: AppColors.primary)
                      : null,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    itemCount: state.cart.items.length,
                    separatorBuilder: (_, __) => SizedBox(height: 16.h),
                    itemBuilder: (context, index) => _CartItemCard(
                      item: state.cart.items[index],
                      enabled: !state.isUpdating,
                    ),
                  ),
                ),
                _CheckoutBar(total: state.cart.totalCartPrice),
              ],
            );
          },
        ),
      ),
    );
  }
}

Future<void> _runAndToast(
  BuildContext context,
  Future<String?> Function() action, {
  required String successMessage,
}) async {
  final error = await action();
  if (!context.mounted) return;
  ToastUtils.showToast(
    context,
    message: error ?? successMessage,
    isError: error != null,
  );
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final bool enabled;

  const _CartItemCard({required this.item, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    return Container(
      height: 113.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 120.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: CachedNetworkImage(
                imageUrl: item.imageCover,
                fit: BoxFit.cover,
                height: double.infinity,
                placeholder: (_, __) => Container(color: Colors.grey.shade200),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.subtitle.copyWith(fontSize: 15.sp),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.delete_outline,
                          color: AppColors.primary,
                          size: 22.sp,
                        ),
                        onPressed: enabled
                            ? () => _runAndToast(
                                  context,
                                  () => cubit.removeItem(item.productId),
                                  successMessage: 'Removed from cart',
                                )
                            : null,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppFormatters.price(item.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.subtitle.copyWith(fontSize: 15.sp),
                        ),
                      ),
                      QuantityPill(
                        quantity: item.count,
                        // الـ - عند 1 مقفول؛ للمسح استخدم أيقونة الـ trash
                        onMinus: enabled && item.count > 1
                            ? () => _runAndToast(
                                  context,
                                  () => cubit.updateCount(
                                    item.productId,
                                    item.count - 1,
                                  ),
                                  successMessage: 'Cart updated',
                                )
                            : null,
                        onPlus: enabled
                            ? () => _runAndToast(
                                  context,
                                  () => cubit.updateCount(
                                    item.productId,
                                    item.count + 1,
                                  ),
                                  successMessage: 'Cart updated',
                                )
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final num total;

  const _CheckoutBar({required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total price',
                style: AppStyles.body.copyWith(
                  color: AppColors.textDark.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(height: 4.h),
              // الإجمالي جاي من الـ API (totalCartPrice)، مش محسوب هنا
              Text(
                AppFormatters.price(total),
                style: AppStyles.subtitle.copyWith(fontSize: 18.sp),
              ),
            ],
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: SizedBox(
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                onPressed: () =>
                    ToastUtils.showToast(context, message: 'Coming soon'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Check Out',
                      style: AppStyles.body.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.arrow_forward,
                      color: AppColors.white,
                      size: 20.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80.sp,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
          SizedBox(height: 16.h),
          Text('Your cart is empty', style: AppStyles.subtitle),
          SizedBox(height: 6.h),
          Text(
            'Add products and they will show up here.',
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
