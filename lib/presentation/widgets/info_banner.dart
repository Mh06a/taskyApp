import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/formatters/presentation_message_localizer.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';

/// Tinted message box with a leading icon.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.tone = InfoBannerTone.info,
  });

  final String message;
  final String? title;
  final IconData icon;
  final InfoBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final important = theme.extension<TaskyThemeExtension>();

    final (background, foreground) = switch (tone) {
      InfoBannerTone.info => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
      ),
      InfoBannerTone.warning => (
        important?.importantBackground ?? colorScheme.surfaceContainerHigh,
        important?.importantForeground ?? colorScheme.onSurface,
      ),
      InfoBannerTone.error => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: foreground.withValues(alpha: AppColors.alphaLight),
          width: AppSizes.stroke1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.icon20, color: foreground),
          SizedBox(width: AppSizes.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSizes.s4),
                ],
                Text(
                  PresentationMessageLocalizer.localize(
                    AppLocalizations.of(context)!,
                    message,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foreground,
                    height: AppSizes.lineHeightNormal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
