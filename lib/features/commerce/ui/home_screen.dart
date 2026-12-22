import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../account/ui/account_tab.dart';
import '../../cart/ui/cubit/cart_cubit.dart';
import '../../common/utils/main_error_widget.dart';
import '../../common/utils/main_loading_widget.dart';
import '../../common/widgets/favorite_button.dart';
import '../../common/widgets/main_header.dart';
import '../../wishlist/ui/cubit/wishlist_cubit.dart';
import '../../wishlist/ui/wishlist_tab.dart';
import '../data/commerce_repo.dart';
import '../data/models/category_model.dart';
import '../data/models/product_model.dart';
import 'categories_tab.dart';
import 'cubit/categories_cubit.dart';
import 'cubit/categories_state.dart';
import 'cubit/products_cubit.dart';
import 'cubit/products_state.dart';
import 'cubit/subcategories_cubit.dart';
import 'product_details_screen.dart';

// الـ Home category مفيهاش منتجات في الـ API، فبنعرض Electronics
const String _homeSectionCategoryId = '6439d2d167d9aa4ca970649f';
const String _homeSectionTitle = 'Electronics';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _categoriesTabIndex = 1;

  int selectedIndex = 0;

  // بيتعمل مرة واحدة مع الـ State، مش مع كل build
  final CommerceRepo _repo = CommerceRepo();

  @override
  void initState() {
    super.initState();
    // نحمل الـ cart والـ wishlist أول ما الـ Home يفتح (الـ token بقى متخزن)
    context.read<CartCubit>().getCart();
    context.read<WishlistCubit>().getWishlist();
  }

  void _openCategoriesTab() {
    setState(() => selectedIndex = _categoriesTabIndex);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // CategoriesCubit واحد بيستخدمه الـ Home tab والـ Categories tab
        BlocProvider(create: (_) => CategoriesCubit(_repo)..getCategories()),
        BlocProvider(
          create: (_) => ProductsCubit(_repo)
            ..getProducts(categoryId: _homeSectionCategoryId),
        ),
        BlocProvider(create: (_) => SubcategoriesCubit(_repo)),
      ],
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: IndexedStack(
            index: selectedIndex,
            children: [
              _HomeTab(onOpenCategories: _openCategoriesTab),
              const CategoriesTab(),
              const WishlistTab(),
              const AccountTab(),
            ],
          ),
        ),
        bottomNavigationBar: _BottomNav(
          selectedIndex: selectedIndex,
          onTap: (i) => setState(() => selectedIndex = i),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Bottom navigation
// ---------------------------------------------------------------
class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.selectedIndex, required this.onTap});

  static const _icons = [
    AppIcons.home,
    AppIcons.categories,
    AppIcons.wishlist,
    AppIcons.account,
  ];

  static const _activeIcons = [
    AppIcons.homeActive,
    AppIcons.categoriesActive,
    AppIcons.wishlistActive,
    AppIcons.accountActive,
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(15.r)),
      child: Container(
        color: AppColors.primary,
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_icons.length, (i) {
              final isActive = i == selectedIndex;
              return GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  // الـ active: icon أزرق جوه دايرة بيضا 40
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? AppColors.white : Colors.transparent,
                  ),
                  child: Icon(
                    isActive ? _activeIcons[i] : _icons[i],
                    size: 26.sp,
                    color: isActive ? AppColors.primary : AppColors.white,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Home tab
// ---------------------------------------------------------------

// المقاسات الثابتة لخلية الـ category: دايرة 100 + مساحة لسطرين اسم
double get _categoryCircle => 100.r;
double get _categoryNameHeight => 40.h;
double get _categoryCellHeight => _categoryCircle + 8.h + _categoryNameHeight;
double get _categoryRowsGap => 24.h;

class _HomeTab extends StatelessWidget {
  final VoidCallback onOpenCategories;

  const _HomeTab({required this.onOpenCategories});

  @override
  Widget build(BuildContext context) {
    // الـ padding الأفقي على كل جزء لوحده، عشان القوايم الأفقية
    // توصل لحرف الشاشة (الـ padding بتاعها جوه الـ ListView)
    final side = EdgeInsets.symmetric(horizontal: 16.w);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: side, child: const MainHeader()),
          SizedBox(height: 16.h),
          Padding(padding: side, child: const _BannerSlider()),
          SizedBox(height: 24.h),
          Padding(
            padding: side,
            child: _SectionHeader(
              title: 'Categories',
              onViewAll: onOpenCategories,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: _categoryCellHeight * 2 + _categoryRowsGap,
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
                return _CategoriesRows(
                  categories: state.categories,
                  onTap: (category) {
                    // الضغط على category بيختارها ويفتح الـ Categories tab
                    context
                        .read<SubcategoriesCubit>()
                        .getSubcategories(category.id);
                    onOpenCategories();
                  },
                );
              },
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: side,
            child: Text(_homeSectionTitle, style: AppStyles.sectionTitle),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 250.h,
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state is ProductsError) {
                  return MainErrorWidget(
                    message: state.message,
                    onRetry: () => context
                        .read<ProductsCubit>()
                        .getProducts(categoryId: _homeSectionCategoryId),
                  );
                }
                if (state is! ProductsSuccess) {
                  return const MainLoadingWidget();
                }
                if (state.products.isEmpty) {
                  return Center(
                    child: Text('No products yet', style: AppStyles.body),
                  );
                }
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: side,
                  itemCount: state.products.length,
                  separatorBuilder: (_, __) => SizedBox(width: 16.w),
                  itemBuilder: (context, index) => _HomeProductCard(
                    key: ValueKey(state.products[index].id),
                    product: state.products[index],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

/// صفين categories بيتحركوا أفقي مع بعض. كل عمود فيه 2 categories.
class _CategoriesRows extends StatelessWidget {
  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onTap;

  const _CategoriesRows({required this.categories, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final columns = (categories.length / 2).ceil();
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: columns,
      separatorBuilder: (_, __) => SizedBox(width: 16.w),
      itemBuilder: (context, column) {
        final first = categories[column * 2];
        final second = column * 2 + 1 < categories.length
            ? categories[column * 2 + 1]
            : null;
        return Column(
          children: [
            _CategoryCell(category: first, onTap: () => onTap(first)),
            SizedBox(height: _categoryRowsGap),
            if (second != null)
              _CategoryCell(category: second, onTap: () => onTap(second))
            else
              SizedBox(height: _categoryCellHeight),
          ],
        );
      },
    );
  }
}

class _CategoryCell extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const _CategoryCell({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),
      child: SizedBox(
        width: _categoryCircle,
        height: _categoryCellHeight,
        child: Column(
          children: [
            // الدايرة مقاسها ثابت 100، مهما كان طول الاسم
            ClipOval(
              child: CachedNetworkImage(
                imageUrl: category.image,
                width: _categoryCircle,
                height: _categoryCircle,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.grey.shade200),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(AppIcons.brokenImage),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              height: _categoryNameHeight,
              child: Text(
                category.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.body.copyWith(height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppStyles.sectionTitle)),
        TextButton(
          onPressed: onViewAll,
          // من غير padding عشان النص يقف على الـ margin
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size(48.w, 32.h),
            alignment: Alignment.centerRight,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'view all',
            style: AppStyles.body.copyWith(color: AppColors.textDark),
          ),
        ),
      ],
    );
  }
}

/// كارت منتج في الـ Home: إطار رفيع، radius 15، والقلب جوه الصورة
class _HomeProductCard extends StatelessWidget {
  final ProductModel product;

  const _HomeProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15.r),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      ),
      child: Container(
        width: 158.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
              padding: EdgeInsets.all(8.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.body,
                  ),
                  SizedBox(height: 2.h),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerSlider extends StatefulWidget {
  const _BannerSlider();

  @override
  State<_BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<_BannerSlider> {
  final PageController _controller = PageController();

  final List<String> _banners = [
    AppAssets.banner,
    AppAssets.banner,
    AppAssets.banner,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // banner.png مقاسه 398x200 وفيه النقط بتاعته، فبنحافظ على نفس النسبة
    return AspectRatio(
      aspectRatio: 398 / 200,
      child: PageView.builder(
        controller: _controller,
        itemCount: _banners.length,
        itemBuilder: (context, i) => ClipRRect(
          borderRadius: BorderRadius.circular(15.r),
          child: Image.asset(
            _banners[i],
            width: double.infinity,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}
