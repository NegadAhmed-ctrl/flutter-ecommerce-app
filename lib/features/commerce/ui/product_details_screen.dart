import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/app_styles.dart';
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

  ProductModel get product => widget.product;

  TextStyle get _mutedStyle => AppStyles.body.copyWith(
        color: AppColors.textDark.withValues(alpha: 0.6),
      );

  @override
  Widget build(BuildContext context) {
    final total = product.finalPrice * quantity;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Product Details', style: AppStyles.subtitle),
        actions: [
          // الـ search هيشتغل في Stage 6
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.primary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.primary,
            ),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cartRoute),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImageSlider(images: product.galleryImages),
                    SizedBox(height: 16.h),

                    // Title & price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(product.title, style: AppStyles.subtitle),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          AppFormatters.price(product.finalPrice),
                          style: AppStyles.subtitle,
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Sold, rating, quantity
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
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
                            style: AppStyles.body.copyWith(fontSize: 12.sp),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(Icons.star, color: Colors.amber, size: 20.sp),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            '${product.ratingsAverage} '
                            '(${AppFormatters.number(product.ratingsQuantity)})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.body.copyWith(fontSize: 12.sp),
                          ),
                        ),
                        const Spacer(),
                        _QuantityPill(
                          quantity: quantity,
                          onMinus: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                          onPlus: () => setState(() => quantity++),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Description
                    Text('Description', style: AppStyles.subtitle),
                    SizedBox(height: 8.h),
                    Text(
                      product.description,
                      maxLines: isDescriptionExpanded ? null : 3,
                      overflow: isDescriptionExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: _mutedStyle,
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
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Total + Add to cart
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total price', style: _mutedStyle),
                      SizedBox(height: 4.h),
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
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                        // هيتربط بالـ CartCubit في Stage 4
                        onPressed: () {},
                        icon: Icon(
                          Icons.add_shopping_cart,
                          color: AppColors.white,
                          size: 20.sp,
                        ),
                        label: Text(
                          'Add to cart',
                          style: AppStyles.body.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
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

class _ImageSlider extends StatefulWidget {
  final List<String> images;

  const _ImageSlider({required this.images});

  @override
  State<_ImageSlider> createState() => _ImageSliderState();
}

class _ImageSliderState extends State<_ImageSlider> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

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
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, i) => CachedNetworkImage(
                imageUrl: widget.images[i],
                fit: BoxFit.contain,
                width: double.infinity,
                placeholder: (_, __) => Container(color: Colors.grey.shade100),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade100,
                  child: const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            // الـ heart هيتربط في Stage 5
            Positioned(
              top: 12.r,
              right: 12.r,
              child: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.favorite_border,
                  color: AppColors.primary,
                  size: 20.sp,
                ),
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                bottom: 12.h,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.images.length, (i) {
                    final isActive = i == _currentIndex;
                    // الـ active: pill عريض أزرق، الباقي: نقط outlined
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(horizontal: 3.w),
                      width: isActive ? 24.w : 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(color: AppColors.primary),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuantityPill extends StatelessWidget {
  final int quantity;
  final VoidCallback? onMinus;
  final VoidCallback onPlus;

  const _QuantityPill({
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
              Icons.remove_circle_outline,
              color: onMinus == null
                  ? AppColors.white.withValues(alpha: 0.5)
                  : AppColors.white,
              size: 24.sp,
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
              Icons.add_circle_outline,
              color: AppColors.white,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }
}
