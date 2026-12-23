import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.validator,
    this.label = 'Mật khẩu',
    this.helperText,
    this.textInputAction = .next,
    this.autofillHint = AutofillHints.newPassword,
    this.onSubmitted,
  });

  final GlobalKey<FormFieldState<String>>? fieldKey;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String label;
  final String? helperText;
  final TextInputAction textInputAction;
  final String autofillHint;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => AppTextField(
    fieldKey: widget.fieldKey,
    controller: widget.controller,
    label: widget.label,
    helperText: widget.helperText,
    validator: widget.validator,
    keyboardType: .visiblePassword,
    textInputAction: widget.textInputAction,
    autofillHints: [widget.autofillHint],
    obscureText: _hidden,
    suffixIcon: ExcludeFocusTraversal(
      child: IconButton(
        tooltip: _hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
    onSubmitted: widget.onSubmitted,
  );
}
