import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: AppSizes.splashLogo,
          height: AppSizes.splashLogo,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(AppSizes.r24),
          ),
          child: Icon(
            Icons.check_rounded,
            color: theme.colorScheme.onPrimary,
            size: AppSizes.icon32,
          ),
        ),
        SizedBox(height: AppSizes.s24),
        Text(
          AppLocalizations.of(context)!.appTitle,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: AppSizes.font32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: AppSizes.s8),
        Text(
          AppLocalizations.of(context)!.splashTagline,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
