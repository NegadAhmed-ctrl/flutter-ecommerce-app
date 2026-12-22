import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../commerce/data/commerce_repo.dart';
import '../../commerce/ui/product_details_screen.dart';
import '../../common/utils/add_to_cart.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/product_card.dart';
import 'cubit/search_cubit.dart';
import 'cubit/search_state.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(CommerceRepo())..loadProducts(),
      child: Builder(
        // Builder عشان الـ context اللي جوه يبقى تحت الـ BlocProvider
        builder: (context) => Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            surfaceTintColor: AppColors.white,
            leading: IconButton(
              icon: Icon(AppIcons.back, color: AppColors.primary, size: 26.sp),
              onPressed: () => Navigator.pop(context),
            ),
            titleSpacing: 0,
            title: Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: TextField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: context.read<SearchCubit>().search,
                style: AppStyles.body,
                decoration: InputDecoration(
                  hintText: 'what do you search for?',
                  hintStyle: AppStyles.hint,
                  prefixIcon: Icon(AppIcons.search,
                      color: AppColors.primary, size: 24.sp),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25.r),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25.r),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) {
                  if (state is SearchError) {
                    return MainErrorWidget(
                      message: state.message,
                      onRetry: () => context.read<SearchCubit>().loadProducts(),
                    );
                  }
                  if (state is! SearchSuccess) {
                    return const MainLoadingWidget();
                  }
                  if (state.query.isEmpty) {
                    return const _SearchMessage(
                      icon: AppIcons.search,
                      text: 'Search by product or category name',
                    );
                  }
                  if (state.results.isEmpty) {
                    return _SearchMessage(
                      icon: AppIcons.searchOff,
                      text: 'No results for "${state.query}"',
                    );
                  }
                  return GridView.builder(
                    itemCount: state.results.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 16.h,
                      mainAxisExtent: 237.h,
                    ),
                    itemBuilder: (context, index) {
                      final product = state.results[index];
                      return ProductCard(
                        key: ValueKey(product.id),
                        product: product,
                        onAddTap: () => addToCartWithToast(context, product.id),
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
          ),
        ),
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SearchMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 72.sp,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
          SizedBox(height: 12.h),
          Text(
            text,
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
