import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/utils/validators.dart';

class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.label = 'Số điện thoại',
    this.validator = Validators.phone,
    this.textInputAction = .next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    label: label,
    validator: validator,
    keyboardType: .phone,
    textInputAction: textInputAction,
    autofillHints: const [AutofillHints.telephoneNumber],
    onSubmitted: onSubmitted,
  );
}
