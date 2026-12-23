import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';

class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListRow(
    title: title,
    subtitle: subtitle,
    selected: selected,
    onTap: onTap,
    trailing: SizedBox.square(
      dimension: 24,
      child: selected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
    ),
  );
}
