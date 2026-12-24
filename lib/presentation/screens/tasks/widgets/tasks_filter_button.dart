import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class TasksFilterButton extends StatelessWidget {
  const TasksFilterButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: AppSizes.inputHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size.square(AppSizes.inputHeight),
          padding: EdgeInsets.zero,
          backgroundColor: colorScheme.surface,
          side: BorderSide(color: colorScheme.outline, width: AppSizes.stroke1),
        ),
        child: Icon(
          Icons.tune_rounded,
          size: AppSizes.icon20,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}
