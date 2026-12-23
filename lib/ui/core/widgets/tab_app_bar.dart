import 'package:flutter/material.dart';

class TabAppBar extends AppBar {
  TabAppBar({super.key, required String title, super.bottom})
    : super(
        titleSpacing: 20,
        title: Builder(
          builder: (context) =>
              Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
}
