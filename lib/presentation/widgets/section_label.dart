import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Small uppercase caption above a group of rows ("PREFERENCES").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSizes.s8),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: context.tracking(1),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
