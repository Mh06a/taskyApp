import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_empty_view.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_error_view.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_list_view.dart';

/// Chooses what fills the Tasks screen: loading, error, empty or the list.
class TasksBody extends StatelessWidget {
  const TasksBody({super.key});

  void _openDetails(BuildContext context, TaskInstance instance) {
    AppNavigator.openTaskDetails(context, instance);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TasksController>(
      builder: (context, controller, child) {
        final noData = !controller.hasTasks;

        if (controller.loadStatus == AsyncStatus.loading && noData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.loadStatus == AsyncStatus.failure && noData) {
          return TasksErrorView(onRetry: controller.loadTasks);
        }

        final Widget content;
        if (controller.hasVisibleItems) {
          content = TasksListView(
            groups: controller.visibleGroups,
            completed: controller.visibleCompleted,
            now: controller.currentTime,
            isBusy: controller.isBusy,
            onTap: (instance) => _openDetails(context, instance),
            onToggle: controller.toggleDone,
          );
        } else {
          content = TasksEmptyView(
            hasActiveFilters:
                controller.hasTasks &&
                (controller.query.searchText.isNotEmpty ||
                    controller.tab != TasksTab.all),
            onClear: controller.resetFilters,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadTasks,
          child: content,
        );
      },
    );
  }
}
