import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class WelcomeInfoBox extends StatelessWidget {
  const WelcomeInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
          width: AppSizes.stroke1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.cloud_outlined,
            size: AppSizes.icon20,
            color: theme.colorScheme.primary,
          ),
          SizedBox(width: AppSizes.w12),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.offlineNoAccount,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                height: AppSizes.lineHeightNormal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
