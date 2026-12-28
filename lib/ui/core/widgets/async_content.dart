import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/loading_indicator.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/state_message.dart';

class AsyncContent<T extends Object> extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.command,
    required this.onRetry,
    required this.builder,
  });

  final Command<T> command;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: command,
    builder: (context, _) => switch ((command.value, command.failure)) {
      (final value?, null) => builder(context, value),
      (final value?, final failure?) => Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          MessageBanner(message: failure.message, tone: .error),
          builder(context, value),
        ],
      ),
      (null, final failure?) => StateMessage.retry(
        message: failure.message,
        onRetry: onRetry,
      ),
      (null, null) => const LoadingIndicator(),
    },
  );
}
