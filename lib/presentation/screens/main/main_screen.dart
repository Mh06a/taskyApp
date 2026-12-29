import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/main_controller.dart';
import 'package:tasky/presentation/screens/home/home_screen.dart';
import 'package:tasky/presentation/screens/main/widgets/add_task_fab.dart';
import 'package:tasky/presentation/screens/main/widgets/main_bottom_nav_bar.dart';
import 'package:tasky/presentation/screens/profile/profile_screen.dart';
import 'package:tasky/presentation/screens/tasks/tasks_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MainController>();
    final currentIndex = controller.currentIndex;

    void openTasksTab() => controller.setIndex(1);

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: [
          HomeScreen(onShowCompleted: openTasksTab),
          const TasksScreen(),
          const ProfileScreen(),
        ],
      ),
      floatingActionButton: currentIndex == 2
          ? null
          : AddTaskFab(onPressed: () => AppNavigator.openTaskForm(context)),
      bottomNavigationBar: MainBottomNavBar(
        currentIndex: currentIndex,
        onTap: controller.setIndex,
      ),
    );
  }
}
