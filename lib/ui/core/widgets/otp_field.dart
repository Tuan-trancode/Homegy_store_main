import 'package:flutter/cupertino.dart' show CupertinoTheme;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/utils/validators.dart';

class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    required this.onChanged,
    required this.onSubmitted,
  });

  static const length = 6;

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: (_) => Validators.otp(widget.controller.text),
      autovalidateMode: .onUserInteractionIfError,
      builder: (field) => Column(
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          ExcludeSemantics(
            child: Text(widget.label, style: textTheme.bodySmall),
          ),
          SizedBox(
            height: 60,
            child: Stack(
              fit: .expand,
              children: [
                ExcludeSemantics(
                  child: ListenableBuilder(
                    listenable: .merge([widget.controller, _focusNode]),
                    builder: (context, _) => _OtpBoxes(
                      code: widget.controller.text,
                      length: OtpField.length,
                      focused: _focusNode.hasFocus,
                      hasError: field.hasError,
                    ),
                  ),
                ),
                _HiddenSelection(
                  child: Semantics(
                    label: widget.label,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      autofocus: widget.autofocus,
                      expands: true,
                      maxLines: null,
                      keyboardType: .number,
                      textInputAction: .done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(OtpField.length),
                      ],
                      showCursor: false,
                      style: const TextStyle(color: Colors.transparent),
                      decoration: const InputDecoration(
                        filled: false,
                        border: .none,
                        enabledBorder: .none,
                        focusedBorder: .none,
                      ),
                      onChanged: (value) {
                        field.didChange(value);
                        widget.onChanged();
                      },
                      onSubmitted: (_) => widget.onSubmitted(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (field.errorText case final error?)
            Text(
              error,
              style: textTheme.bodySmall?.copyWith(color: colors.error),
            ),
        ],
      ),
    );
  }
}

class _HiddenSelection extends StatelessWidget {
  const _HiddenSelection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CupertinoTheme(
    data: CupertinoTheme.of(
      context,
    ).copyWith(selectionHandleColor: Colors.transparent),
    child: TextSelectionTheme(
      data: const TextSelectionThemeData(
        selectionColor: Colors.transparent,
        selectionHandleColor: Colors.transparent,
      ),
      child: child,
    ),
  );
}

class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.code,
    required this.length,
    required this.focused,
    required this.hasError,
  });

  final String code;
  final int length;
  final bool focused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeIndex = code.length.clamp(0, length - 1);
    return Row(
      spacing: 8,
      children: [
        for (var index = 0; index < length; index++)
          Expanded(
            child: Container(
              height: .infinity,
              alignment: .center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: .circular(14),
                border: focused && index == activeIndex
                    ? .all(color: colors.primary, width: 2)
                    : .all(color: hasError ? colors.error : colors.outline),
              ),
              child: Text(
                index < code.length ? code[index] : '',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontSize: 24),
              ),
            ),
          ),
      ],
    );
  }
}
