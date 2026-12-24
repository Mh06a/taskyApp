import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';

/// Tinted banner with a progress bar shown while an account request runs.
class AuthProgressBanner extends StatelessWidget {
  const AuthProgressBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: AppColors.alphaLight),
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud_outlined,
                size: AppSizes.icon20,
                color: colorScheme.primary,
              ),
              SizedBox(width: AppSizes.s12),
              Text(message, style: theme.textTheme.bodyMedium),
            ],
          ),
          SizedBox(height: AppSizes.s12),
          const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
