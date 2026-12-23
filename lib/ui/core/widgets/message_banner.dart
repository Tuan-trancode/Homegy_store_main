import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';

class MessageBanner extends StatelessWidget {
  const MessageBanner({
    super.key,
    required this.message,
    this.tone = .neutral,
    this.margin = const .symmetric(horizontal: 20, vertical: 8),
    this.liveRegion = true,
  });

  final String message;
  final StatusTone tone;
  final EdgeInsetsGeometry margin;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: liveRegion,
    child: Container(
      width: .infinity,
      margin: margin,
      padding: const .symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: tone.tint(context),
        borderRadius: .circular(14),
      ),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: tone.of(context)),
      ),
    ),
  );
}
