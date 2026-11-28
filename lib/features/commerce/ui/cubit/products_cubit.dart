import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/commerce_repo.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final CommerceRepo _repo;

  ProductsCubit(this._repo) : super(ProductsInitial());

  Future<void> getProducts({String? categoryId}) async {
    emit(ProductsLoading());
    try {
      final products = await _repo.getProducts(categoryId: categoryId);
      emit(ProductsSuccess(products));
    } catch (e) {
      emit(ProductsError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
