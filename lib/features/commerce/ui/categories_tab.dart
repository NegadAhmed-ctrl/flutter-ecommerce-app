import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_colors.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({super.key});

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  int selectedCategoryIndex = 0;

  final List<String> categories = [
    "Men's Fashion",
    "Women's Fashion",
    "Skincare",
    "Beauty",
    "Cameras",
    "Laptops & Electronics",
    "Baby & Toys",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            children: [
              // Header Logo
              Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  AppAssets.routeLogo,
                  height: 30.h,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 16.h),

              // Search Bar & Cart Icon
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary, width: 1),
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search,
                              color: AppColors.primary, size: 24.sp),
                          SizedBox(width: 10.w),
                          Text(
                            "what do you search for?",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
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

              // Categories Body (Sidebar + Grid Content)
              Expanded(
                child: Row(
                  children: [
                    // Left Side Category List
                    Container(
                      width: 137.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF1F5),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          bool isSelected = selectedCategoryIndex == index;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedCategoryIndex = index;
                              });
                            },
                            child: Container(
                              height: 60.h,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: isSelected
                                    ? BorderRadius.only(
                                        topLeft: Radius.circular(10.r),
                                        bottomLeft: Radius.circular(10.r),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  if (isSelected)
                                    Container(
                                      width: 7.w,
                                      height: 60.h,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                    ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10.w),
                                      child: Text(
                                        categories[index],
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: AppColors.primary,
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
                    SizedBox(width: 16.w),

                    // Right Side Sub-categories Grid & Banner
                    Expanded(
                      child: Column(
                        children: [
                          // Banner
                          Container(
                            height: 100.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              color: AppColors.primary,
                              image: const DecorationImage(
                                image: AssetImage('assets/images/banner.png'),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Sub-category Title
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              categories[selectedCategoryIndex],
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),

                          // Sub-categories Items Grid
                          Expanded(
                            child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8.w,
                                mainAxisSpacing: 12.h,
                                childAspectRatio: 0.7,
                              ),
                              itemCount: 9,
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      "Item",
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.primary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
