import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/password_field.dart';
import 'package:flutter_test_api/utils/validators.dart';

class NewPasswordFields extends StatefulWidget {
  const NewPasswordFields({
    super.key,
    required this.password,
    required this.confirmation,
    required this.onSubmitted,
  });

  final TextEditingController password;
  final TextEditingController confirmation;
  final VoidCallback onSubmitted;

  @override
  State<NewPasswordFields> createState() => _NewPasswordFieldsState();
}

class _NewPasswordFieldsState extends State<NewPasswordFields> {
  final _confirmation = GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    widget.password.addListener(_recheckConfirmation);
  }

  @override
  void dispose() {
    widget.password.removeListener(_recheckConfirmation);
    super.dispose();
  }

  void _recheckConfirmation() {
    final confirmation = _confirmation.currentState;
    if (confirmation != null && confirmation.hasError) confirmation.validate();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      PasswordField(
        controller: widget.password,
        label: 'Mật khẩu mới',
        helperText: 'Ít nhất 8 ký tự',
        validator: Validators.newPassword,
      ),
      PasswordField(
        fieldKey: _confirmation,
        controller: widget.confirmation,
        label: 'Nhập lại mật khẩu',
        validator: (value) =>
            Validators.confirmPassword(value, widget.password.text),
        textInputAction: .done,
        onSubmitted: widget.onSubmitted,
      ),
    ],
  );
}
