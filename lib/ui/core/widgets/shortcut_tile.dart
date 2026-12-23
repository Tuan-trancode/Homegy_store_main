import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';

class ShortcutTile extends StatelessWidget {
  const ShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: AppCard(
      padding: .zero,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const .all(14),
          child: Row(
            spacing: 12,
            children: [
              IconBox(icon),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
