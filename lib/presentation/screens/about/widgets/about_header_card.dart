import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_info.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';

/// Green card with the app name and a one-line description.
class AboutHeaderCard extends StatelessWidget {
  const AboutHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s20),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: AppColors.alphaLight),
        borderRadius: BorderRadius.circular(AppSizes.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_rounded, color: colorScheme.primary),
          SizedBox(height: AppSizes.s12),
          Text(
            AppInfo.name,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSizes.s4),
          Text(
            AppLocalizations.of(context)!.aboutDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: AppSizes.lineHeightNormal,
            ),
          ),
        ],
      ),
    );
  }
}
