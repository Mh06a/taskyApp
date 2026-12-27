import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/screens/tasks/models/task_action_result.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_details_actions.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_details_body.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_details_unavailable.dart';
import 'package:tasky/presentation/widgets/confirm_dialog.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.taskId, this.date});

  final String taskId;

  /// Day of the opened occurrence when the task repeats.
  final DateTime? date;

  Future<void> _toggle(
    BuildContext context,
    TasksController controller,
    TaskInstance instance,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    final result = await controller.toggleDone(instance);

    if (context.mounted && result == TaskActionResult.failed) {
      final error = controller.errorMessage ?? UiMessage.couldNotUpdateTask;
      AppSnackBar.show(
        messenger,
        message: error.text(l10n),
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    TasksController controller,
    TaskInstance instance,
  ) async {
    final task = instance.task;
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.deleteTaskQuestion,
      message: task.isRecurring
          ? l10n.repeatSeriesDelete
          : AppLocalizations.of(context)!.undoDelete,
      confirmLabel: AppLocalizations.of(context)!.delete,
    );

    if (!confirmed || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final success = await controller.removeTask(task);
    if (!context.mounted) return;

    if (!success) {
      final error = controller.errorMessage ?? UiMessage.couldNotDeleteTask;
      AppSnackBar.show(
        messenger,
        message: error.text(l10n),
        type: AppSnackBarType.error,
      );
      return;
    }

    navigator.pop();

    AppSnackBar.show(
      messenger,
      message: l10n.taskDeleted,
      type: AppSnackBarType.success,
      actionLabel: l10n.undo,
      onAction: () async {
        if (await controller.restoreTask(task)) return;

        AppSnackBar.show(
          messenger,
          message: l10n.couldNotRestoreTask,
          type: AppSnackBarType.error,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<TasksController, (TaskInstance?, bool, bool)>(
      selector: (_, controller) {
        final instance = controller.findInstance(taskId, date);
        return (
          instance,
          controller.isLoading,
          instance != null && controller.isBusy(instance),
        );
      },
      builder: (context, state, child) {
        final controller = context.read<TasksController>();
        final instance = state.$1;

        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.taskDetails),
          ),
          body: instance == null
              ? TaskDetailsUnavailable(isLoading: state.$2)
              : TaskDetailsBody(
                  instance: instance,
                  now: controller.currentTime,
                ),
          bottomNavigationBar: instance == null
              ? null
              : TaskDetailsActions(
                  isDone: instance.isDone,
                  isBusy: state.$3,
                  onEdit: () =>
                      AppNavigator.openTaskForm(context, instance.task),
                  onToggle: () => _toggle(context, controller, instance),
                  onDelete: () => _delete(context, controller, instance),
                ),
        );
      },
    );
  }
}
