import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Rounded card that stacks [children] separated by dividers.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colorScheme.outline, width: AppSizes.stroke1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: AppSizes.stroke1),
            children[i],
          ],
        ],
      ),
    );
  }
}
