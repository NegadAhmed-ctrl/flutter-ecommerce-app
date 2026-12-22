import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppStyles {
  static TextStyle get title => GoogleFonts.poppins(
        fontSize: 24.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get subtitle => GoogleFonts.poppins(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.normal,
        color: AppColors.textDark,
      );

  static TextStyle get hint => GoogleFonts.poppins(
        fontSize: 14.sp,
        color: AppColors.grey,
      );

  static TextStyle get button => GoogleFonts.poppins(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      );
}
