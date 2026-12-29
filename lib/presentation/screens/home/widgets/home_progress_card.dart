import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';

class HomeProgressCard extends StatelessWidget {
  const HomeProgressCard({
    super.key,
    required this.total,
    required this.done,
    required this.percent,
  });

  final int total;
  final int done;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: AppColors.alphaLight),
          width: AppSizes.stroke1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.todaysProgress,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$done / $total',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.s12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r8),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              minHeight: AppSizes.s8,
              backgroundColor: colorScheme.primary.withValues(
                alpha: AppColors.alphaMedium,
              ),
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: AppSizes.s8),
          Text(
            AppLocalizations.of(context)!.progressCompleted(done, total),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
