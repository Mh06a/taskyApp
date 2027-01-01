import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';
import 'package:tasky/presentation/screens/home/widgets/home_completed_link.dart';
import 'package:tasky/presentation/screens/home/widgets/home_header.dart';
import 'package:tasky/presentation/screens/home/widgets/home_progress_card.dart';
import 'package:tasky/presentation/screens/home/widgets/home_task_section.dart';
import 'package:tasky/presentation/screens/home/widgets/home_section_note.dart';
import 'package:tasky/presentation/widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onShowCompleted});

  /// Called after the completed filter is applied, so the shell can switch
  /// to the Tasks tab.
  final VoidCallback onShowCompleted;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    return Consumer<TasksController>(
      builder: (context, tasksController, child) {
        final now = tasksController.currentTime;
        final stats = tasksController.todayStatsFor(now);
        final undated = tasksController.undatedInstances;

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => Future.wait([
                tasksController.loadTasks(),
                context.read<ProfileController>().loadProfile(),
              ]),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenHorizontalPadding,
                  AppSizes.s16,
                  AppSizes.screenHorizontalPadding,
                  AppSizes.bottomContentPadding,
                ),
                children: [
                  Selector<ProfileController, (String, String?)>(
                    selector: (_, profile) =>
                        (profile.displayName, profile.profile?.avatarPath),
                    builder: (context, profileData, _) => HomeHeader(
                      name: profileData.$1.isEmpty
                          ? AppLocalizations.of(context)!.yourName
                          : profileData.$1,
                      avatarPath: profileData.$2,
                      date: TaskDateFormatter.formatHeaderDate(
                        now,
                        locale: locale,
                      ),
                      now: now,
                    ),
                  ),
                  SizedBox(height: AppSizes.s20),
                  if (stats.total > 0) ...[
                    HomeProgressCard(
                      total: stats.total,
                      done: stats.done,
                      percent: stats.percent,
                    ),
                    SizedBox(height: AppSizes.s20),
                  ],
                  HomeTaskSection(
                    title: AppLocalizations.of(context)!.today,
                    instances: tasksController.todayInstancesFor(now),
                    now: now,
                    empty: tasksController.hasTasks
                        ? HomeSectionNote(
                            AppLocalizations.of(context)!.nothingDueToday,
                          )
                        : EmptyState(
                            title: AppLocalizations.of(
                              context,
                            )!.todayEmptyTitle,
                            description: AppLocalizations.of(
                              context,
                            )!.homeEmptyTodayDescription,
                          ),
                    isBusy: tasksController.isBusy,
                    onTap: (instance) => _open(context, instance),
                    onToggle: tasksController.toggleDone,
                  ),
                  SizedBox(height: AppSizes.s20),
                  if (undated.isNotEmpty) ...[
                    HomeTaskSection(
                      title: AppLocalizations.of(context)!.noDate,
                      instances: undated.take(3).toList(),
                      now: now,
                      empty: const SizedBox.shrink(),
                      isBusy: tasksController.isBusy,
                      onTap: (instance) => _open(context, instance),
                      onToggle: tasksController.toggleDone,
                    ),
                    SizedBox(height: AppSizes.s20),
                  ],
                  HomeTaskSection(
                    title: AppLocalizations.of(context)!.upcoming,
                    instances: tasksController
                        .upcomingInstancesFor(now)
                        .take(3)
                        .toList(),
                    now: now,
                    empty: HomeSectionNote(
                      AppLocalizations.of(context)!.nothingScheduled,
                    ),
                    isBusy: tasksController.isBusy,
                    onTap: (instance) => _open(context, instance),
                    onToggle: tasksController.toggleDone,
                  ),
                  if (tasksController.hasCompleted) ...[
                    SizedBox(height: AppSizes.s12),
                    HomeCompletedLink(
                      onTap: () {
                        tasksController.changeTab(TasksTab.completed);
                        onShowCompleted();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _open(BuildContext context, TaskInstance instance) {
    AppNavigator.openTaskDetails(context, instance);
  }
}
