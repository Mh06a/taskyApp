import 'package:flutter/material.dart';

/// A short line shown in place of a Home section that has no tasks.
class HomeSectionNote extends StatelessWidget {
  const HomeSectionNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
