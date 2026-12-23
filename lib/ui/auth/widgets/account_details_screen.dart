import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/auth/view_models/account_details_view_model.dart';
import 'package:flutter_test_api/ui/auth/widgets/new_password_fields.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({
    super.key,
    required this.purpose,
    required this.verified,
  });

  final AccountPurpose purpose;
  final VerifiedCode verified;

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) =>
          AccountDetailsViewModel(context.read(), verified, purpose),
      child: const _AccountDetailsForm(),
    ),
  );
}

class _AccountDetailsForm extends StatefulWidget {
  const _AccountDetailsForm();

  @override
  State<_AccountDetailsForm> createState() => _AccountDetailsFormState();
}

class _AccountDetailsFormState extends State<_AccountDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<AccountDetailsViewModel>();
    final result = await viewModel.submit.execute((
      password: _password.text,
      fullName: _fullName.text.trim(),
    ));
    if (!mounted || !ModalRoute.of(context)!.isCurrent) return;
    switch (result) {
      case Ok():
        showMessage(context, switch (viewModel.purpose) {
          .register => 'Đã đăng ký tài khoản. Đăng nhập để tiếp tục.',
          .resetPassword => 'Đã đặt lại mật khẩu. Đăng nhập để tiếp tục.',
          .activate => 'Đã kích hoạt tài khoản. Đăng nhập để tiếp tục.',
        });
        context.go(Routes.login, extra: viewModel.phone);
      case Error(:final failure) when failure.rejectsCode:
        context.pop(failure);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AccountDetailsViewModel>();
    final (step, totalSteps) = switch (viewModel.purpose) {
      .activate => (2, 2),
      .register || .resetPassword => (3, 3),
    };
    return ListenableBuilder(
      listenable: viewModel.submit,
      builder: (context, form) =>
          PopScope(canPop: !viewModel.submit.running, child: form!),
      child: FormScreen(
        title: switch (viewModel.purpose) {
          .resetPassword => 'Đặt mật khẩu mới',
          .register || .activate => 'Thông tin tài khoản',
        },
        formKey: _formKey,
        step: step,
        totalSteps: totalSteps,
        subtitle: viewModel.purpose == .resetPassword && viewModel.needsFullName
            ? 'Tài khoản chưa hoàn tất đăng ký. Nhập họ tên để tiếp tục.'
            : viewModel.alreadyRegistered
            ? 'Số này đã có tài khoản. Đặt mật khẩu mới để đăng nhập.'
            : null,
        children: [
          if (viewModel.needsFullName)
            AppTextField(
              controller: _fullName,
              label: 'Họ tên',
              validator: Validators.text('họ tên'),
              textCapitalization: .words,
              autofillHints: const [AutofillHints.name],
            ),
          NewPasswordFields(
            password: _password,
            confirmation: _confirmation,
            onSubmitted: _submit,
          ),
          SubmitButton(
            command: viewModel.submit,
            label: switch (viewModel.purpose) {
              .register => 'Đăng ký',
              .resetPassword => 'Đặt lại mật khẩu',
              .activate => 'Kích hoạt tài khoản',
            },
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
