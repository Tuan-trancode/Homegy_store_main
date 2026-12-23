import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/ui/auth/view_models/otp_view_model.dart';
import 'package:flutter_test_api/ui/auth/widgets/code_entry.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/otp_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({
    super.key,
    required this.ticket,
    required this.detailsRoute,
  });

  final OtpTicket ticket;
  final String detailsRoute;

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) => OtpViewModel(context.read(), ticket),
      child: _OtpForm(detailsRoute: detailsRoute),
    ),
  );
}

class _OtpForm extends StatefulWidget {
  const _OtpForm({required this.detailsRoute});

  final String detailsRoute;

  @override
  State<_OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends State<_OtpForm> with CodeEntry {
  late final OtpViewModel _viewModel = context.read();

  @override
  Command<VerifiedCode> get check => _viewModel.check;

  @override
  String get detailsRoute => widget.detailsRoute;

  @override
  Future<Result<VerifiedCode>?> runCheck() =>
      _viewModel.check.execute(code.text);

  void _onCodeChanged() {
    forgetFailure();
    if (code.text.length == OtpField.length) submitCode();
  }

  Future<void> _resend() async {
    code.clear();
    forgetFailure();
    final result = await _viewModel.resend.execute();
    if (mounted && result is Ok) showMessage(context, 'Đã gửi lại mã.');
  }

  @override
  Widget build(BuildContext context) => FormScreen(
    title: 'Nhập mã xác minh',
    formKey: formKey,
    step: 2,
    totalSteps: 3,
    subtitle: 'Đã gửi mã đến ${_viewModel.phone}.',
    children: [
      OtpField(
        controller: code,
        label: 'Mã xác minh',
        autofocus: true,
        onChanged: _onCodeChanged,
        onSubmitted: submitCode,
      ),
      SubmitButton(command: check, label: 'Tiếp tục', onPressed: submitCode),
      _ResendActions(onResend: _resend),
    ],
  );
}

class _ResendActions extends StatelessWidget {
  const _ResendActions({required this.onResend});

  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OtpViewModel>();
    final seconds = viewModel.secondsUntilResend;
    return ListenableBuilder(
      listenable: .merge([viewModel.check, viewModel.resend]),
      builder: (context, _) {
        final busy = viewModel.check.running || viewModel.resend.running;
        return Column(
          crossAxisAlignment: .stretch,
          spacing: 8,
          children: [
            if (viewModel.resend.failure case final failure?)
              MessageBanner(
                message: failure.message,
                tone: .error,
                margin: .zero,
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: busy || seconds > 0 ? null : onResend,
                  child: Text(
                    seconds > 0 ? 'Gửi lại mã sau $seconds giây' : 'Gửi lại mã',
                  ),
                ),
                TextButton(
                  onPressed: busy ? null : context.pop,
                  child: const Text('Đổi số điện thoại'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
