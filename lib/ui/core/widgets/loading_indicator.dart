import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: .all(32),
    child: Center(child: CircularProgressIndicator(semanticsLabel: 'Đang tải')),
  );
}
