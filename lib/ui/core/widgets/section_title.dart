import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const .fromLTRB(20, 24, 20, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
