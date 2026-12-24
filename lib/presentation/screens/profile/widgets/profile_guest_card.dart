import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/presentation/widgets/app_button.dart';

/// Invitation shown to guests to create an account or sign in.
class ProfileGuestCard extends StatelessWidget {
  const ProfileGuestCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final navigator = Navigator.of(context);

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
          Text(
            AppLocalizations.of(context)!.takeTaskyWithYou,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSizes.s8),
          Text(
            AppLocalizations.of(context)!.guestAccountPitch,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: AppSizes.lineHeightNormal,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          AppButton(
            text: AppLocalizations.of(context)!.createAccount,
            onPressed: () => navigator.pushNamed(AppRoutes.createAccount),
          ),
          SizedBox(height: AppSizes.s8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => navigator.pushNamed(AppRoutes.signIn),
              child: Text(AppLocalizations.of(context)!.signIn),
            ),
          ),
        ],
      ),
    );
  }
}
