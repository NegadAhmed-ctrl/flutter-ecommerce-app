import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/cache_helper.dart';
import '../../data/auth_repo.dart';
import '../../data/models/auth_response.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;

  AuthCubit(this._repo) : super(AuthInitial());

  Future<void> login(String email, String password) {
    // الـ login مش بيرجع phone، فبنمسح أي phone قديم
    return _authenticate(() => _repo.login(email, password), phone: null);
  }

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
  ) {
    return _authenticate(
      () => _repo.register(name, email, phone, password),
      phone: phone,
    );
  }

  // login و register نفس الخطوات، الفرق بس في الـ request نفسه
  Future<void> _authenticate(
    Future<AuthResponse> Function() request, {
    required String? phone,
  }) async {
    emit(AuthLoading());
    try {
      final response = await request();
      await CacheHelper.saveToken(response.token);
      await CacheHelper.saveName(response.user.name);
      await CacheHelper.saveEmail(response.user.email);
      await CacheHelper.savePhone(phone);
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
