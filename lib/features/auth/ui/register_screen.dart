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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _register(AuthCubit cubit) {
    if (formKey.currentState?.validate() == true) {
      cubit.register(
        nameController.text.trim(),
        emailController.text.trim(),
        phoneController.text.trim(),
        passwordController.text,
      );
    }
  }

  TextStyle get _labelStyle =>
      AppStyles.subtitle.copyWith(color: AppColors.white);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(AuthRepo()),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ToastUtils.showToast(context,
                message: state.message, isError: true);
          } else if (state is AuthSuccess) {
            ToastUtils.showToast(
              context,
              message: 'Account created successfully!',
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.homeRoute,
              (route) => false,
            );
          }
        },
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
                        SizedBox(height: 30.h),
                        Center(
                          child: Image.asset(
                            AppAssets.routeLogo,
                            height: 70.h,
                            color: AppColors.white,
                          ),
                        ),
                        SizedBox(height: 30.h),

                        // Full Name
                        Text('Full Name', style: _labelStyle),
                        SizedBox(height: 8.h),
                        CustomTextFormField(
                          controller: nameController,
                          hint: 'enter your full name',
                          validator: AppValidators.validateFullName,
                        ),
                        SizedBox(height: 16.h),

                        // Mobile Number
                        Text('Mobile Number', style: _labelStyle),
                        SizedBox(height: 8.h),
                        CustomTextFormField(
                          controller: phoneController,
                          hint: 'enter your mobile no.',
                          keyboardType: TextInputType.phone,
                          validator: AppValidators.validatePhoneNumber,
                        ),
                        SizedBox(height: 16.h),

                        // E-mail address
                        Text('E-mail address', style: _labelStyle),
                        SizedBox(height: 8.h),
                        CustomTextFormField(
                          controller: emailController,
                          hint: 'enter your email address',
                          keyboardType: TextInputType.emailAddress,
                          validator: AppValidators.validateEmail,
                        ),
                        SizedBox(height: 16.h),

                        // Password
                        Text('Password', style: _labelStyle),
                        SizedBox(height: 8.h),
                        CustomTextFormField(
                          controller: passwordController,
                          hint: 'enter your password',
                          isPassword: true,
                          validator: AppValidators.validatePassword,
                        ),
                        SizedBox(height: 50.h),

                        // Sign up Button
                        CustomElevatedButton(
                          text: isLoading ? 'Loading...' : 'Sign up',
                          onPressed: isLoading
                              ? null
                              : () => _register(context.read<AuthCubit>()),
                          backgroundColor: AppColors.white,
                          textStyle: AppStyles.button,
                        ),
                        SizedBox(height: 20.h),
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
