import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_stats.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_search_field.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_status_tabs.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_body.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_filter_button.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_filter_sheet.dart';
import 'package:tasky/presentation/screens/tasks/widgets/tasks_header.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<TasksController, (int, int, int, String, TasksTab)>(
      selector: (_, controller) {
        final stats = controller.stats;
        return (
          stats.todo,
          stats.done,
          stats.overdue,
          controller.query.searchText,
          controller.tab,
        );
      },
      builder: (context, state, child) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.screenHorizontalPadding,
                    AppSizes.s20,
                    AppSizes.screenHorizontalPadding,
                    AppSizes.s12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TasksHeader(
                        stats: TaskStats(
                          total: state.$1 + state.$2,
                          done: state.$2,
                          overdue: state.$3,
                        ),
                      ),
                      SizedBox(height: AppSizes.s16),
                      Row(
                        children: [
                          Expanded(
                            child: TaskSearchField(
                              text: state.$4,
                              onChanged: context.read<TasksController>().search,
                            ),
                          ),
                          SizedBox(width: AppSizes.s8),
                          TasksFilterButton(
                            onPressed: () => TasksFilterSheet.show(context),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.s12),
                      TaskStatusTabs(
                        selected: state.$5,
                        onChanged: context.read<TasksController>().changeTab,
                      ),
                    ],
                  ),
                ),
                const Expanded(child: TasksBody()),
              ],
            ),
          ),
        );
      },
    );
  }
}
