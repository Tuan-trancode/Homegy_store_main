import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';

typedef ChecklistOption = ({
  String id,
  String title,
  String? note,
  bool enabled,
});

class ChecklistField extends StatelessWidget {
  const ChecklistField({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.requiredMessage,
  });

  final List<ChecklistOption> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final String requiredMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FormField<Set<String>>(
      validator: (_) => selected.isEmpty ? requiredMessage : null,
      builder: (field) => Column(
        crossAxisAlignment: .stretch,
        children: [
          CardGroup(
            children: [
              for (final option in options)
                CheckboxListTile(
                  value: selected.contains(option.id),
                  onChanged: option.enabled
                      ? (_) {
                          onToggle(option.id);
                          if (field.hasError) field.validate();
                        }
                      : null,
                  title: Text(option.title),
                  subtitle: switch (option.note) {
                    final note? => Text(note),
                    null => null,
                  },
                  contentPadding: const .symmetric(horizontal: 16),
                  minTileHeight: 64,
                ),
            ],
          ),
          if (field.errorText case final error?)
            Padding(
              padding: const .only(top: 8),
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
