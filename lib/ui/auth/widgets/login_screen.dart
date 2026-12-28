import 'package:flutter/material.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/auth/view_models/login_view_model.dart';
import 'package:flutter_test_api/ui/auth/widgets/brand_mark.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/password_field.dart';
import 'package:flutter_test_api/ui/core/widgets/phone_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.initialPhone});

  final String? initialPhone;

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) => LoginViewModel(context.read()),
      child: Scaffold(
        body: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const .fromLTRB(20, 40, 20, 24),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 40,
                children: [
                  const _LoginHeader(),
                  _LoginForm(initialPhone: initialPhone),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        const Padding(padding: .only(bottom: 24), child: BrandMark()),
        Semantics(
          header: true,
          child: Text('Homegy Store', style: theme.textTheme.headlineLarge),
        ),
        Text(
          'Dành cho đại lý và nhà phân phối',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.initialPhone});

  final String? initialPhone;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: widget.initialPhone);
  final _password = TextEditingController();

  @override
  void didUpdateWidget(_LoginForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final phone = widget.initialPhone;
    if (phone != null && phone != oldWidget.initialPhone) {
      _phone.text = phone;
      _password.clear();
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final login = context.read<LoginViewModel>().login;
    await login.execute((phone: _phone.text.trim(), password: _password.text));
    if (mounted && !ModalRoute.of(context)!.isCurrent) login.clear();
  }

  void _open(String route) {
    context.read<LoginViewModel>().login.clear();
    context.push(route, extra: _phone.text.trim()).ignore();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          PhoneField(controller: _phone),
          PasswordField(
            controller: _password,
            validator: Validators.currentPassword,
            textInputAction: .done,
            autofillHint: AutofillHints.password,
            onSubmitted: _submit,
          ),
          SubmitButton(
            command: context.read<LoginViewModel>().login,
            label: 'Đăng nhập',
            onPressed: _submit,
          ),
          OutlinedButton(
            onPressed: () => _open(Routes.register),
            child: const Text('Đăng ký tài khoản'),
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
              TextButton(
                onPressed: () => _open(Routes.forgotPassword),
                child: const Text('Quên mật khẩu'),
              ),
              TextButton(
                onPressed: () => _open(Routes.activate),
                child: const Text('Kích hoạt tài khoản được mời'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
