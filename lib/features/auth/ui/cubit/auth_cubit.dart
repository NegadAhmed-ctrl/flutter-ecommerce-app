import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/cache_helper.dart';
import '../../data/auth_repo.dart';
import '../../data/models/auth_response.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;

  AuthCubit(this._repo) : super(AuthInitial());

  Future<void> login(String email, String password) {
    return _authenticate(() => _repo.login(email, password));
  }

  Future<void> register(
    String name,
    String email,
    String phone,
    String password,
  ) {
    return _authenticate(() => _repo.register(name, email, phone, password));
  }

  // login و register نفس الخطوات، الفرق بس في الـ request نفسه
  Future<void> _authenticate(Future<AuthResponse> Function() request) async {
    emit(AuthLoading());
    try {
      final response = await request();
      await CacheHelper.saveToken(response.token);
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
