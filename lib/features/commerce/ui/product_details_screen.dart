import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/utils/app_colors.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int itemCount = 1;
  int selectedSizeIndex = 2; // Default 40
  int selectedColorIndex = 0;

  final List<int> sizes = [38, 39, 40, 41, 42];
  final List<Color> colors = [
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Product Details",
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: AppColors.primary, size: 24.sp),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.shopping_cart_outlined,
                color: AppColors.primary, size: 24.sp),
            onPressed: () {},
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
                    // Product Image Slider Box
                    Container(
                      height: 250.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.r),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.3)),
                        color: Colors.grey.shade100,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              Icons.image,
                              size: 100.sp,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          Positioned(
                            top: 12.h,
                            right: 12.w,
                            child: CircleAvatar(
                              radius: 18.r,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.favorite_border,
                                color: AppColors.primary,
                                size: 20.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Title & Price Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Nike Air Jordan",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          "EGP 3,500",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),

                    // Sold Status, Rating & Counter Row
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            "3,230 Sold",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(Icons.star, color: Colors.amber, size: 20.sp),
                        SizedBox(width: 4.w),
                        Text(
                          "4.8 (7,500)",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),

                        // Counter (Quantity)
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  if (itemCount > 1) {
                                    setState(() => itemCount--);
                                  }
                                },
                                child: Icon(Icons.remove_circle_outline,
                                    color: Colors.white, size: 22.sp),
                              ),
                              SizedBox(width: 12.w),
                              Text(
                                "$itemCount",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              InkWell(
                                onTap: () => setState(() => itemCount++),
                                child: Icon(Icons.add_circle_outline,
                                    color: Colors.white, size: 22.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Description
                    Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Nike is a multinational corporation that designs, develops, and sells athletic footwear, apparel, and accessories... Read More",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.primary.withOpacity(0.7),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Size Selection
                    Text(
                      "Size",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(sizes.length, (index) {
                        bool isSelected = selectedSizeIndex == index;
                        return InkWell(
                          onTap: () =>
                              setState(() => selectedSizeIndex = index),
                          child: Container(
                            margin: EdgeInsets.only(right: 12.w),
                            width: 38.w,
                            height: 38.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                "${sizes[index]}",
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 16.h),

                    // Color Selection
                    Text(
                      "Color",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(colors.length, (index) {
                        bool isSelected = selectedColorIndex == index;
                        return InkWell(
                          onTap: () =>
                              setState(() => selectedColorIndex = index),
                          child: Container(
                            margin: EdgeInsets.only(right: 12.w),
                            width: 36.w,
                            height: 36.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors[index],
                            ),
                            child: isSelected
                                ? Icon(Icons.check,
                                    color: Colors.white, size: 20.sp)
                                : null,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Add To Cart Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Total price",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.primary.withOpacity(0.6),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "EGP 3,500",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 24.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                      onPressed: () {},
                      icon: Icon(Icons.add_shopping_cart,
                          color: Colors.white, size: 20.sp),
                      label: Text(
                        "Add to cart",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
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
