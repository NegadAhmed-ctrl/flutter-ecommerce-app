import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../cart/ui/cubit/cart_cubit.dart';
import '../../common/widgets/back_app_bar.dart';
import '../../common/widgets/favorite_button.dart';
import '../../common/widgets/quantity_pill.dart';
import '../data/models/product_model.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;
  bool isDescriptionExpanded = false;
  bool isAdding = false;

  ProductModel get product => widget.product;

  Future<void> _addToCart() async {
    setState(() => isAdding = true);
    final error = await context
        .read<CartCubit>()
        .addToCart(product.id, quantity: quantity);
    if (!mounted) return;
    setState(() => isAdding = false);
    ToastUtils.showToast(
      context,
      message: error ?? 'Added to cart',
      isError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = product.finalPrice * quantity;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BackAppBar(title: 'Product Details'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImageSlider(product: product),
                    SizedBox(height: 16.h),
                    Text(product.title, style: AppStyles.sectionTitle),
                    SizedBox(height: 8.h),

                    // السعر على الشمال، والعداد لازق في اليمين على نفس الخط
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8.w,
                            children: [
                              Text(
                                AppFormatters.price(product.finalPrice),
                                style: AppStyles.sectionTitle,
                              ),
                              if (product.hasDiscount)
                                Text(
                                  AppFormatters.price(product.price),
                                  style: AppStyles.oldPrice
                                      .copyWith(fontSize: 14.sp),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        QuantityPill(
                          quantity: quantity,
                          onMinus: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                          onPlus: () => setState(() => quantity++),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Sold + rating
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12.w,
                      runSpacing: 8.h,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            '${AppFormatters.number(product.sold)} Sold',
                            style: AppStyles.body,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.star,
                              color: Colors.amber,
                              size: 22.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '${product.ratingsAverage} '
                              '(${AppFormatters.number(product.ratingsQuantity)})',
                              style: AppStyles.body,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),

                    Text('Description', style: AppStyles.sectionTitle),
                    SizedBox(height: 8.h),
                    Text(
                      product.description,
                      maxLines: isDescriptionExpanded ? null : 3,
                      overflow: isDescriptionExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: AppStyles.muted.copyWith(fontSize: 15.sp),
                    ),
                    InkWell(
                      onTap: () => setState(
                        () => isDescriptionExpanded = !isDescriptionExpanded,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Text(
                          isDescriptionExpanded ? 'Read Less' : 'Read More',
                          style: AppStyles.body.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    // brand و category بس لو موجودين (من غير size أو color)
                    if (product.brandName.isNotEmpty ||
                        product.categoryName.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 8.h,
                        children: [
                          if (product.brandName.isNotEmpty)
                            _InfoChip(
                              icon: AppIcons.brand,
                              label: product.brandName,
                            ),
                          if (product.categoryName.isNotEmpty)
                            _InfoChip(
                              icon: AppIcons.category,
                              label: product.categoryName,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Total + Add to cart
            Padding(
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
                        // الزرار مقفول لحد ما الـ request يخلص
                        onPressed: isAdding ? null : _addToCart,
                        child: isAdding
                            ? SizedBox(
                                width: 22.r,
                                height: 22.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      AppIcons.addToCart,
                                      color: AppColors.white,
                                      size: 24.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'Add to cart',
                                      style: AppStyles.button.copyWith(
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.sidebarBackground,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18.sp, color: AppColors.primary),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageSlider extends StatefulWidget {
  final ProductModel product;

  const _ImageSlider({required this.product});

  @override
  State<_ImageSlider> createState() => _ImageSliderState();
}

class _ImageSliderState extends State<_ImageSlider> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  List<String> get images => widget.product.galleryImages;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, i) => CachedNetworkImage(
                imageUrl: images[i],
                fit: BoxFit.contain,
                width: double.infinity,
                placeholder: (_, __) => Container(color: Colors.grey.shade100),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade100,
                  child: const Icon(AppIcons.brokenImage),
                ),
              ),
            ),
            Positioned(
              top: 12.r,
              right: 12.r,
              child: FavoriteButton(product: widget.product, size: 24),
            ),
            if (images.length > 1)
              Positioned(
                bottom: 12.h,
                left: 0,
                right: 0,
                child: Center(
                  // خلفية غامقة شفافة ورا النقط عشان تبان على أي صورة
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(images.length, (i) {
                        final isActive = i == _currentIndex;
                        // الـ active: pill عريض أزرق، الباقي: نقط بيضا
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(horizontal: 3.w),
                          width: isActive ? 24.w : 8.r,
                          height: 8.r,
                          decoration: BoxDecoration(
                            color:
                                isActive ? AppColors.primary : AppColors.white,
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(color: AppColors.white),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
