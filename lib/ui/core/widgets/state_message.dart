import 'package:flutter/material.dart';

class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.message}) : action = null;

  StateMessage.retry({
    super.key,
    required this.message,
    required VoidCallback onRetry,
  }) : action = OutlinedButton(
         onPressed: onRetry,
         child: const Text('Thử lại'),
       );

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: 20, vertical: 32),
    child: Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      spacing: 16,
      children: [
        Text(
          message,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        ?action,
      ],
    ),
  );
}
