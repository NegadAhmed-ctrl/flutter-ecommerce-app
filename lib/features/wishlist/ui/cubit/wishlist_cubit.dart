import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../commerce/data/models/product_model.dart';
import '../../data/wishlist_repo.dart';
import 'wishlist_state.dart';

class WishlistCubit extends Cubit<WishlistState> {
  final WishlistRepo _repo;

  WishlistCubit(this._repo) : super(WishlistInitial());

  /// آخر list اتأكدنا منها من السيرفر (أو بعد request نجح)
  List<ProductModel> _saved = [];

  /// المنتجات اللي ليها request شغال دلوقتي: id -> المنتج + هل هنضيفه ولا نشيله.
  /// طول ما المنتج هنا، ضغطة تانية على نفس القلب بتتجاهل.
  final Map<String, _PendingToggle> _pending = {};

  /// بيزيد مع كل request ينجح، عشان رد GET قديم مايمسحش تغيير أحدث منه
  int _version = 0;

  /// بيزيد مع reset()، عشان أي request كان شغال قبل الـ logout يتجاهل
  int _session = 0;

  bool isInWishlist(String productId) {
    final state = this.state;
    return state is WishlistSuccess && state.ids.contains(productId);
  }

  Future<void> getWishlist() async {
    if (state is! WishlistSuccess) emit(WishlistLoading());
    final session = _session;
    final version = _version;
    try {
      final products = await _repo.getWishlist();
      // لو حصل reset أو request نجح وإحنا مستنيين، الرد ده قديم
      if (session != _session || version != _version) return;
      _saved = products;
      _emitCurrent();
    } catch (e) {
      if (session != _session) return;
      if (state is! WishlistSuccess) emit(WishlistError(_message(e)));
    }
  }

  /// القلب بيتغير فوراً. لو الـ request فشل بيرجع زي ما كان،
  /// والـ method بترجع رسالة الـ error عشان الشاشة تعرض toast.
  Future<String?> toggle(ProductModel product) async {
    final id = product.id;
    if (_pending.containsKey(id)) return null; // فيه request شغال لنفس المنتج

    final add = !isInWishlist(id);
    final session = _session;
    _pending[id] = _PendingToggle(product, add);
    _emitCurrent();

    try {
      if (add) {
        await _repo.add(id);
      } else {
        await _repo.remove(id);
      }
      if (session != _session) return null;
      _pending.remove(id);
      // الرد فيه ids بس، فبنحدث الـ list بنفسنا بالمنتج اللي معانا
      _saved = [
        ..._saved.where((p) => p.id != id),
        if (add) product,
      ];
      _version++;
      _emitCurrent();
      // لما كل الـ requests تخلص نتأكد من السيرفر
      if (_pending.isEmpty) getWishlist();
      return null;
    } catch (e) {
      if (session != _session) return null;
      _pending.remove(id);
      _emitCurrent(); // يرجع القلب زي ما كان
      return _message(e);
    }
  }

  /// يمسح الـ wishlist من الـ app بس (للـ logout في Stage 6)
  void reset() {
    _session++;
    _saved = [];
    _pending.clear();
    emit(WishlistInitial());
  }

  // الـ list اللي بتتعرض = اللي اتأكدنا منه + التغييرات اللي لسه مستنية رد
  void _emitCurrent() {
    final products = _saved.where((p) => !_pending.containsKey(p.id)).toList();
    for (final pending in _pending.values) {
      if (pending.add) products.add(pending.product);
    }
    emit(WishlistSuccess(products));
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}

class _PendingToggle {
  final ProductModel product;
  final bool add;

  _PendingToggle(this.product, this.add);
}
