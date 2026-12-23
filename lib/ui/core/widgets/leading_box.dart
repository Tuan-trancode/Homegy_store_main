import 'package:flutter/material.dart';

const _square = RoundedRectangleBorder(borderRadius: .all(.circular(12)));

class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => _LeadingBox(
    size: 44,
    shape: _square,
    child: Icon(icon, size: 22, color: Theme.of(context).colorScheme.onSurface),
  );
}

class Monogram extends StatelessWidget {
  const Monogram(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => _LeadingBox(
    size: 44,
    shape: _square,
    child: Text(
      switch (_words(name)) {
        [] => '',
        [final first, ...] => _initial(first),
      },
      textScaler: .noScaling,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 18),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => _LeadingBox(
    size: size,
    shape: const CircleBorder(),
    child: Text(
      switch (_words(name)) {
        [] => '',
        [final only] => _initial(only),
        [final first, ..., final last] => '${_initial(first)}${_initial(last)}',
      },
      textScaler: .noScaling,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontSize: size * 0.36),
    ),
  );
}

List<String> _words(String name) =>
    name.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();

String _initial(String word) => word.characters.first.toUpperCase();

class _LeadingBox extends StatelessWidget {
  const _LeadingBox({
    required this.size,
    required this.shape,
    required this.child,
  });

  final double size;
  final ShapeBorder shape;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: .center,
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: shape,
      ),
      child: child,
    ),
  );
}
