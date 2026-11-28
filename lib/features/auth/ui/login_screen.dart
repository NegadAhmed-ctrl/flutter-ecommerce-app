import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../../core/utils/validators.dart';
import '../../common/widgets/custom_elevated_button.dart';
import '../../common/widgets/custom_text_form_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // مؤقت: هيتبدل بالـ Cubit لما نربط الـ API
  void _login() {
    if (formKey.currentState?.validate() == true) {
      ToastUtils.showToast(context, message: 'Login Successful!');
      Navigator.pushReplacementNamed(context, AppRoutes.homeRoute);
    }
  }

  // مؤقت: لسه مفيش endpoint للـ reset
  void _resetPassword() {
    if (nameController.text.trim().isEmpty) {
      ToastUtils.showToast(
        context,
        message: 'Please enter your username first',
        isError: true,
      );
      return;
    }
    ToastUtils.showToast(context, message: 'Password reset link sent!');
  }

  TextStyle get _labelStyle =>
      AppStyles.subtitle.copyWith(color: AppColors.white);

  TextStyle get _smallWhite => AppStyles.body.copyWith(color: AppColors.white);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 50.h),
                  Center(
                    child: Image.asset(
                      AppAssets.routeLogo,
                      height: 70.h,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 70.h),
                  Text(
                    'Welcome Back To Route',
                    style: AppStyles.title.copyWith(color: AppColors.white),
                  ),
                  Text(
                    'Please sign in with your mail',
                    style: AppStyles.subtitle.copyWith(
                      color: AppColors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 30.h),

                  // User Name
                  Text(
                    'User Name',
                    style: _labelStyle,
                  ),
                  SizedBox(height: 14.h),
                  CustomTextFormField(
                    controller: nameController,
                    hint: 'enter your name',
                    validator: AppValidators.validateFullName,
                  ),
                  SizedBox(height: 16.h),

                  // Password
                  Text('Password', style: _labelStyle),
                  SizedBox(height: 14.h),
                  CustomTextFormField(
                    controller: passwordController,
                    hint: 'enter your password',
                    isPassword: true,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'this field is required';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 8.h),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _resetPassword,
                      child: Text('Forgot password', style: _labelStyle),
                    ),
                  ),
                  SizedBox(height: 30.h),

                  // Login Button
                  CustomElevatedButton(
                    text: 'Login',
                    onPressed: _login,
                    backgroundColor: AppColors.white,
                    textStyle: AppStyles.button,
                  ),
                  SizedBox(height: 24.h),

                  // Register link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ", style: _labelStyle),
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.registerRoute,
                          );
                        },
                        child: Text(
                          'Create Account',
                          style: _labelStyle.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
