import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/back_app_bar.dart';
import '../../common/widgets/horizontal_item_card.dart';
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
      appBar: const BackAppBar(title: 'Cart', showCart: false),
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
                      key: ValueKey(state.cart.items[index].productId),
                      item: state.cart.items[index],
                      enabled: !state.isUpdating,
                    ),
                  ),
                ),
                _CheckoutBar(total: state.cart.total),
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

  const _CartItemCard({
    super.key,
    required this.item,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    return HorizontalItemCard(
      imageUrl: item.imageCover,
      title: item.title,
      // أيقونة المسح على نفس سطر الاسم، فوق على اليمين
      action: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled
            ? () => _runAndToast(
                  context,
                  () => cubit.removeItem(item.productId),
                  successMessage: 'Removed from cart',
                )
            : null,
        child: Icon(
          AppIcons.delete,
          color: enabled
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.4),
          size: 26.sp,
        ),
      ),
      bottom: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _PriceColumn(
              price: item.finalPrice,
              oldPrice: item.hasDiscount ? item.price : null,
            ),
          ),
          SizedBox(width: 8.w),
          QuantityPill(
            quantity: item.count,
            // الـ - عند 1 مقفول؛ للمسح استخدم أيقونة الـ trash
            onMinus: enabled && item.count > 1
                ? () => _runAndToast(
                      context,
                      () => cubit.updateCount(item.productId, item.count - 1),
                      successMessage: 'Cart updated',
                    )
                : null,
            onPlus: enabled
                ? () => _runAndToast(
                      context,
                      () => cubit.updateCount(item.productId, item.count + 1),
                      successMessage: 'Cart updated',
                    )
                : null,
          ),
        ],
      ),
    );
  }
}

/// السعر بعد الخصم، وجنبه القديم مشطوب لو المساحة تكفي (وإلا بينزل تحته)
class _PriceColumn extends StatelessWidget {
  final num price;
  final num? oldPrice;

  const _PriceColumn({required this.price, this.oldPrice});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(AppFormatters.price(price), style: AppStyles.sectionTitle),
        if (oldPrice != null)
          Text(AppFormatters.price(oldPrice!), style: AppStyles.oldPrice),
      ],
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
          // حد أقصى للعرض: لو الإجمالي كبير يصغر (FittedBox) بدل ما يضغط الزرار
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 150.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total price', style: AppStyles.muted),
                SizedBox(height: 4.h),
                // الإجمالي بالسعر بعد الخصم (totalCartPrice بتاع السيرفر بالسعر الأصلي)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppFormatters.price(total),
                    style: AppStyles.sectionTitle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          // الزرار بياخد باقي العرض لحد هامش الـ 16 (حوالي 270 في Figma)
          Expanded(
            child: SizedBox(
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                onPressed: () =>
                    ToastUtils.showToast(context, message: 'Coming soon'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Check Out',
                        style:
                            AppStyles.button.copyWith(color: AppColors.white),
                      ),
                      SizedBox(width: 12.w),
                      Icon(
                        AppIcons.arrowForward,
                        color: AppColors.white,
                        size: 24.sp,
                      ),
                    ],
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

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.cart,
              size: 80.sp,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
            SizedBox(height: 16.h),
            Text('Your cart is empty', style: AppStyles.sectionTitle),
            SizedBox(height: 6.h),
            Text(
              'Add products and they will show up here.',
              textAlign: TextAlign.center,
              style: AppStyles.muted,
            ),
          ],
        ),
      ),
    );
  }
}
