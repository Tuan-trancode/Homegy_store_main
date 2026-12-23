import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/widgets/app_sheet.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/choice_row.dart';
import 'package:flutter_test_api/ui/core/widgets/state_message.dart';
import 'package:flutter_test_api/utils/text_folding.dart';

Future<T?> showSearchSheet<T>(
  BuildContext context, {
  required String title,
  required Command0<List<T>> command,
  required String Function(T item) labelOf,
  required T? selected,
}) => showAppSheet<T>(
  context,
  title: title,
  builder: (_) =>
      _SearchSheet(command: command, labelOf: labelOf, selected: selected),
);

class _SearchSheet<T> extends StatefulWidget {
  const _SearchSheet({
    required this.command,
    required this.labelOf,
    required this.selected,
  });

  final Command0<List<T>> command;
  final String Function(T item) labelOf;
  final T? selected;

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.7,
    child: Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const .fromLTRB(20, 4, 20, 8),
          child: TextField(
            autocorrect: false,
            textInputAction: .search,
            decoration: const InputDecoration(
              labelText: 'Tìm theo tên',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (query) => setState(() => _query = query.trim()),
          ),
        ),
        Expanded(
          child: AsyncContent(
            command: widget.command,
            onRetry: widget.command.execute,
            builder: (context, items) {
              final needle = foldDiacritics(_query);
              final matches = [
                for (final item in items)
                  if (foldDiacritics(widget.labelOf(item)).contains(needle))
                    item,
              ];
              if (matches.isEmpty) {
                return StateMessage(
                  message: 'Không có tên nào khớp với "$_query".',
                );
              }
              return ListView.separated(
                padding: .zero,
                itemCount: matches.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = matches[index];
                  return Padding(
                    padding: const .symmetric(horizontal: 4),
                    child: ChoiceRow(
                      title: widget.labelOf(item),
                      selected: item == widget.selected,
                      onTap: () => Navigator.pop(context, item),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}
