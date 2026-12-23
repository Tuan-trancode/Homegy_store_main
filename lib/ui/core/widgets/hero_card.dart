import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    return Material(
      color: brand.hero,
      shape: RoundedRectangleBorder(
        borderRadius: const .all(.circular(20)),
        side: theme.brightness == .dark
            ? BorderSide(color: theme.colorScheme.outlineVariant)
            : .none,
      ),
      clipBehavior: .antiAlias,
      child: DefaultTextStyle(
        style: theme.textTheme.bodyLarge!.copyWith(color: brand.onHero),
        child: Container(
          width: .infinity,
          padding: const .all(20),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            spacing: 14,
            children: children,
          ),
        ),
      ),
    );
  }
}
