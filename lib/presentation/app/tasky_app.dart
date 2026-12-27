import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tasky/presentation/app/app_resume_listener.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:tasky/app/di/app_dependencies.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/domain/usecases/onboarding/complete_onboarding.dart';
import 'package:tasky/domain/usecases/onboarding/get_onboarding_status.dart';
import 'package:tasky/domain/usecases/profile/delete_avatar_usecase.dart';
import 'package:tasky/domain/usecases/profile/save_avatar_usecase.dart';
import 'package:tasky/presentation/app/app_router.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/domain/usecases/notifications/request_notification_permission.dart';
import 'package:tasky/domain/usecases/notifications/get_notification_permission.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

class TaskyApp extends StatelessWidget {
  const TaskyApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<GetOnboardingStatus>.value(
          value: dependencies.getOnboardingStatus,
        ),
        Provider<CompleteOnboarding>.value(
          value: dependencies.completeOnboarding,
        ),
        Provider<SaveAvatarUseCase>.value(
          value: dependencies.saveAvatarUseCase,
        ),
        Provider<DeleteAvatarUseCase>.value(
          value: dependencies.deleteAvatarUseCase,
        ),
        Provider<RequestNotificationPermission>.value(
          value: dependencies.requestNotificationPermission,
        ),
        Provider<GetNotificationPermission>.value(
          value: dependencies.getNotificationPermission,
        ),

        ChangeNotifierProvider<TasksController>.value(
          value: dependencies.tasksController,
        ),
        ChangeNotifierProvider<ProfileController>.value(
          value: dependencies.profileController,
        ),
        ChangeNotifierProvider<SettingsController>.value(
          value: dependencies.settingsController,
        ),
        ChangeNotifierProvider<AuthController>.value(
          value: dependencies.authController,
        ),
        ChangeNotifierProvider<SyncController>.value(
          value: dependencies.syncController,
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return AppResumeListener(
            onResume: dependencies.tasksController.refresh,
            notificationTaskIds: dependencies.notificationTaskIds,
            child: const _TaskyMaterialApp(),
          );
        },
      ),
    );
  }
}

class _TaskyMaterialApp extends StatelessWidget {
  const _TaskyMaterialApp();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsController>(
      builder: (context, settings, child) {
        return MaterialApp(
          navigatorKey: AppNavigator.navigatorKey,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          debugShowCheckedModeBanner: false,

          theme: AppTheme.of(Brightness.light, const Locale('en')),
          darkTheme: AppTheme.of(Brightness.dark, const Locale('en')),
          themeMode: settings.materialThemeMode,

          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale == null) return const Locale('en');
            for (final supported in supportedLocales) {
              if (supported.languageCode == locale.languageCode) {
                return supported;
              }
            }
            return const Locale('en');
          },

          // Fonts depend on the language, which is only known below
          // MaterialApp once "system default" has been resolved.
          builder: (context, child) => AnimatedTheme(
            data: AppTheme.of(
              Theme.of(context).brightness,
              Localizations.localeOf(context),
            ),
            child: child!,
          ),

          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRouter.onGenerateRoute,
        );
      },
    );
  }
}
