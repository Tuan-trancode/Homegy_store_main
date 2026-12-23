import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/state_message.dart';

class AsyncListView<T> extends StatelessWidget {
  const AsyncListView({
    super.key,
    required this.command,
    required this.itemBuilder,
    required this.emptyMessage,
    this.grouped = true,
  });

  final Command0<List<T>> command;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final bool grouped;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: command.execute,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const .only(bottom: 96),
      children: [
        AsyncContent(
          command: command,
          onRetry: command.execute,
          builder: (context, items) {
            if (items.isEmpty) return StateMessage(message: emptyMessage);
            final rows = [for (final item in items) itemBuilder(context, item)];
            return grouped
                ? CardGroup(
                    margin: const .fromLTRB(20, 8, 20, 0),
                    children: rows,
                  )
                : Column(crossAxisAlignment: .stretch, children: rows);
          },
        ),
      ],
    ),
  );
}
