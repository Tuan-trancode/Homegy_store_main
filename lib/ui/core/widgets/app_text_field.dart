import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.label,
    this.validator,
    this.helperText,
    this.keyboardType,
    this.textInputAction = .next,
    this.textCapitalization = .none,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.suffixIcon,
    this.minLines,
    this.maxLines = 1,
    this.onSubmitted,
  });

  final GlobalKey<FormFieldState<String>>? fieldKey;
  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final Widget? suffixIcon;
  final int? minLines;
  final int maxLines;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => TextFormField(
    key: fieldKey,
    controller: controller,
    validator: validator,
    autovalidateMode: .onUserInteractionIfError,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    textCapitalization: textCapitalization,
    autofillHints: autofillHints,
    inputFormatters: inputFormatters,
    obscureText: obscureText,
    minLines: minLines,
    maxLines: maxLines,
    enableSuggestions: !obscureText,
    autocorrect: false,
    scrollPadding: const .fromLTRB(20, 20, 20, 120),
    decoration: InputDecoration(
      labelText: label,
      helperText: helperText,
      suffixIcon: suffixIcon,
      alignLabelWithHint: maxLines > 1,
    ),
    onFieldSubmitted: switch (onSubmitted) {
      final submit? => (_) => submit(),
      null => null,
    },
  );
}
