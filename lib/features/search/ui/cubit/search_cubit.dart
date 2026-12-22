import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../commerce/data/commerce_repo.dart';
import '../../../commerce/data/models/product_model.dart';
import 'search_state.dart';

/// الـ API مش بيدعم البحث (keyword مش بيرجع حاجة)، فبنحمل كل المنتجات
/// مرة واحدة وبنفلتر في الـ app بالـ title واسم الـ category.
class SearchCubit extends Cubit<SearchState> {
  final CommerceRepo _repo;

  SearchCubit(this._repo) : super(SearchInitial());

  List<ProductModel> _allProducts = [];
  String _query = '';
  Timer? _debounce;

  Future<void> loadProducts() async {
    emit(SearchLoading());
    try {
      _allProducts = await _repo.getAllProducts();
      if (isClosed) return;
      _applyFilter();
    } catch (e) {
      if (isClosed) return;
      emit(SearchError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// بتتنادي مع كل حرف. الـ debounce بيستنى 300ms من آخر حرف قبل الفلترة.
  void search(String query) {
    _query = query.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      // لو المنتجات لسه بتتحمل، الفلترة هتحصل لما تخلص
      if (state is SearchSuccess) _applyFilter();
    });
  }

  void _applyFilter() {
    final q = _query.toLowerCase();
    final results = q.isEmpty
        ? <ProductModel>[]
        : _allProducts
            .where((p) =>
                p.title.toLowerCase().contains(q) ||
                p.categoryName.toLowerCase().contains(q))
            .toList();
    emit(SearchSuccess(_query, results));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
