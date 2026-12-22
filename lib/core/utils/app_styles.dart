import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

/// المقاسات من Figma: عنوان الـ app bar 20، عناوين الأقسام واسم المنتج
/// والسعر 18، نص الأزرار 20، الوصف وأسماء الأقسام 14-16.
class AppStyles {
  /// Poppins من assets/fonts (متسجل في pubspec.yaml)، بيشتغل من غير نت
  static const String fontFamily = 'Poppins';

  /// العنوان الكبير في شاشات الـ Login / Register
  static TextStyle get title => TextStyle(
        fontFamily: fontFamily,
        fontSize: 24.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get appBarTitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  /// عناوين الأقسام، اسم المنتج، والسعر
  static TextStyle get sectionTitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get subtitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get bodyLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark,
      );

  static TextStyle get body => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark,
      );

  /// نص باهت (navy بشفافية 60%)
  static TextStyle get muted => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark.withValues(alpha: 0.6),
      );

  /// السعر القديم المشطوب
  static TextStyle get oldPrice => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.sp,
        color: AppColors.primary.withValues(alpha: 0.6),
        decoration: TextDecoration.lineThrough,
        decorationColor: AppColors.primary.withValues(alpha: 0.6),
      );

  static TextStyle get hint => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.sp,
        color: AppColors.grey,
      );

  /// نص الأزرار. اللون بيتغير بـ copyWith حسب خلفية الزرار
  static TextStyle get button => TextStyle(
        fontFamily: fontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.primary,
      );
}
