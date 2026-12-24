import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Pinned area at the bottom of a form-like screen that holds its actions.
/// [children] are stacked with equal spacing; wrap two buttons in a [Row]
/// to place them side by side.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline, width: AppSizes.stroke1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenHorizontalPadding,
            AppSizes.s12,
            AppSizes.screenHorizontalPadding,
            AppSizes.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: AppSizes.s8),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
