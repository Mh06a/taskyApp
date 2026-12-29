import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

/// "REPEAT SUMMARY" caption followed by a plain-language description.
class RepeatSummary extends StatelessWidget {
  const RepeatSummary({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(AppLocalizations.of(context)!.repeatSummary),
        Text(
          text.isEmpty
              ? AppLocalizations.of(context)!.completeFieldsAbove
              : text,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.s4),
      ],
    );
  }
}
