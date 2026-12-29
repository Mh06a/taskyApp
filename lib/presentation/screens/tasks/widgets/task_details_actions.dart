import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_destructive_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';

/// Edit / complete / delete actions pinned to the bottom of the details screen.
class TaskDetailsActions extends StatelessWidget {
  const TaskDetailsActions({
    super.key,
    required this.isDone,
    required this.isBusy,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final bool isDone;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      children: [
        Row(
          children: [
            Expanded(
              child: AppOutlinedButton(
                text: AppLocalizations.of(context)!.edit,
                onPressed: isBusy ? null : onEdit,
              ),
            ),
            SizedBox(width: AppSizes.s12),
            Expanded(
              child: AppButton(
                text: isDone
                    ? AppLocalizations.of(context)!.markToDo
                    : AppLocalizations.of(context)!.markComplete,
                isLoading: isBusy,
                onPressed: onToggle,
              ),
            ),
          ],
        ),
        AppDestructiveButton(
          text: AppLocalizations.of(context)!.deleteTaskAction,
          onPressed: isBusy ? null : onDelete,
        ),
      ],
    );
  }
}
