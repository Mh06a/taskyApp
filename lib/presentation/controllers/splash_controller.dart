import 'package:tasky/core/enums/async_status.dart';
import 'package:tasky/domain/usecases/onboarding/get_onboarding_status.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/splash/splash_destination.dart';

/// Loads what the app needs at start-up and decides the first screen.
class SplashController {
  const SplashController({
    required SettingsController settingsController,
    required ProfileController profileController,
    required TasksController tasksController,
    required GetOnboardingStatus getOnboardingStatus,
  }) : _settingsController = settingsController,
       _profileController = profileController,
       _tasksController = tasksController,
       _getOnboardingStatus = getOnboardingStatus;

  static const Duration minimumDuration = Duration(milliseconds: 1200);

  final SettingsController _settingsController;
  final ProfileController _profileController;
  final TasksController _tasksController;
  final GetOnboardingStatus _getOnboardingStatus;

  Future<SplashDestination> resolveDestination() async {
    final minimumDelay = Future<void>.delayed(minimumDuration);
    try {
      await _settingsController.loadSettings();
      if (_settingsController.loadStatus == AsyncStatus.failure) {
        throw StateError('Settings could not be loaded.');
      }

      await _profileController.loadProfile();
      if (_profileController.loadStatus == AsyncStatus.failure ||
          _profileController.activeUserId == null) {
        throw StateError('Profile and user context could not be loaded.');
      }

      final onboardingResult = _getOnboardingStatus();
      final onboardingCompleted = onboardingResult.when<bool>(
        ok: (value) => value,
        err: (failure) {
          throw StateError('Onboarding status could not be loaded: $failure');
        },
      );

      if (!onboardingCompleted) return SplashDestination.onboarding;

      await _tasksController.loadTasks(userId: _profileController.activeUserId);
      if (_tasksController.loadStatus == AsyncStatus.failure) {
        throw StateError('Tasks could not be loaded.');
      }

      return _profileController.profile == null
          ? SplashDestination.welcome
          : SplashDestination.main;
    } finally {
      await minimumDelay;
    }
  }
}
