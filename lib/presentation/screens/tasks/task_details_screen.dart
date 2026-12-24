import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/formatters/presentation_message_localizer.dart';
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

    final result = await controller.toggleDone(instance);

    if (context.mounted && result == TaskActionResult.failed) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            PresentationMessageLocalizer.localize(
              AppLocalizations.of(context)!,
              controller.errorMessage ??
                  AppLocalizations.of(context)!.couldNotUpdateTask,
            ),
          ),
        ),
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
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            PresentationMessageLocalizer.localize(
              AppLocalizations.of(context)!,
              controller.errorMessage ??
                  AppLocalizations.of(context)!.couldNotDeleteTask,
            ),
          ),
        ),
      );
      return;
    }

    navigator.pop();

    messenger.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.taskDeleted),
        action: SnackBarAction(
          label: AppLocalizations.of(context)!.undo,
          onPressed: () async {
            final restored = await controller.restoreTask(task);

            if (!restored) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.couldNotRestoreTask)),
              );
            }
          },
        ),
      ),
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
