import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/auth/view_models/request_otp_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/phone_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RequestOtpScreen extends StatelessWidget {
  const RequestOtpScreen({
    super.key,
    required this.title,
    required this.codeRoute,
    required this.initialPhone,
  });

  final String title;
  final String codeRoute;
  final String? initialPhone;

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) => RequestOtpViewModel(context.read()),
      child: _RequestOtpForm(
        title: title,
        codeRoute: codeRoute,
        initialPhone: initialPhone,
      ),
    ),
  );
}

class _RequestOtpForm extends StatefulWidget {
  const _RequestOtpForm({
    required this.title,
    required this.codeRoute,
    required this.initialPhone,
  });

  final String title;
  final String codeRoute;
  final String? initialPhone;

  @override
  State<_RequestOtpForm> createState() => _RequestOtpFormState();
}

class _RequestOtpFormState extends State<_RequestOtpForm> {
  final _formKey = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: widget.initialPhone);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final request = context.read<RequestOtpViewModel>().request;
    final result = await request.execute(_phone.text.trim());
    if (!mounted || !ModalRoute.of(context)!.isCurrent) return;
    if (result case Ok(value: final ticket)) {
      context.push(widget.codeRoute, extra: ticket).ignore();
    }
  }

  @override
  Widget build(BuildContext context) => FormScreen(
    title: widget.title,
    formKey: _formKey,
    step: 1,
    totalSteps: 3,
    subtitle: 'Homegy gửi mã xác minh 6 số qua tin nhắn.',
    children: [
      PhoneField(
        controller: _phone,
        validator: Validators.otpPhone,
        textInputAction: .done,
        onSubmitted: _submit,
      ),
      SubmitButton(
        command: context.read<RequestOtpViewModel>().request,
        label: 'Gửi mã',
        onPressed: _submit,
      ),
    ],
  );
}
