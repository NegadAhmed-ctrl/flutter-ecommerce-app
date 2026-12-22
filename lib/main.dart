import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/ui/login_screen.dart';
import 'package:flutter_application_1/features/auth/ui/register_screen.dart';
import 'package:flutter_application_1/features/commerce/ui/cart_screen.dart';
import 'package:flutter_application_1/features/commerce/ui/home_screen.dart';
import 'package:flutter_application_1/features/commerce/ui/product_details_screen.dart';
import 'package:flutter_application_1/features/splash/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/utils/app_routes.dart';
import 'core/utils/app_theme.dart';
import 'core/utils/cache_helper.dart';
import 'core/utils/my_bloc_observer.dart';

Future<void> main() async {
  // لازم قبل أي await في main عشان الـ plugins (shared_preferences) تشتغل
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  Bloc.observer = MyBlocObserver();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: AppRoutes.splashRoute,
          routes: {
            AppRoutes.splashRoute: (context) => const SplashScreen(),
            AppRoutes.loginRoute: (context) => const LoginScreen(),
            AppRoutes.registerRoute: (context) => const RegisterScreen(),
            AppRoutes.homeRoute: (context) => const HomeScreen(),
            AppRoutes.cartRoute: (context) => const CartScreen(),
            AppRoutes.productRoute: (context) => const ProductDetailsScreen(),
          },
          theme: AppTheme.lightTheme,
        );
      },
    );
  }
}
