import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/cache_helper.dart';
import '../../../core/utils/flutter_toast.dart';
import '../../../core/utils/session_manager.dart';
import '../../../core/utils/validators.dart';
import '../data/account_repo.dart';
import 'cubit/account_cubit.dart';
import 'cubit/account_state.dart';

const String _notAvailable = 'Not available';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccountCubit(AccountRepo()),
      child: BlocConsumer<AccountCubit, AccountState>(
        listener: (context, state) {
          if (state is AccountSuccess) {
            ToastUtils.showToast(context, message: state.message);
          } else if (state is AccountError) {
            ToastUtils.showToast(context,
                message: state.message, isError: true);
          }
        },
        // البيانات بتتقري من الـ cache في كل build، فبعد AccountSuccess
        // الشاشة بتعرض القيم الجديدة على طول
        builder: (context, state) {
          final isLoading = state is AccountLoading;
          final name = CacheHelper.getName();
          final email = CacheHelper.getEmail();
          final phone = CacheHelper.getPhone();
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  AppAssets.routeLogo,
                  height: 30.h,
                  color: AppColors.primary,
                ),
                SizedBox(height: 24.h),
                // لو الاسم أو الإيميل مش محفوظين: "Welcome" لوحدها ومن غير سطر الإيميل
                Text(
                  (name == null || name.isEmpty) ? 'Welcome' : 'Welcome, $name',
                  style: AppStyles.sectionTitle,
                ),
                if (email != null && email.isNotEmpty)
                  Text(
                    email,
                    style: AppStyles.body.copyWith(
                      color: AppColors.textDark.withValues(alpha: 0.6),
                    ),
                  ),
                if (isLoading) ...[
                  SizedBox(height: 8.h),
                  const LinearProgressIndicator(color: AppColors.primary),
                ],
                SizedBox(height: 24.h),
                _AccountField(
                  label: 'Your full name',
                  value: _orNotAvailable(name),
                  onEdit: isLoading
                      ? null
                      : () => _edit(
                            context,
                            field: AccountField.name,
                            title: 'Your full name',
                            current: name,
                            validator: AppValidators.validateFullName,
                          ),
                ),
                _AccountField(
                  label: 'Your E-mail',
                  value: _orNotAvailable(email),
                  onEdit: isLoading
                      ? null
                      : () => _edit(
                            context,
                            field: AccountField.email,
                            title: 'Your E-mail',
                            current: email,
                            validator: AppValidators.validateEmail,
                            keyboardType: TextInputType.emailAddress,
                          ),
                ),
                // الباسورد عمره ما بيتحفظ، فبنعرض نقط ثابتة
                _AccountField(
                  label: 'Your password',
                  value: '••••••••••',
                  onEdit: () => _comingSoon(context),
                ),
                _AccountField(
                  label: 'Your mobile number',
                  value: _orNotAvailable(phone),
                  onEdit: isLoading
                      ? null
                      : () => _edit(
                            context,
                            field: AccountField.phone,
                            title: 'Your mobile number',
                            current: phone,
                            validator: AppValidators.validatePhoneNumber,
                            keyboardType: TextInputType.phone,
                          ),
                ),
                _AccountField(
                  label: 'Your Address',
                  value: _notAvailable,
                  onEdit: () => _comingSoon(context),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    icon: Icon(AppIcons.logout, size: 24.sp),
                    label: Text(
                      'Logout',
                      style: AppStyles.subtitle.copyWith(color: AppColors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _orNotAvailable(String? value) =>
      (value == null || value.isEmpty) ? _notAvailable : value;

  void _comingSoon(BuildContext context) {
    ToastUtils.showToast(context, message: 'Coming soon');
  }

  Future<void> _edit(
    BuildContext context, {
    required AccountField field,
    required String title,
    required String? current,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final cubit = context.read<AccountCubit>();
    final newValue = await showDialog<String>(
      context: context,
      builder: (_) => _EditDialog(
        title: title,
        initialValue: current ?? '',
        validator: validator,
        keyboardType: keyboardType,
      ),
    );
    // null = Cancel. ونبعت بس لو القيمة اتغيرت فعلاً
    if (newValue == null || newValue == current) return;
    cubit.update(field, newValue);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await SessionManager.logout();
  }
}

class _AccountField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onEdit;

  const _AccountField({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyles.sectionTitle),
          SizedBox(height: 10.h),
          Container(
            height: 54.h,
            padding: EdgeInsets.only(left: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyLarge,
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(AppIcons.edit, size: 24.sp),
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog فيه حقل واحد. بيرجع القيمة الجديدة، أو null لو اتعمل Cancel.
class _EditDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String? Function(String?) validator;
  final TextInputType keyboardType;

  const _EditDialog({
    required this.title,
    required this.initialValue,
    required this.validator,
    required this.keyboardType,
  });

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() == true) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, style: AppStyles.sectionTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
