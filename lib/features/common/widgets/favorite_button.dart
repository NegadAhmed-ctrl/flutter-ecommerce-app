import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../commerce/data/models/product_model.dart';
import '../../wishlist/ui/cubit/wishlist_cubit.dart';
import '../../wishlist/ui/cubit/wishlist_state.dart';

/// القلب: دايرة بيضا بظل خفيف. outline = مش محفوظ، مليان أزرق = محفوظ.
/// بيقرا من WishlistCubit، فكل القلوب لنفس المنتج بتتغير مع بعض.
class FavoriteButton extends StatelessWidget {
  final ProductModel product;
  final double size;

  const FavoriteButton({super.key, required this.product, this.size = 22});

  Future<void> _toggle(BuildContext context) async {
    final error = await context.read<WishlistCubit>().toggle(product);
    if (error == null || !context.mounted) return;
    ToastUtils.showToast(context, message: error, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    // BlocSelector: بيعمل rebuild بس لما قيمة القلب ده تتغير.
    // الـ key مهم: BlocSelector بيحفظ آخر قيمة في الـ State بتاعه، ومش بيحسبها
    // تاني لما الـ widget يتعمله update بمنتج تاني في نفس المكان (زي نتايج
    // الـ Search لما تتغير). ValueKey بالـ id بيعمل State جديد لكل منتج.
    return BlocSelector<WishlistCubit, WishlistState, bool>(
      key: ValueKey(product.id),
      selector: (state) =>
          state is WishlistSuccess && state.ids.contains(product.id),
      builder: (context, isFavorite) {
        return InkWell(
          onTap: () => _toggle(context),
          customBorder: const CircleBorder(),
          child: Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Icon(
              isFavorite ? AppIcons.favoriteFilled : AppIcons.favorite,
              color: AppColors.primary,
              size: size.sp,
            ),
          ),
        );
      },
    );
  }
}
