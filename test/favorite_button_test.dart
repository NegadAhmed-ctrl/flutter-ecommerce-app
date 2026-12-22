import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/app_icons.dart';
import 'package:flutter_application_1/features/commerce/data/models/product_model.dart';
import 'package:flutter_application_1/features/common/widgets/favorite_button.dart';
import 'package:flutter_application_1/features/wishlist/data/wishlist_repo.dart';
import 'package:flutter_application_1/features/wishlist/ui/cubit/wishlist_cubit.dart';
import 'package:flutter_application_1/features/wishlist/ui/cubit/wishlist_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cubit للتست بس: بيحط wishlist جاهزة من غير API.
class _TestWishlistCubit extends WishlistCubit {
  _TestWishlistCubit() : super(WishlistRepo());

  void seed(List<ProductModel> products) => emit(WishlistSuccess(products));
}

ProductModel _product(String id) => ProductModel(
      id: id,
      title: id,
      description: '',
      price: 100,
      priceAfterDiscount: null,
      imageCover: '',
      images: const [],
      ratingsAverage: 0,
      ratingsQuantity: 0,
      sold: 0,
      categoryName: '',
      brandName: '',
      subcategoryIds: const [],
    );

/// نفس الشجرة في المرتين، والقلب في نفس المكان ومن غير key من بره:
/// ده بالظبط اللي بيحصل لكارت في GridView لما نتايج الـ Search تتغير.
Widget _app(WishlistCubit cubit, ProductModel product) => ScreenUtilInit(
      designSize: const Size(430, 932),
      builder: (_, __) => BlocProvider<WishlistCubit>.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(body: Center(child: FavoriteButton(product: product))),
        ),
      ),
    );

void main() {
  testWidgets(
      'FavoriteButton updates when the same slot gets a different product',
      (tester) async {
    final saved = _product('saved');
    final other = _product('other');
    final cubit = _TestWishlistCubit()..seed([saved]);
    addTearDown(cubit.close);

    await tester.pumpWidget(_app(cubit, saved));
    expect(find.byIcon(AppIcons.favoriteFilled), findsOneWidget);

    // نفس المكان، منتج تاني مش في الـ wishlist
    await tester.pumpWidget(_app(cubit, other));
    expect(find.byIcon(AppIcons.favoriteFilled), findsNothing);
    expect(find.byIcon(AppIcons.favorite), findsOneWidget);

    // ولما نرجع للمنتج المحفوظ القلب يتملي تاني
    await tester.pumpWidget(_app(cubit, saved));
    expect(find.byIcon(AppIcons.favoriteFilled), findsOneWidget);
  });
}
