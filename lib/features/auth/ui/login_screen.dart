import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_routes.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../../core/utils/validators.dart';
import '../../common/widgets/custom_elevated_button.dart';
import '../../common/widgets/custom_text_form_field.dart';
import '../data/auth_repo.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _login(AuthCubit cubit) {
    if (formKey.currentState?.validate() == true) {
      cubit.login(emailController.text.trim(), passwordController.text);
    }
  }

  // لسه مفيش endpoint للـ reset في المشروع
  void _resetPassword() {
    ToastUtils.showToast(context, message: 'Coming soon');
  }

  TextStyle get _labelStyle =>
      AppStyles.subtitle.copyWith(color: AppColors.white);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(AuthRepo()),
      child: BlocConsumer<AuthCubit, AuthState>(
        // listener: للحاجات اللي بتحصل مرة واحدة (toast, navigation)
        listener: (context, state) {
          if (state is AuthError) {
            ToastUtils.showToast(context, message: state.message, isError: true);
          } else if (state is AuthSuccess) {
            ToastUtils.showToast(context, message: 'Login Successful!');
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.homeRoute,
              (route) => false,
            );
          }
        },
        // builder: بيرسم الشاشة حسب الـ state
        builder: (context, state) {
          final isLoading = state is AuthLoading;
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
                          style:
                              AppStyles.title.copyWith(color: AppColors.white),
                        ),
                        Text(
                          'Please sign in with your mail',
                          style: AppStyles.subtitle.copyWith(
                            color: AppColors.white.withValues(alpha: 0.7),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        SizedBox(height: 30.h),

                        // E-mail
                        Text('E-mail', style: _labelStyle),
                        SizedBox(height: 14.h),
                        CustomTextFormField(
                          controller: emailController,
                          hint: 'enter your email',
                          keyboardType: TextInputType.emailAddress,
                          validator: AppValidators.validateEmail,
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

                        // Login Button: null onPressed = الزرار مقفول
                        CustomElevatedButton(
                          text: isLoading ? 'Loading...' : 'Login',
                          onPressed: isLoading
                              ? null
                              : () => _login(context.read<AuthCubit>()),
                          backgroundColor: AppColors.white,
                          textStyle: AppStyles.button,
                        ),
                        SizedBox(height: 24.h),

                        // Register link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Don't have an account? ",
                                style: _labelStyle),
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
        },
      ),
    );
  }
}
