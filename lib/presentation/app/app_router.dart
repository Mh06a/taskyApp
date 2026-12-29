import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
import 'package:tasky/domain/usecases/notifications/get_notification_permission.dart';
import 'package:tasky/domain/usecases/onboarding/complete_onboarding.dart';
import 'package:tasky/domain/usecases/onboarding/get_onboarding_status.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';
import 'package:tasky/domain/usecases/profile/save_avatar_usecase.dart';
import 'package:tasky/presentation/app/guest_tasks_arguments.dart';
import 'package:tasky/presentation/app/repeat_schedule_arguments.dart';
import 'package:tasky/presentation/app/task_details_arguments.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/create_account_controller.dart';
import 'package:tasky/presentation/controllers/edit_profile_controller.dart';
import 'package:tasky/presentation/controllers/guest_tasks_controller.dart';
import 'package:tasky/presentation/controllers/main_controller.dart';
import 'package:tasky/presentation/controllers/notifications_controller.dart';
import 'package:tasky/presentation/controllers/onboarding_controller.dart';
import 'package:tasky/presentation/controllers/privacy_controller.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/repeat_schedule_controller.dart';
import 'package:tasky/presentation/controllers/reset_password_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/sign_in_controller.dart';
import 'package:tasky/presentation/controllers/splash_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/controllers/task_form_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/controllers/welcome_controller.dart';
import 'package:tasky/presentation/screens/about/about_screen.dart';
import 'package:tasky/presentation/screens/auth/create_account_screen.dart';
import 'package:tasky/presentation/screens/auth/guest_tasks_screen.dart';
import 'package:tasky/presentation/screens/auth/reset_password_screen.dart';
import 'package:tasky/presentation/screens/auth/sign_in_screen.dart';
import 'package:tasky/presentation/screens/main/main_screen.dart';
import 'package:tasky/presentation/screens/notifications/notifications_screen.dart';
import 'package:tasky/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:tasky/presentation/screens/privacy/privacy_screen.dart';
import 'package:tasky/presentation/screens/profile/edit_profile_screen.dart';
import 'package:tasky/presentation/screens/repeat/repeat_schedule_screen.dart';
import 'package:tasky/presentation/screens/settings/settings_screen.dart';
import 'package:tasky/presentation/screens/splash/splash_screen.dart';
import 'package:tasky/presentation/screens/sync/cloud_sync_screen.dart';
import 'package:tasky/presentation/screens/tasks/add_task_screen.dart';
import 'package:tasky/presentation/screens/tasks/task_details_screen.dart';
import 'package:tasky/presentation/screens/welcome/welcome_screen.dart';

/// Maps application route names to their corresponding screens.
abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final page = _buildPage(settings);

    if (page == null) return null;

    if (settings.name == AppRoutes.repeatSchedule) {
      return MaterialPageRoute<RecurrenceRule?>(
        builder: (_) => page,
        settings: settings,
      );
    }

    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }

  static Widget? _buildPage(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return Provider<SplashController>(
          create: (context) => SplashController(
            settingsController: context.read<SettingsController>(),
            profileController: context.read<ProfileController>(),
            tasksController: context.read<TasksController>(),
            getOnboardingStatus: context.read<GetOnboardingStatus>(),
          ),
          child: const SplashScreen(),
        );

      case AppRoutes.onboarding:
        return ChangeNotifierProvider<OnboardingController>(
          create: (context) => OnboardingController(
            completeOnboarding: context.read<CompleteOnboarding>(),
          ),
          child: const OnboardingScreen(),
        );

      case AppRoutes.welcome:
        return ChangeNotifierProvider<WelcomeController>(
          create: (context) => WelcomeController(
            profileController: context.read<ProfileController>(),
          ),
          child: const WelcomeScreen(),
        );

      case AppRoutes.main:
        return ChangeNotifierProvider<MainController>(
          create: (_) => MainController(),
          child: const MainScreen(),
        );

      case AppRoutes.taskForm:
        return _buildTaskFormPage(settings.arguments);

      case AppRoutes.taskDetails:
        return _buildTaskDetailsPage(settings.arguments);

      case AppRoutes.repeatSchedule:
        return _buildRepeatSchedulePage(settings.arguments);

      case AppRoutes.editProfile:
        return _buildEditProfilePage();

      case AppRoutes.settings:
        return const SettingsScreen();

      case AppRoutes.about:
        return const AboutScreen();

      case AppRoutes.cloudSync:
        return const CloudSyncScreen();

      case AppRoutes.notifications:
        return ChangeNotifierProvider<NotificationsController>(
          create: (context) => NotificationsController(
            settingsController: context.read<SettingsController>(),
            requestPermission: context.read<RequestNotificationPermission>(),
            getPermission: context.read<GetNotificationPermission>(),
            tasksController: context.read<TasksController>(),
          ),
          child: const NotificationsScreen(),
        );

      case AppRoutes.privacy:
        return ChangeNotifierProvider<PrivacyController>(
          create: (context) => PrivacyController(
            profileController: context.read<ProfileController>(),
            tasksController: context.read<TasksController>(),
            authController: context.read<AuthController>(),
            syncController: context.read<SyncController>(),
          ),
          child: const PrivacyScreen(),
        );

      case AppRoutes.signIn:
        return ChangeNotifierProvider<SignInController>(
          create: (context) => SignInController(
            authController: context.read<AuthController>(),
            tasksController: context.read<TasksController>(),
          ),
          child: const SignInScreen(),
        );

      case AppRoutes.resetPassword:
        final email = settings.arguments;
        return ChangeNotifierProvider<ResetPasswordController>(
          create: (context) => ResetPasswordController(
            authController: context.read<AuthController>(),
            initialEmail: email is String ? email : '',
          ),
          child: const ResetPasswordScreen(),
        );

      case AppRoutes.createAccount:
        return ChangeNotifierProvider<CreateAccountController>(
          create: (context) => CreateAccountController(
            authController: context.read<AuthController>(),
            profileController: context.read<ProfileController>(),
          ),
          child: const CreateAccountScreen(),
        );

      case AppRoutes.guestTasks:
        return _buildGuestTasksPage(settings.arguments);

      default:
        return null;
    }
  }

  static Widget? _buildTaskFormPage(Object? arguments) {
    if (arguments != null && arguments is! Task) {
      return null;
    }

    final editingTask = arguments as Task?;

    return ChangeNotifierProvider<TaskFormController>(
      create: (context) => TaskFormController(
        tasksController: context.read<TasksController>(),
        editingTask: editingTask,
      ),
      child: const AddTaskScreen(),
    );
  }

  static Widget _buildEditProfilePage() {
    return ChangeNotifierProvider<EditProfileController>(
      create: (context) => EditProfileController(
        profileController: context.read<ProfileController>(),
        saveAvatar: context.read<SaveAvatarUseCase>(),
        deleteAvatar: context.read<DeleteAvatarUseCase>(),
      ),
      child: const EditProfileScreen(),
    );
  }

  static Widget? _buildTaskDetailsPage(Object? arguments) {
    if (arguments is! TaskDetailsArguments) return null;

    return TaskDetailsScreen(taskId: arguments.taskId, date: arguments.date);
  }

  static Widget? _buildGuestTasksPage(Object? arguments) {
    if (arguments is! GuestTasksArguments) return null;

    return ChangeNotifierProvider<GuestTasksController>(
      create: (context) => GuestTasksController(
        authController: context.read<AuthController>(),
        tasksController: context.read<TasksController>(),
        email: arguments.email,
        password: arguments.password,
      ),
      child: const GuestTasksScreen(),
    );
  }

  static Widget? _buildRepeatSchedulePage(Object? arguments) {
    if (arguments is! RepeatScheduleArguments) return null;

    return ChangeNotifierProvider<RepeatScheduleController>(
      create: (_) => RepeatScheduleController(
        dueDate: arguments.dueDate,
        initialRule: arguments.rule,
      ),
      child: const RepeatScheduleScreen(),
    );
  }
}
