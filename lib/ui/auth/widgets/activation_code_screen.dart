import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/auth/view_models/activation_code_view_model.dart';
import 'package:flutter_test_api/ui/auth/widgets/code_entry.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/otp_field.dart';
import 'package:flutter_test_api/ui/core/widgets/phone_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:provider/provider.dart';

class ActivationCodeScreen extends StatelessWidget {
  const ActivationCodeScreen({super.key, required this.initialPhone});

  final String? initialPhone;

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) => ActivationCodeViewModel(context.read()),
      child: _ActivationCodeForm(initialPhone: initialPhone),
    ),
  );
}

class _ActivationCodeForm extends StatefulWidget {
  const _ActivationCodeForm({required this.initialPhone});

  final String? initialPhone;

  @override
  State<_ActivationCodeForm> createState() => _ActivationCodeFormState();
}

class _ActivationCodeFormState extends State<_ActivationCodeForm>
    with CodeEntry {
  late final ActivationCodeViewModel _viewModel = context.read();
  late final _phone = TextEditingController(text: widget.initialPhone);

  @override
  Command<VerifiedCode> get check => _viewModel.check;

  @override
  String get detailsRoute => Routes.activateDetails;

  @override
  Future<Result<VerifiedCode>?> runCheck() =>
      _viewModel.check.execute((phone: _phone.text.trim(), code: code.text));

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormScreen(
    title: 'Kích hoạt tài khoản',
    formKey: formKey,
    step: 1,
    totalSteps: 2,
    subtitle:
        'Nhập số điện thoại được mời và mã 6 số trong tin nhắn. '
        'Mã hết hạn? Nhờ người mời gửi lại lời mời.',
    children: [
      PhoneField(controller: _phone),
      OtpField(
        controller: code,
        label: 'Mã trong tin nhắn',
        onChanged: forgetFailure,
        onSubmitted: submitCode,
      ),
      SubmitButton(command: check, label: 'Tiếp tục', onPressed: submitCode),
    ],
  );
}
