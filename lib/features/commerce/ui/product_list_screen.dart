import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../cart/ui/cubit/cart_cubit.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/main_header.dart';
import '../../common/widgets/product_card.dart';
import '../data/commerce_repo.dart';
import '../data/models/product_model.dart';
import 'cubit/products_cubit.dart';
import 'cubit/products_state.dart';
import 'product_details_screen.dart';

class ProductListScreen extends StatelessWidget {
  final String categoryId;

  /// null = كل منتجات الـ category (زرار "Shop Now")
  final String? subcategoryId;
  final String title;

  const ProductListScreen({
    super.key,
    required this.categoryId,
    this.subcategoryId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProductsCubit(CommerceRepo())..getProducts(categoryId: categoryId),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MainHeader(),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.primary,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.subtitle,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Expanded(
                  child: BlocBuilder<ProductsCubit, ProductsState>(
                    builder: (context, state) {
                      if (state is ProductsError) {
                        return MainErrorWidget(
                          message: state.message,
                          onRetry: () => context
                              .read<ProductsCubit>()
                              .getProducts(categoryId: categoryId),
                        );
                      }
                      if (state is! ProductsSuccess) {
                        return const MainLoadingWidget();
                      }
                      final products = _filter(state.products);
                      if (products.isEmpty) {
                        return const _EmptyProducts();
                      }
                      return GridView.builder(
                        itemCount: products.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                          mainAxisExtent: 237.h,
                        ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            onAddTap: () => _addToCart(context, product.id),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsScreen(product: product),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart(BuildContext context, String productId) async {
    final error = await context.read<CartCubit>().addToCart(productId);
    if (!context.mounted) return;
    ToastUtils.showToast(
      context,
      message: error ?? 'Added to cart',
      isError: error != null,
    );
  }

  // الـ API بيفلتر بالـ category بس، فالـ subcategory بنفلترها هنا
  List<ProductModel> _filter(List<ProductModel> products) {
    final id = subcategoryId;
    if (id == null) return products;
    return products.where((p) => p.subcategoryIds.contains(id)).toList();
  }
}

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80.sp,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
          SizedBox(height: 16.h),
          Text('No products yet', style: AppStyles.subtitle),
          SizedBox(height: 6.h),
          Text(
            'This section has no products right now.\nTry another one.',
            textAlign: TextAlign.center,
            style: AppStyles.body.copyWith(
              color: AppColors.textDark.withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: 16.h),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
            child: const Text('Go back'),
          ),
        ],
      ),
    );
  }
}
