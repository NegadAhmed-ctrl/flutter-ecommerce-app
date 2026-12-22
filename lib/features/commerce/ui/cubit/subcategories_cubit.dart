import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/commerce_repo.dart';
import '../../data/models/subcategory_model.dart';
import 'subcategories_state.dart';

class SubcategoriesCubit extends Cubit<SubcategoriesState> {
  final CommerceRepo _repo;

  SubcategoriesCubit(this._repo) : super(SubcategoriesInitial());

  // الـ category المختارة دلوقتي في الـ sidebar
  String? selectedCategoryId;

  List<SubcategoryModel> _subcategories = [];

  /// categoryId -> طلب منتجات القسم (عشان يتعمل مرة واحدة بس لكل قسم)
  final Map<String, Future<Map<String, String>>> _coverRequests = {};

  /// categoryId -> الصور بعد ما الطلب يخلص
  final Map<String, Map<String, String>> _covers = {};

  Future<void> getSubcategories(String categoryId) async {
    selectedCategoryId = categoryId;
    emit(SubcategoriesLoading());
    // صور الـ tiles في طلب لوحده، من غير ما نستناه عشان الأسماء تظهر بسرعة
    _loadCovers(categoryId);
    try {
      final subcategories = await _repo.getSubcategories(categoryId);
      // لو اليوزر داس على category تانية قبل ما الـ response ده يوصل،
      // يبقى الـ response ده قديم ونتجاهله
      if (categoryId != selectedCategoryId || isClosed) return;
      _subcategories = subcategories;
      _emitSuccess(categoryId);
    } catch (e) {
      if (categoryId != selectedCategoryId || isClosed) return;
      emit(SubcategoriesError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _loadCovers(String categoryId) async {
    final request =
        _coverRequests.putIfAbsent(categoryId, () => _fetchCovers(categoryId));
    try {
      _covers[categoryId] = await request;
    } catch (_) {
      // نشيل الطلب الفاشل عشان نحاول تاني المرة الجاية، ونعرض الأيقونات
      _coverRequests.remove(categoryId);
      _covers[categoryId] = {};
    }
    // نحدث الشاشة بس لو لسه نفس الـ category والأسماء ظاهرة
    if (categoryId == selectedCategoryId &&
        state is SubcategoriesSuccess &&
        !isClosed) {
      _emitSuccess(categoryId);
    }
  }

  // أول منتج في كل subcategory هو اللي صورته بتظهر في الـ tile
  Future<Map<String, String>> _fetchCovers(String categoryId) async {
    final products = await _repo.getProducts(categoryId: categoryId);
    final covers = <String, String>{};
    for (final product in products) {
      for (final subId in product.subcategoryIds) {
        covers.putIfAbsent(subId, () => product.imageCover);
      }
    }
    return covers;
  }

  void _emitSuccess(String categoryId) {
    final covers = _covers[categoryId];
    emit(SubcategoriesSuccess(
      _subcategories,
      covers: covers ?? const {},
      coversLoaded: covers != null,
    ));
  }
}
