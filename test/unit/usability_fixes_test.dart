import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/enums/app_theme_mode.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/domain/entities/task_stats.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/repeat_schedule_controller.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/controllers/task_form_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/home/home_screen.dart';
import 'package:tasky/presentation/screens/onboarding/data/onboarding_data.dart';
import 'package:tasky/presentation/screens/repeat/repeat_schedule_screen.dart';
import 'package:tasky/presentation/screens/settings/widgets/appearance_sheet.dart';
import 'package:tasky/presentation/screens/tasks/add_task_screen.dart';
import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_status_tabs.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';

class _FakeTasksController extends ChangeNotifier implements TasksController {
  _FakeTasksController([this.undatedInstances = const []]);

  @override
  final List<TaskInstance> undatedInstances;

  @override
  DateTime get currentTime => DateTime(2025, 1, 15, 10);

  @override
  bool get hasTasks => undatedInstances.isNotEmpty;

  @override
  bool get hasCompleted => false;

  @override
  bool isBusy(TaskInstance instance) => false;

  @override
  TaskStats todayStatsFor(DateTime now) =>
      const TaskStats(total: 0, done: 0, overdue: 0);

  @override
  List<TaskInstance> todayInstancesFor(DateTime now) => const [];

  @override
  List<TaskInstance> upcomingInstancesFor(DateTime now) => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ChangeNotifier
    implements ProfileController {
  @override
  String get displayName => 'Mona';

  @override
  Null get profile => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettingsController extends ChangeNotifier
    implements SettingsController {
  @override
  AppThemeMode themeMode = AppThemeMode.system;

  @override
  Future<bool> changeTheme(AppThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    return true;
  }

  @override
  bool get notificationsEnabled => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  // The real fonts, so that text is measured as it is on a phone.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const families = {
      'Inter': ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'],
      'IBMPlexSansArabic': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    };
    for (final MapEntry(key: family, value: weights) in families.entries) {
      final loader = FontLoader(family);
      for (final weight in weights) {
        final bytes = File('assets/fonts/$family-$weight.ttf').readAsBytes();
        loader.addFont(bytes.then(ByteData.sublistView));
      }
      await loader.load();
    }
  });

  Future<void> pump(
    WidgetTester tester, {
    required String language,
    required double textScale,
    required Widget child,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          locale: Locale(language),
          theme: AppTheme.of(Brightness.light, Locale(language)),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectNoCutText(WidgetTester tester, Finder scope) {
    final texts = find.descendant(of: scope, matching: find.byType(RichText));
    expect(texts, findsWidgets);
    for (final element in texts.evaluate()) {
      final text = element.widget as RichText;
      final size = (element.renderObject! as RenderBox).size;
      final painter = TextPainter(
        text: text.text,
        textDirection: TextDirection.ltr,
        textScaler: text.textScaler,
        maxLines: text.maxLines,
      )..layout(maxWidth: size.width + 0.5);
      expect(
        painter.didExceedMaxLines,
        isFalse,
        reason: text.text.toPlainText(),
      );
      expect(
        painter.height,
        lessThanOrEqualTo(size.height + 0.5),
        reason: text.text.toPlainText(),
      );
      painter.dispose();
    }
  }

  testWidgets('the keyboard stays closed after picking a date', (tester) async {
    await pump(
      tester,
      language: 'en',
      textScale: 1,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<TaskFormController>(
            create: (_) =>
                TaskFormController(tasksController: _FakeTasksController()),
          ),
          ChangeNotifierProvider<SettingsController>(
            create: (_) => _FakeSettingsController(),
          ),
        ],
        child: const AddTaskScreen(),
      ),
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(tester.testTextInput.isVisible, isTrue);

    for (final row in [l10n.noDueDate, l10n.noTime]) {
      await tester.tap(find.byType(TextField).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text(row), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
    }
  });

  for (final hasTask in [true, false]) {
    testWidgets('Home with an undated task: $hasTask', (tester) async {
      final created = DateTime(2025, 1, 15);
      final task = Task(
        id: 'one',
        userId: 'guest',
        title: 'Buy milk',
        createdAt: created,
        updatedAt: created,
      );
      await pump(
        tester,
        language: 'en',
        textScale: 1,
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<TasksController>(
              create: (_) =>
                  _FakeTasksController([if (hasTask) TaskInstance(task: task)]),
            ),
            ChangeNotifierProvider<ProfileController>(
              create: (_) => _FakeProfileController(),
            ),
          ],
          child: HomeScreen(onShowCompleted: () {}),
        ),
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      final shown = hasTask ? findsOneWidget : findsNothing;
      final hidden = hasTask ? findsNothing : findsOneWidget;
      expect(find.text('Buy milk'), shown);
      expect(find.text(l10n.nothingDueToday), shown);
      expect(find.text(l10n.todayEmptyTitle), hidden);
    });
  }

  for (final language in ['en', 'ar']) {
    testWidgets('appearance sheet scrolls with a large font ($language)', (
      tester,
    ) async {
      final settings = _FakeSettingsController();
      await pump(
        tester,
        language: language,
        textScale: 2,
        child: ChangeNotifierProvider<SettingsController>.value(
          value: settings,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => AppearanceSheet.show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      final l10n = await AppLocalizations.delegate.load(Locale(language));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text(l10n.dark));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.dark));
      expect(settings.themeMode, AppThemeMode.dark);

      await tester.ensureVisible(find.text(l10n.done));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.done));
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceSheet), findsNothing);
    });

    for (final scale in [1.0, 1.2, 1.3, 2.0]) {
      testWidgets('status tabs are not cut ($language, $scale)', (
        tester,
      ) async {
        await pump(
          tester,
          language: language,
          textScale: scale,
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TaskStatusTabs(selected: TasksTab.all, onChanged: (_) {}),
            ),
          ),
        );
        expectNoCutText(tester, find.byType(TaskStatusTabs));
      });
    }

    testWidgets('repeat buttons fit a large font ($language)', (tester) async {
      await pump(
        tester,
        language: language,
        textScale: 2,
        child: ChangeNotifierProvider(
          create: (_) =>
              RepeatScheduleController(dueDate: DateTime(2025, 1, 15)),
          child: const RepeatScheduleScreen(),
        ),
      );
      expectNoCutText(tester, find.byType(BottomActionBar));
      expect(tester.takeException(), isNull);
    });
  }

  test('Arabic has its own onboarding illustrations', () {
    final arabic = OnboardingData.imagePathsFor(const Locale('ar'));
    expect(arabic, [AppAssets.onboarding1Ar, AppAssets.onboarding2Ar]);
    for (final path in [
      ...arabic,
      ...OnboardingData.imagePathsFor(const Locale('en')),
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}
