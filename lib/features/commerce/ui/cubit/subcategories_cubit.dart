import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/commerce_repo.dart';
import 'subcategories_state.dart';

class SubcategoriesCubit extends Cubit<SubcategoriesState> {
  final CommerceRepo _repo;

  SubcategoriesCubit(this._repo) : super(SubcategoriesInitial());

  // الـ category المختارة دلوقتي في الـ sidebar
  String? selectedCategoryId;

  Future<void> getSubcategories(String categoryId) async {
    selectedCategoryId = categoryId;
    emit(SubcategoriesLoading());
    try {
      final subcategories = await _repo.getSubcategories(categoryId);
      // لو اليوزر داس على category تانية قبل ما الـ response ده يوصل،
      // يبقى الـ response ده قديم ونتجاهله
      if (categoryId != selectedCategoryId || isClosed) return;
      emit(SubcategoriesSuccess(subcategories));
    } catch (e) {
      if (categoryId != selectedCategoryId || isClosed) return;
      emit(SubcategoriesError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
