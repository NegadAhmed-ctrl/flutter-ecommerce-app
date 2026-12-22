import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/core/utils/app_colors.dart';
import 'package:flutter_application_1/core/utils/app_routes.dart';
import 'package:flutter_application_1/core/utils/cache_helper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      // لو فيه token متخزن يبقى المستخدم عامل login قبل كده
      final token = CacheHelper.getToken();
      final hasToken = token != null && token.isNotEmpty;
      Navigator.pushReplacementNamed(
        context,
        hasToken ? AppRoutes.homeRoute : AppRoutes.loginRoute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Image.asset(
          AppAssets.routeLogo,
          width: 200.w,
          color: AppColors.white,
        ),
      ),
    );
  }
}
