import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/ui/login_screen.dart';
import 'package:flutter_application_1/features/auth/ui/register_screen.dart';
import 'package:flutter_application_1/features/cart/data/cart_repo.dart';
import 'package:flutter_application_1/features/cart/ui/cart_screen.dart';
import 'package:flutter_application_1/features/cart/ui/cubit/cart_cubit.dart';
import 'package:flutter_application_1/features/commerce/ui/home_screen.dart';
import 'package:flutter_application_1/features/search/ui/search_screen.dart';
import 'package:flutter_application_1/features/splash/splash_screen.dart';
import 'package:flutter_application_1/features/wishlist/data/wishlist_repo.dart';
import 'package:flutter_application_1/features/wishlist/ui/cubit/wishlist_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/utils/app_routes.dart';
import 'core/utils/app_theme.dart';
import 'core/utils/cache_helper.dart';
import 'core/utils/session_manager.dart';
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
    // CartCubit و WishlistCubit فوق الـ MaterialApp عشان كل الشاشات تشوف نفس البيانات
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CartCubit(CartRepo())),
        BlocProvider(create: (_) => WishlistCubit(WishlistRepo())),
      ],
      child: ScreenUtilInit(
        designSize: const Size(430, 932),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            // بيخلي SessionManager يعمل navigation من أي حتة (زي الـ 401)
            navigatorKey: SessionManager.navigatorKey,
            initialRoute: AppRoutes.splashRoute,
            routes: {
              AppRoutes.splashRoute: (context) => const SplashScreen(),
              AppRoutes.loginRoute: (context) => const LoginScreen(),
              AppRoutes.registerRoute: (context) => const RegisterScreen(),
              AppRoutes.homeRoute: (context) => const HomeScreen(),
              AppRoutes.cartRoute: (context) => const CartScreen(),
              AppRoutes.searchRoute: (context) => const SearchScreen(),
            },
            theme: AppTheme.lightTheme,
          );
        },
      ),
    );
  }
}
