import 'package:flutter/material.dart';

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
    this.leading,
    this.trailing,
    this.selected,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? status;
  final Widget? leading;
  final Widget? trailing;
  final bool? selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      selected: selected,
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const .symmetric(horizontal: 16, vertical: 14),
          child: Row(
            spacing: 12,
            children: [
              ?leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  spacing: 4,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    if (subtitle case final subtitle?)
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ?status,
                  ],
                ),
              ),
              if (trailing case final trailing?)
                trailing
              else if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
