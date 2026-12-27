import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Large title with an optional overline and supporting text, shown at the
/// top of form-like screens such as task capture and sign in.
class FormHeading extends StatelessWidget {
  const FormHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.overline,
  });

  final String title;
  final String? subtitle;
  final String? overline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overline != null) ...[
          Text(
            overline!.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: context.tracking(1),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.s8),
        ],
        Text(
          title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: AppSizes.s8),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: AppSizes.lineHeightNormal,
            ),
          ),
        ],
      ],
    );
  }
}
