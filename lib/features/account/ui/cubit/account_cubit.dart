import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/cache_helper.dart';
import '../../data/account_repo.dart';
import 'account_state.dart';

/// الحقول اللي ينفع تتعدل من الـ API
enum AccountField { name, email, phone }

class AccountCubit extends Cubit<AccountState> {
  final AccountRepo _repo;

  AccountCubit(this._repo) : super(AccountInitial());

  /// بتبعت الحقل اللي اتغير بس، وبعد النجاح تحدث الـ cache
  Future<void> update(AccountField field, String value) async {
    emit(AccountLoading());
    try {
      final user = await _repo.updateMe({field.name: value});
      if (user['name'] != null) await CacheHelper.saveName(user['name']);
      if (user['email'] != null) await CacheHelper.saveEmail(user['email']);
      // الرد مفيهوش phone، فبنحفظ القيمة اللي بعتناها
      if (field == AccountField.phone) await CacheHelper.savePhone(value);
      emit(AccountSuccess('Saved successfully'));
    } catch (e) {
      emit(AccountError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
