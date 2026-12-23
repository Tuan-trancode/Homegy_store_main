import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';

class NightTheme extends StatelessWidget {
  const NightTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.dark,
    child: AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AppTheme.dark.scaffoldBackgroundColor,
        child: child,
      ),
    ),
  );
}
