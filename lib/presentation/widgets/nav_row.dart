import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// A tappable row with a leading icon, a title and a supporting line.
/// Used inside a [GroupedCard] for settings, schedule and detail rows.
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.subtitleColor,
  });

  final Widget leading;
  final String title;
  final String? subtitle;

  /// Defaults to a chevron when the row is tappable.
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final resolvedTrailing =
        trailing ??
        (onTap == null
            ? null
            : Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.s16,
          vertical: AppSizes.s12,
        ),
        child: Row(
          children: [
            IconTheme(
              data: IconThemeData(
                color: colorScheme.onSurfaceVariant,
                size: AppSizes.icon20,
              ),
              child: leading,
            ),
            SizedBox(width: AppSizes.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: AppSizes.s2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: subtitleColor ?? colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (resolvedTrailing != null) ...[
              SizedBox(width: AppSizes.s8),
              resolvedTrailing,
            ],
          ],
        ),
      ),
    );
  }
}
