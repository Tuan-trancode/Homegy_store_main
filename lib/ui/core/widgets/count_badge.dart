import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';

class CountBadge extends StatelessWidget {
  const CountBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    return Container(
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const .symmetric(horizontal: 8),
      decoration: ShapeDecoration(
        color: brand.brand,
        shape: const StadiumBorder(),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: brand.onBrand,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
