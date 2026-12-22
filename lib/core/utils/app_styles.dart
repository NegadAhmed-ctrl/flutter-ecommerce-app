import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// المقاسات من Figma: عنوان الـ app bar 20، عناوين الأقسام واسم المنتج
/// والسعر 18، نص الأزرار 20، الوصف وأسماء الأقسام 14-16.
class AppStyles {
  /// العنوان الكبير في شاشات الـ Login / Register
  static TextStyle get title => GoogleFonts.poppins(
        fontSize: 24.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get appBarTitle => GoogleFonts.poppins(
        fontSize: 20.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  /// عناوين الأقسام، اسم المنتج، والسعر
  static TextStyle get sectionTitle => GoogleFonts.poppins(
        fontSize: 18.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get subtitle => GoogleFonts.poppins(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get bodyLarge => GoogleFonts.poppins(
        fontSize: 16.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark,
      );

  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark,
      );

  /// نص باهت (navy بشفافية 60%)
  static TextStyle get muted => GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark.withValues(alpha: 0.6),
      );

  /// السعر القديم المشطوب
  static TextStyle get oldPrice => GoogleFonts.poppins(
        fontSize: 12.sp,
        color: AppColors.primary.withValues(alpha: 0.6),
        decoration: TextDecoration.lineThrough,
        decorationColor: AppColors.primary.withValues(alpha: 0.6),
      );

  static TextStyle get hint => GoogleFonts.poppins(
        fontSize: 14.sp,
        color: AppColors.grey,
      );

  /// نص الأزرار. اللون بيتغير بـ copyWith حسب خلفية الزرار
  static TextStyle get button => GoogleFonts.poppins(
        fontSize: 20.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.primary,
      );
}
