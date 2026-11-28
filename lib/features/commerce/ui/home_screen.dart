import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../data/commerce_repo.dart';
import '../data/models/product_model.dart';
import 'cubit/categories_cubit.dart';
import 'cubit/categories_state.dart';
import 'cubit/products_cubit.dart';
import 'cubit/products_state.dart';

// الـ category اللي هنعرض منتجاتها مكان "Home Appliance"
// Electronics = 6439d2d167d9aa4ca970649f ، Home = 6439d3e067d9aa4ca97064c3
const String _homeSectionCategoryId = '6439d2d167d9aa4ca970649f';
const String _homeSectionTitle = 'Home Appliance';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> _tabs = const [
    _HomeTab(),
    Center(child: Text('Categories')),
    Center(child: Text('Wishlist')),
    Center(child: Text('Account')),
  ];

  @override
  Widget build(BuildContext context) {
    final repo = CommerceRepo();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CategoriesCubit(repo)..getCategories()),
        BlocProvider(
          create: (_) => ProductsCubit(repo)
            ..getProducts(categoryId: _homeSectionCategoryId),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: IndexedStack(index: selectedIndex, children: _tabs),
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
    Icons.home_outlined,
    Icons.grid_view_outlined,
    Icons.favorite_border,
    Icons.person_outline,
  ];

  static const _activeIcons = [
    Icons.home,
    Icons.grid_view,
    Icons.favorite,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(15.r)),
      child: Container(
        color: AppColors.primary,
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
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
                  padding: EdgeInsets.all(10.r),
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
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            AppAssets.routeLogo,
            height: 30.h,
            color: AppColors.primary,
          ),
          SizedBox(height: 16.h),

          // Search bar + cart
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AppColors.primary, size: 24.sp),
                      SizedBox(width: 10.w),
                      Text('what do you search for?', style: AppStyles.hint),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.primary,
                  size: 28.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          const _BannerSlider(),
          SizedBox(height: 20.h),

          _SectionHeader(title: 'Categories', onViewAll: () {}),
          SizedBox(height: 10.h),

          // Categories من الـ API
          SizedBox(
            height: 250.h,
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, state) {
                if (state is CategoriesLoading || state is CategoriesInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (state is CategoriesError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message, style: AppStyles.body),
                        TextButton(
                          onPressed: () =>
                              context.read<CategoriesCubit>().getCategories(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                final categories = (state as CategoriesSuccess).categories;
                return GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.w,
                    crossAxisSpacing: 8.h,
                    mainAxisExtent: 100.w,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Column(
                      children: [
                        // Image takes the remaining height so the cell never overflows
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: category.image,
                                fit: BoxFit.cover,
                                placeholder: (_, __) =>
                                    Container(color: Colors.grey.shade200),
                                errorWidget: (_, __, ___) => Container(
                                  color: Colors.grey.shade200,
                                  child:
                                      const Icon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          category.name,
                          style: AppStyles.body.copyWith(
                            fontSize: 12.sp,
                            color: AppColors.primary,
                          ),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(height: 16.h),

          Text(
            _homeSectionTitle,
            style: AppStyles.title.copyWith(fontSize: 18.sp),
          ),
          SizedBox(height: 12.h),

          // Products من الـ API
          SizedBox(
            height: 230.h,
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state is ProductsLoading || state is ProductsInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (state is ProductsError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message, style: AppStyles.body),
                        TextButton(
                          onPressed: () => context
                              .read<ProductsCubit>()
                              .getProducts(categoryId: _homeSectionCategoryId),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                final products = (state as ProductsSuccess).products;
                if (products.isEmpty) {
                  return Center(
                    child: Text('No products found', style: AppStyles.body),
                  );
                }
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (_, __) => SizedBox(width: 12.w),
                  itemBuilder: (context, index) =>
                      _ProductCard(product: products[index]),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppStyles.title.copyWith(fontSize: 18.sp)),
        TextButton(
          onPressed: onViewAll,
          child: Text(
            'view all',
            style: AppStyles.body.copyWith(
              fontSize: 12.sp,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15.r),
                    child: CachedNetworkImage(
                      imageUrl: product.imageCover,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: Colors.grey.shade200),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8.r,
                  right: 8.r,
                  child: CircleAvatar(
                    radius: 12.r,
                    backgroundColor: AppColors.white,
                    child: Icon(
                      Icons.favorite_border,
                      size: 14.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            product.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.body.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Text(
                'EGP ${product.finalPrice}',
                style: AppStyles.body.copyWith(fontSize: 12.sp),
              ),
              if (product.hasDiscount) ...[
                SizedBox(width: 6.w),
                Text(
                  '${product.price}',
                  style: AppStyles.hint.copyWith(
                    fontSize: 10.sp,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
        ],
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
    // banner.png is 398x200 — match its ratio so the full image shows
    // (it already contains its own page dots, so we don't draw extra ones).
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
