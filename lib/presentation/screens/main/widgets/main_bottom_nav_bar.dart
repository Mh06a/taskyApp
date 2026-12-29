import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/main/navigation_item.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';

class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  BottomNavigationBarItem _buildItem(
    String label,
    String iconPath,
    bool isSelected,
    ThemeData theme,
  ) {
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.onSurfaceVariant;
    final itemColor = isSelected ? activeColor : inactiveColor;

    return BottomNavigationBarItem(
      label: label,
      icon: Padding(
        padding: EdgeInsets.only(bottom: AppSizes.s4),
        child: AppSvgIcon(
          assetPath: iconPath,
          size: AppSizes.icon20,
          color: itemColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigationItems = [
      NavigationItem(
        label: AppLocalizations.of(context)!.home,
        iconPath: AppAssets.homeIcon,
      ),
      NavigationItem(
        label: AppLocalizations.of(context)!.tasks,
        iconPath: AppAssets.tasksIcon,
      ),
      NavigationItem(
        label: AppLocalizations.of(context)!.profile,
        iconPath: AppAssets.profileIcon,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
            width: AppSizes.stroke1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        selectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: theme.textTheme.labelMedium,
        type: BottomNavigationBarType.fixed,
        elevation: AppSizes.zero,
        items: navigationItems
            .asMap()
            .entries
            .map(
              (entry) => _buildItem(
                entry.value.label,
                entry.value.iconPath,
                currentIndex == entry.key,
                theme,
              ),
            )
            .toList(),
      ),
    );
  }
}
