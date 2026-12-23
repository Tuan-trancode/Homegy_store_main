import 'package:flutter/material.dart';

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: 'Bước $step trên $total',
      child: Row(
        spacing: 6,
        children: [
          for (var index = 0; index < total; index++)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: index < step ? colors.primary : colors.outlineVariant,
                  borderRadius: .circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
