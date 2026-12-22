import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/cart_repo.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepo _repo;

  CartCubit(this._repo) : super(CartInitial());

  /// true طول ما فيه request شغال، عشان نمنع الضغط المتكرر
  bool _isBusy = false;

  Future<void> getCart() async {
    if (state is! CartSuccess) emit(CartLoading());
    try {
      final cart = await _repo.getCart();
      emit(CartSuccess(cart));
    } catch (e) {
      emit(CartError(_message(e)));
    }
  }

  /// [quantity] من شاشة الـ details. الـ API بيزود 1 بس،
  /// فلو الكمية أكبر من 1 بنظبط الـ count بعدها.
  /// بترجع null لو نجحت، أو رسالة الـ error.
  Future<String?> addToCart(String productId, {int quantity = 1}) {
    return _runAction(() async {
      final newCount = await _repo.addToCart(productId);
      if (quantity > 1) {
        // newCount فيه الـ 1 اللي لسه اتضاف، فبنزود الباقي
        await _repo.updateCount(productId, newCount - 1 + quantity);
      }
    });
  }

  Future<String?> updateCount(String productId, int count) {
    return _runAction(() => _repo.updateCount(productId, count));
  }

  Future<String?> removeItem(String productId) {
    return _runAction(() => _repo.removeItem(productId));
  }

  /// يمسح الـ cart من الـ app بس (هيستخدم في الـ logout في Stage 6)
  void reset() => emit(CartInitial());

  // نفس الخطوات لكل action: نقفل الزراير، ننفذ، وبعدين GET /cart
  // ونعرض رده هو (رد الـ POST فيه الـ product مجرد id).
  Future<String?> _runAction(Future<void> Function() action) async {
    if (_isBusy) return 'Please wait...';
    _isBusy = true;
    final current = state;
    if (current is CartSuccess) {
      emit(CartSuccess(current.cart, isUpdating: true));
    }
    try {
      await action();
      final cart = await _repo.getCart();
      emit(CartSuccess(cart));
      return null;
    } catch (e) {
      // نرجع للـ cart اللي كانت معروضة قبل الـ action،
      // ولو مكانتش اتحملت أصلاً نحاول نحملها
      if (current is CartSuccess) {
        emit(CartSuccess(current.cart));
      } else {
        await getCart();
      }
      return _message(e);
    } finally {
      _isBusy = false;
    }
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
