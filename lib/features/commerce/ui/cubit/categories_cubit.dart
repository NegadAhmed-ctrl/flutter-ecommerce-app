import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/commerce_repo.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CommerceRepo _repo;

  CategoriesCubit(this._repo) : super(CategoriesInitial());

  Future<void> getCategories() async {
    emit(CategoriesLoading());
    try {
      final categories = await _repo.getCategories();
      emit(CategoriesSuccess(categories));
    } catch (e) {
      emit(CategoriesError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
