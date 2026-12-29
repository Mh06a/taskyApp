import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onSkip,
    required this.isFinishing,
    required this.showSkip,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback onSkip;
  final bool isFinishing;
  final bool showSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.s12,
            vertical: AppSizes.s4,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
          child: Text(
            AppLocalizations.of(
              context,
            )!.pageOfPages(currentPage + 1, totalPages),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              letterSpacing: context.tracking(0.8),
            ),
          ),
        ),
        if (showSkip)
          TextButton(
            onPressed: isFinishing ? null : onSkip,
            child: Text(
              AppLocalizations.of(context)!.skip,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
