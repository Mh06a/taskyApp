import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';

class ImportantIndicator extends StatelessWidget {
  const ImportantIndicator({
    super.key,
    required this.isImportant,
    this.showLabel = true,
  });

  final bool isImportant;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    if (!isImportant) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final indicatorColors = theme.extension<TaskyThemeExtension>();
    final foreground =
        indicatorColors?.importantForeground ?? theme.colorScheme.primary;
    final background =
        indicatorColors?.importantBackground ??
        theme.colorScheme.primaryContainer;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.s8,
        vertical: AppSizes.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.r8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(
            assetPath: AppAssets.flagIcon,
            size: AppSizes.icon12,
            color: foreground,
          ),
          if (showLabel) ...[
            SizedBox(width: AppSizes.s4),
            Text(
              AppLocalizations.of(context)!.important,
              style: theme.textTheme.labelSmall?.copyWith(color: foreground),
            ),
          ],
        ],
      ),
    );
  }
}
