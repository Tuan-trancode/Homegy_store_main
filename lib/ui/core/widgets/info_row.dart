import 'package:flutter/material.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value})
    : child = null;

  const InfoRow.custom({super.key, required this.label, required this.child})
    : value = null;

  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const .symmetric(horizontal: 20, vertical: 10),
      child: Row(
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child:
                child ??
                Text(
                  value!,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: .w500,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
