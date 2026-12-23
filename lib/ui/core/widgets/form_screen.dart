import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/step_bar.dart';

class FormScreen extends StatelessWidget {
  const FormScreen({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    this.step,
    this.totalSteps,
    this.subtitle,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final int? step;
  final int? totalSteps;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: .onDrag,
        padding: const .fromLTRB(20, 4, 20, 24),
        child: Form(
          key: formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: 16,
              children: [
                _FormHeader(
                  title: title,
                  step: step,
                  totalSteps: totalSteps,
                  subtitle: subtitle,
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _FormHeader extends StatelessWidget {
  const _FormHeader({
    required this.title,
    required this.step,
    required this.totalSteps,
    required this.subtitle,
  });

  final String title;
  final int? step;
  final int? totalSteps;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        if ((step, totalSteps) case (final step?, final total?))
          Padding(
            padding: const .only(bottom: 8),
            child: StepBar(step: step, total: total),
          ),
        Semantics(
          header: true,
          namesRoute: true,
          child: Text(title, style: theme.textTheme.headlineMedium),
        ),
        if (subtitle case final subtitle?)
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
