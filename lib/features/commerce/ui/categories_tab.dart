import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/main_header.dart';
import '../data/models/category_model.dart';
import '../data/models/subcategory_model.dart';
import 'cubit/categories_cubit.dart';
import 'cubit/categories_state.dart';
import 'cubit/subcategories_cubit.dart';
import 'cubit/subcategories_state.dart';
import 'product_list_screen.dart';

/// الـ CategoriesCubit و SubcategoriesCubit جايين من HomeScreen.
class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoriesCubit, CategoriesState>(
      // أول ما الـ categories توصل، لو مفيش category مختارة نختار الأولى
      listener: (context, state) {
        final subCubit = context.read<SubcategoriesCubit>();
        if (state is CategoriesSuccess &&
            state.categories.isNotEmpty &&
            subCubit.selectedCategoryId == null) {
          subCubit.getSubcategories(state.categories.first.id);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          children: [
            const MainHeader(),
            SizedBox(height: 16.h),
            Expanded(
              child: BlocBuilder<CategoriesCubit, CategoriesState>(
                builder: (context, state) {
                  if (state is CategoriesError) {
                    return MainErrorWidget(
                      message: state.message,
                      onRetry: () =>
                          context.read<CategoriesCubit>().getCategories(),
                    );
                  }
                  if (state is! CategoriesSuccess) {
                    return const MainLoadingWidget();
                  }
                  if (state.categories.isEmpty) {
                    return Center(
                      child: Text('No categories yet', style: AppStyles.body),
                    );
                  }
                  return _CategoriesBody(categories: state.categories);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesBody extends StatelessWidget {
  final List<CategoryModel> categories;

  const _CategoriesBody({required this.categories});

  @override
  Widget build(BuildContext context) {
    // BlocBuilder هنا عشان الـ sidebar والـ grid يتحدثوا مع كل اختيار
    return BlocBuilder<SubcategoriesCubit, SubcategoriesState>(
      builder: (context, subState) {
        final cubit = context.read<SubcategoriesCubit>();
        final selected = categories.firstWhere(
          (c) => c.id == cubit.selectedCategoryId,
          orElse: () => categories.first,
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Sidebar(
              categories: categories,
              selectedId: selected.id,
              onTap: (id) => cubit.getSubcategories(id),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.name,
                    style: AppStyles.subtitle.copyWith(fontSize: 14.sp),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12.h),
                  _CategoryBanner(
                    title: selected.name,
                    // Shop Now: كل منتجات الـ category من غير فلترة
                    onShopNow: () => _openProducts(
                      context,
                      categoryId: selected.id,
                      title: selected.name,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: _SubcategoriesGrid(
                      state: subState,
                      onRetry: () => cubit.getSubcategories(selected.id),
                      onSubcategoryTap: (sub) => _openProducts(
                        context,
                        categoryId: selected.id,
                        subcategoryId: sub.id,
                        title: sub.name,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

void _openProducts(
  BuildContext context, {
  required String categoryId,
  String? subcategoryId,
  required String title,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProductListScreen(
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        title: title,
      ),
    ),
  );
}

class _Sidebar extends StatelessWidget {
  final List<CategoryModel> categories;
  final String selectedId;
  final ValueChanged<String> onTap;

  const _Sidebar({
    required this.categories,
    required this.selectedId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 137.w,
      decoration: BoxDecoration(
        color: AppColors.sidebarBackground,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = category.id == selectedId;
            return InkWell(
              onTap: isSelected ? null : () => onTap(category.id),
              child: Container(
                height: 66.h,
                color: isSelected ? AppColors.white : Colors.transparent,
                child: Row(
                  children: [
                    // الشريط الأزرق على شمال العنصر المختار
                    Container(
                      width: 7.w,
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          category.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.body.copyWith(
                            fontSize: 14.sp,
                            fontWeight: isSelected
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryBanner extends StatelessWidget {
  final String title;
  final VoidCallback onShopNow;

  const _CategoryBanner({required this.title, required this.onShopNow});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94.h,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.subtitle.copyWith(color: AppColors.white),
          ),
          SizedBox(
            height: 28.h,
            child: ElevatedButton(
              onPressed: onShopNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                'Shop Now',
                style: AppStyles.body.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubcategoriesGrid extends StatelessWidget {
  final SubcategoriesState state;
  final VoidCallback onRetry;

  final ValueChanged<SubcategoryModel> onSubcategoryTap;

  const _SubcategoriesGrid({
    required this.state,
    required this.onRetry,
    required this.onSubcategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    if (state is SubcategoriesError) {
      return MainErrorWidget(message: state.message, onRetry: onRetry);
    }
    if (state is! SubcategoriesSuccess) {
      return const MainLoadingWidget();
    }
    if (state.subcategories.isEmpty) {
      return Center(
        child: Text('No subcategories yet', style: AppStyles.body),
      );
    }
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8.w,
        mainAxisExtent: 112.h,
      ),
      itemCount: state.subcategories.length,
      itemBuilder: (context, index) => _SubcategoryTile(
        subcategory: state.subcategories[index],
        onTap: () => onSubcategoryTap(state.subcategories[index]),
      ),
    );
  }
}

class _SubcategoryTile extends StatelessWidget {
  final SubcategoryModel subcategory;

  final VoidCallback onTap;

  const _SubcategoryTile({required this.subcategory, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Column(
        children: [
          // مفيش صورة في الـ API، فبنعرض مربع فاتح فيه icon
          Container(
            width: 70.r,
            height: 70.r,
            decoration: BoxDecoration(
              color: AppColors.sidebarBackground,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.category_outlined,
              color: AppColors.primary,
              size: 30.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            subcategory.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.body.copyWith(fontSize: 11.sp, height: 1.2),
          ),
        ],
      ),
    );
  }
}
