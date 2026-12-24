import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppSizes.s48,
          height: AppSizes.s48,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(AppSizes.r16),
          ),
          child: Icon(
            Icons.check_rounded,
            color: theme.colorScheme.onPrimary,
            size: AppSizes.icon28,
          ),
        ),
        SizedBox(height: AppSizes.s24),
        Text(
          AppLocalizations.of(context)!.welcomeTasky,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: AppSizes.font28,
          ),
        ),
        SizedBox(height: AppSizes.s8),
        Text(
          AppLocalizations.of(context)!.whatCallYou,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: AppSizes.lineHeightRelaxed,
          ),
        ),
      ],
    );
  }
}
