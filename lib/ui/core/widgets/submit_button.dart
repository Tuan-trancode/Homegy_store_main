import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.command,
    required this.label,
    required this.onPressed,
  });

  final Command<Object?> command;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: command,
    builder: (context, _) => Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      spacing: 16,
      children: [
        if (command.failure case final failure?)
          MessageBanner(message: failure.message, tone: .error, margin: .zero),
        FilledButton(
          onPressed: command.running ? null : onPressed,
          child: command.running
              ? SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    semanticsLabel: label,
                  ),
                )
              : Text(label, textAlign: .center),
        ),
      ],
    ),
  );
}
