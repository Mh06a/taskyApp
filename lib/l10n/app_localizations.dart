import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasky'**
  String get appTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskTitle;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @important.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get important;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get searchTasks;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasks;

  /// No description provided for @noMatchingTasks.
  ///
  /// In en, this message translates to:
  /// **'No matching tasks'**
  String get noMatchingTasks;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description added.'**
  String get noDescription;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @followDeviceSetting.
  ///
  /// In en, this message translates to:
  /// **'Follow your device setting'**
  String get followDeviceSetting;

  /// No description provided for @useLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Always use the light theme'**
  String get useLightTheme;

  /// No description provided for @useDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Always use the dark theme'**
  String get useDarkTheme;

  /// No description provided for @remindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders are on'**
  String get remindersOn;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersOff;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @aboutTasky.
  ///
  /// In en, this message translates to:
  /// **'About Tasky'**
  String get aboutTasky;

  /// No description provided for @privacyData.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get privacyData;

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get cloudSync;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @taskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetails;

  /// No description provided for @saveTask.
  ///
  /// In en, this message translates to:
  /// **'Save task'**
  String get saveTask;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description · optional'**
  String get descriptionOptional;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title · required'**
  String get titleRequired;

  /// No description provided for @addNotes.
  ///
  /// In en, this message translates to:
  /// **'Add notes or details'**
  String get addNotes;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @sortAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get sortAndFilter;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @toDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get toDo;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @noTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get noTime;

  /// No description provided for @doesNotRepeat.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get doesNotRepeat;

  /// No description provided for @pickDueDateFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a due date first'**
  String get pickDueDateFirst;

  /// No description provided for @setRepeatSchedule.
  ///
  /// In en, this message translates to:
  /// **'Set a repeat schedule'**
  String get setRepeatSchedule;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @endDateOptional.
  ///
  /// In en, this message translates to:
  /// **'End date · optional'**
  String get endDateOptional;

  /// No description provided for @removeEndDate.
  ///
  /// In en, this message translates to:
  /// **'Remove end date'**
  String get removeEndDate;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @notRequested.
  ///
  /// In en, this message translates to:
  /// **'Not requested'**
  String get notRequested;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @readyToSync.
  ///
  /// In en, this message translates to:
  /// **'Ready to sync'**
  String get readyToSync;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get upToDate;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with one task'**
  String get todayEmptyTitle;

  /// No description provided for @nothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled yet.'**
  String get nothingScheduled;

  /// No description provided for @nothingDueToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today.'**
  String get nothingDueToday;

  /// No description provided for @startUsingTasky.
  ///
  /// In en, this message translates to:
  /// **'Start using Tasky'**
  String get startUsingTasky;

  /// No description provided for @welcomeTasky.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tasky.'**
  String get welcomeTasky;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @whatCallYou.
  ///
  /// In en, this message translates to:
  /// **'What should I call you? Your name appears in your daily greeting.'**
  String get whatCallYou;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @supportCopied.
  ///
  /// In en, this message translates to:
  /// **'Support email copied to clipboard.'**
  String get supportCopied;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get clearData;

  /// No description provided for @clearDataQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear data on this device?'**
  String get clearDataQuestion;

  /// No description provided for @dataCleared.
  ///
  /// In en, this message translates to:
  /// **'Data on this device has been cleared.'**
  String get dataCleared;

  /// No description provided for @highlightTask.
  ///
  /// In en, this message translates to:
  /// **'Highlight this task in your list'**
  String get highlightTask;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted.'**
  String get taskDeleted;

  /// No description provided for @deleteTaskQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get deleteTaskQuestion;

  /// No description provided for @taskNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This task is no longer available.'**
  String get taskNotAvailable;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark task as done'**
  String get markDone;

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark task as not done'**
  String get markNotDone;

  /// No description provided for @guestTasks.
  ///
  /// In en, this message translates to:
  /// **'Guest tasks'**
  String get guestTasks;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @repeatTask.
  ///
  /// In en, this message translates to:
  /// **'Repeat task'**
  String get repeatTask;

  /// No description provided for @taskTitleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Task title is required'**
  String get taskTitleRequiredError;

  /// No description provided for @nameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequiredError;

  /// No description provided for @emailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Email address is required'**
  String get emailRequiredError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequiredError;

  /// No description provided for @couldNotLoadTasks.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks.'**
  String get couldNotLoadTasks;

  /// No description provided for @couldNotSaveTask.
  ///
  /// In en, this message translates to:
  /// **'Could not save task. Please try again.'**
  String get couldNotSaveTask;

  /// No description provided for @couldNotDeleteTask.
  ///
  /// In en, this message translates to:
  /// **'Could not delete task.'**
  String get couldNotDeleteTask;

  /// No description provided for @couldNotRestoreTask.
  ///
  /// In en, this message translates to:
  /// **'Could not restore task.'**
  String get couldNotRestoreTask;

  /// No description provided for @couldNotUpdateTask.
  ///
  /// In en, this message translates to:
  /// **'Could not update the task.'**
  String get couldNotUpdateTask;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @repeatsDaily.
  ///
  /// In en, this message translates to:
  /// **'Repeats daily'**
  String get repeatsDaily;

  /// No description provided for @repeatsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Repeats weekly'**
  String get repeatsWeekly;

  /// No description provided for @repeatsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Repeats monthly'**
  String get repeatsMonthly;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count, plural, one{# day} other{# days}}'**
  String everyDays(int count);

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count, plural, one{# week} other{# weeks}}'**
  String everyWeeks(int count);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count, plural, one{# month} other{# months}}'**
  String everyMonths(int count);

  /// No description provided for @everyWeekday.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String everyWeekday(String day);

  /// No description provided for @everyWeeksOn.
  ///
  /// In en, this message translates to:
  /// **'Every {count, plural, one{# week} other{# weeks}} on {days}'**
  String everyWeeksOn(int count, String days);

  /// No description provided for @everyMonthOn.
  ///
  /// In en, this message translates to:
  /// **'Every {count, plural, one{month} other{# months}} on day {day}'**
  String everyMonthOn(int count, int day);

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Your account tasks and profile are synchronized. Last synced {date} at {time}.'**
  String lastSynced(String date, String time);

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of month'**
  String get dayOfMonth;

  /// No description provided for @dayOfMonthValue.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of each month'**
  String dayOfMonthValue(int day);

  /// No description provided for @intervalRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}'**
  String intervalRange(int min, int max);

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noEndDate;

  /// No description provided for @every.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get every;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get weeks;

  /// No description provided for @repeatScheduleDescription.
  ///
  /// In en, this message translates to:
  /// **'Each scheduled date gets its own task. A missed date leaves your list after 7 days.'**
  String get repeatScheduleDescription;

  /// No description provided for @repeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get repeatOn;

  /// No description provided for @saveRepeat.
  ///
  /// In en, this message translates to:
  /// **'Save repeat'**
  String get saveRepeat;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newestFirst;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @appInformation.
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get appInformation;

  /// No description provided for @localStorageCloud.
  ///
  /// In en, this message translates to:
  /// **'Local storage and optional cloud sync'**
  String get localStorageCloud;

  /// No description provided for @clearDataDevice.
  ///
  /// In en, this message translates to:
  /// **'Clear data on this device'**
  String get clearDataDevice;

  /// No description provided for @dataExplanation.
  ///
  /// In en, this message translates to:
  /// **'This removes your tasks and profile from this device. Data you have synced to your account is not deleted.'**
  String get dataExplanation;

  /// No description provided for @repeatSeriesDelete.
  ///
  /// In en, this message translates to:
  /// **'This deletes the whole repeating series. You can undo this right after.'**
  String get repeatSeriesDelete;

  /// No description provided for @undoDelete.
  ///
  /// In en, this message translates to:
  /// **'You can undo this right after.'**
  String get undoDelete;

  /// No description provided for @newest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @markToDo.
  ///
  /// In en, this message translates to:
  /// **'Mark as to do'**
  String get markToDo;

  /// No description provided for @deleteTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTaskAction;

  /// No description provided for @noTasksFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or show your filters.'**
  String get noTasksFilterHint;

  /// No description provided for @tasksFirstOneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Add task to capture your first one.'**
  String get tasksFirstOneHint;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating your account...'**
  String get creatingAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @atLeastCharacters.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters.'**
  String atLeastCharacters(int count);

  /// No description provided for @captureTask.
  ///
  /// In en, this message translates to:
  /// **'Capture a task'**
  String get captureTask;

  /// No description provided for @updateTask.
  ///
  /// In en, this message translates to:
  /// **'Update your task'**
  String get updateTask;

  /// No description provided for @captureTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write it down now, sort it later.'**
  String get captureTaskSubtitle;

  /// No description provided for @repeatSeriesChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to the whole repeating series.'**
  String get repeatSeriesChanges;

  /// No description provided for @syncOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is off'**
  String get syncOffTitle;

  /// No description provided for @syncOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are saved on this device. Turn on sync to access account tasks across devices.'**
  String get syncOffDescription;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @syncReadyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your tasks will sync with your account.'**
  String get syncReadyDescription;

  /// No description provided for @syncingLabel.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncingLabel;

  /// No description provided for @syncingTitle.
  ///
  /// In en, this message translates to:
  /// **'Syncing your tasks...'**
  String get syncingTitle;

  /// No description provided for @syncingDescription.
  ///
  /// In en, this message translates to:
  /// **'You can keep using Tasky while your changes sync.'**
  String get syncingDescription;

  /// No description provided for @syncedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your account tasks and profile are synchronized.'**
  String get syncedDescription;

  /// No description provided for @syncFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are safe on this device. Try syncing again.'**
  String get syncFailedDescription;

  /// No description provided for @syncAcrossDevices.
  ///
  /// In en, this message translates to:
  /// **'Sync across devices'**
  String get syncAcrossDevices;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @quoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Quote · optional'**
  String get quoteOptional;

  /// No description provided for @couldNotSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile.'**
  String get couldNotSaveProfile;

  /// No description provided for @couldNotClearData.
  ///
  /// In en, this message translates to:
  /// **'Could not clear data. Please try again.'**
  String get couldNotClearData;

  /// No description provided for @couldNotRequestNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not request notification permission.'**
  String get couldNotRequestNotifications;

  /// No description provided for @couldNotSaveChoice.
  ///
  /// In en, this message translates to:
  /// **'Could not save your choice. Please try again.'**
  String get couldNotSaveChoice;

  /// No description provided for @couldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile. Please try again.'**
  String get couldNotLoadProfile;

  /// No description provided for @couldNotSaveTaskStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not update task status. Please try again.'**
  String get couldNotSaveTaskStatus;

  /// No description provided for @couldNotUpdateTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not update task. Please try again.'**
  String get couldNotUpdateTaskMessage;

  /// No description provided for @couldNotSaveTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not save task. Please try again.'**
  String get couldNotSaveTaskMessage;

  /// No description provided for @couldNotDeleteTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not delete task. Please try again.'**
  String get couldNotDeleteTaskMessage;

  /// No description provided for @couldNotRestoreTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not restore task. Please try again.'**
  String get couldNotRestoreTaskMessage;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @incorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get incorrectCredentials;

  /// No description provided for @networkTryAgain.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get networkTryAgain;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name cannot exceed {count} characters.'**
  String nameTooLong(int count);

  /// No description provided for @maximumCharacters.
  ///
  /// In en, this message translates to:
  /// **'Maximum {count} characters'**
  String maximumCharacters(int count);

  /// No description provided for @minimumCharacters.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters'**
  String minimumCharacters(int count);

  /// No description provided for @maximumCharactersField.
  ///
  /// In en, this message translates to:
  /// **'Use at most {count} characters'**
  String maximumCharactersField(int count);

  /// No description provided for @pageOfPages.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pageOfPages(int current, int total);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @onboardingCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture tasks in seconds.'**
  String get onboardingCaptureTitle;

  /// No description provided for @onboardingCaptureDescription.
  ///
  /// In en, this message translates to:
  /// **'Start with a title. Add a date, time or repeat schedule only when you need it.'**
  String get onboardingCaptureDescription;

  /// No description provided for @onboardingOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'See your day at a glance.'**
  String get onboardingOverviewTitle;

  /// No description provided for @onboardingOverviewDescription.
  ///
  /// In en, this message translates to:
  /// **'See what\'s due today, what\'s coming up and tomorrow\'s schedule.'**
  String get onboardingOverviewDescription;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Smarter steps, calmer days.'**
  String get splashTagline;

  /// No description provided for @eSara.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sara'**
  String get eSara;

  /// No description provided for @selectingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Selecting photo...'**
  String get selectingPhoto;

  /// No description provided for @taskExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Book dentist appointment'**
  String get taskExample;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest mode'**
  String get guestMode;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @nameAndPhoto.
  ///
  /// In en, this message translates to:
  /// **'Name and photo'**
  String get nameAndPhoto;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettings;

  /// No description provided for @appearanceLanguageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Appearance, language and notifications'**
  String get appearanceLanguageNotifications;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out.'**
  String get signOutFailed;

  /// No description provided for @makeItYours.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get makeItYours;

  /// No description provided for @guestTasksFound.
  ///
  /// In en, this message translates to:
  /// **'Guest tasks found'**
  String get guestTasksFound;

  /// No description provided for @importingTasks.
  ///
  /// In en, this message translates to:
  /// **'Importing your tasks'**
  String get importingTasks;

  /// No description provided for @continuingWithoutImport.
  ///
  /// In en, this message translates to:
  /// **'Continuing without import'**
  String get continuingWithoutImport;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importing;

  /// No description provided for @syncPreference.
  ///
  /// In en, this message translates to:
  /// **'Sync preference'**
  String get syncPreference;

  /// No description provided for @repeatSummary.
  ///
  /// In en, this message translates to:
  /// **'Repeat summary'**
  String get repeatSummary;

  /// No description provided for @privacyYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data is yours'**
  String get privacyYourData;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Here is where Tasky keeps your information.'**
  String get privacyIntro;

  /// No description provided for @whereDataLives.
  ///
  /// In en, this message translates to:
  /// **'Where your data lives'**
  String get whereDataLives;

  /// No description provided for @onThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onThisDevice;

  /// No description provided for @localDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasks, profile and settings are saved locally.'**
  String get localDataDescription;

  /// No description provided for @cloudOptional.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync (optional)'**
  String get cloudOptional;

  /// No description provided for @cloudOptionalDescription.
  ///
  /// In en, this message translates to:
  /// **'Only used when you sign in and turn on sync across devices.'**
  String get cloudOptionalDescription;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @clearing.
  ///
  /// In en, this message translates to:
  /// **'Clearing...'**
  String get clearing;

  /// No description provided for @completeFieldsAbove.
  ///
  /// In en, this message translates to:
  /// **'Complete the fields above'**
  String get completeFieldsAbove;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'REMINDERS'**
  String get reminders;

  /// No description provided for @howRemindersWork.
  ///
  /// In en, this message translates to:
  /// **'How reminders work'**
  String get howRemindersWork;

  /// No description provided for @reminderMoves.
  ///
  /// In en, this message translates to:
  /// **'Change a task\'s time and its reminder moves with it.'**
  String get reminderMoves;

  /// No description provided for @reminderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Complete a task before it\'s due, or delete it, to cancel its reminder.'**
  String get reminderCancelled;

  /// No description provided for @reminderNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'Tasks without a date and time won\'t send a reminder.'**
  String get reminderNeedsDate;

  /// No description provided for @androidAlarmDelay.
  ///
  /// In en, this message translates to:
  /// **'Android may deliver reminders later when exact alarm access is unavailable.'**
  String get androidAlarmDelay;

  /// No description provided for @remindersNoPermissionNotice.
  ///
  /// In en, this message translates to:
  /// **'Your tasks and due dates still work without notifications.'**
  String get remindersNoPermissionNotice;

  /// No description provided for @getReminded.
  ///
  /// In en, this message translates to:
  /// **'Get reminded when tasks are due'**
  String get getReminded;

  /// No description provided for @reminderPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasky can send one reminder at the scheduled date and time for each timed task.'**
  String get reminderPermissionDescription;

  /// No description provided for @taskRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'Task reminders are on'**
  String get taskRemindersOn;

  /// No description provided for @taskRemindersOnDescription.
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive one reminder at the scheduled date and time of each timed task.'**
  String get taskRemindersOnDescription;

  /// No description provided for @taskRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Task reminders are off'**
  String get taskRemindersOff;

  /// No description provided for @taskRemindersOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasky won\'t send reminders until you allow notifications again.'**
  String get taskRemindersOffDescription;

  /// No description provided for @turnOffReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn off reminders'**
  String get turnOffReminders;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @signInAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Tasky account. You can always manage tasks as a guest.'**
  String get signInAccountIntro;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountAction;

  /// No description provided for @emailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailPlaceholder;

  /// No description provided for @accountCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Account created. Check your email to confirm it, then sign in.'**
  String get accountCreatedMessage;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'A simple task manager for Android and iOS. Your tasks stay on this device unless you turn on cloud sync.'**
  String get aboutDescription;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}'**
  String removeItem(String item);

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @offlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Your changes are saved on this device. Try again when you are back online.'**
  String get offlineDescription;

  /// No description provided for @syncDidNotFinish.
  ///
  /// In en, this message translates to:
  /// **'Sync didn\'t finish'**
  String get syncDidNotFinish;

  /// No description provided for @syncedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date'**
  String get syncedTitle;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineTitle;

  /// No description provided for @signOutDescription.
  ///
  /// In en, this message translates to:
  /// **'You\'ll return to Home in Guest mode. You can still create and manage tasks without an account.'**
  String get signOutDescription;

  /// No description provided for @takeTaskyWithYou.
  ///
  /// In en, this message translates to:
  /// **'Take Tasky with you'**
  String get takeTaskyWithYou;

  /// No description provided for @guestAccountPitch.
  ///
  /// In en, this message translates to:
  /// **'Use Tasky without an account. Create one if you\'d like to sync across devices.'**
  String get guestAccountPitch;

  /// No description provided for @profileNameLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Profile.'**
  String get profileNameLater;

  /// No description provided for @offlineNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed. You can create and manage tasks offline.'**
  String get offlineNoAccount;

  /// No description provided for @guestTasksKept.
  ///
  /// In en, this message translates to:
  /// **'Your existing guest tasks and profile will be kept with your new account.'**
  String get guestTasksKept;

  /// No description provided for @guestTasksKeepDescription.
  ///
  /// In en, this message translates to:
  /// **'Add an account to take your profile and tasks with you. Cloud sync is optional.'**
  String get guestTasksKeepDescription;

  /// No description provided for @completedTasks.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks'**
  String get completedTasks;

  /// No description provided for @todaysProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get todaysProgress;

  /// No description provided for @progressCompleted.
  ///
  /// In en, this message translates to:
  /// **'{done, plural, =0{No tasks completed} one{1 of {total} tasks completed} other{{done} of {total} tasks completed}}'**
  String progressCompleted(int done, int total);

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @shownInGreeting.
  ///
  /// In en, this message translates to:
  /// **'Shown in your greeting.'**
  String get shownInGreeting;

  /// No description provided for @guestImportQuestion.
  ///
  /// In en, this message translates to:
  /// **'You have {count, plural, one{one task} other{{count} tasks}} on this device. Import them into {email} or keep them separate.'**
  String guestImportQuestion(int count, String email);

  /// No description provided for @guestImportingMessage.
  ///
  /// In en, this message translates to:
  /// **'Signing in and moving {count, plural, one{one task} other{{count} tasks}} into your account.'**
  String guestImportingMessage(int count);

  /// No description provided for @guestSkippedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in. Your {count, plural, one{guest task stays} other{{count} guest tasks stay}} on this device only and are not part of your account.'**
  String guestSkippedMessage(int count);

  /// No description provided for @importTasks.
  ///
  /// In en, this message translates to:
  /// **'Import tasks'**
  String get importTasks;

  /// No description provided for @continueWithoutImport.
  ///
  /// In en, this message translates to:
  /// **'Continue without import'**
  String get continueWithoutImport;

  /// No description provided for @continueHome.
  ///
  /// In en, this message translates to:
  /// **'Continue to Home'**
  String get continueHome;

  /// No description provided for @taskStatusSummary.
  ///
  /// In en, this message translates to:
  /// **'{open, plural, =0{No open tasks} one{1 open task} other{{open} open tasks}} · {done, plural, =0{no completed tasks} one{1 completed task} other{{done} completed tasks}}'**
  String taskStatusSummary(int open, int done);

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @taskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks} =1{1 task} other{{count} tasks}}'**
  String taskCount(int count);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @homeEmptyTodayDescription.
  ///
  /// In en, this message translates to:
  /// **'Add something you\'d like to do today. A title is all you need.'**
  String get homeEmptyTodayDescription;

  /// No description provided for @defaultQuote.
  ///
  /// In en, this message translates to:
  /// **'Small steps count.'**
  String get defaultQuote;

  /// No description provided for @remindersOffNotice.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off, so this task will not notify you.'**
  String get remindersOffNotice;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in.'**
  String get emailAlreadyRegistered;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get weakPassword;

  /// No description provided for @emailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address first, then sign in.'**
  String get emailNotConfirmed;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get tooManyAttempts;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in.'**
  String get notSignedIn;

  /// No description provided for @accountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Accounts are not available in this build of the app.'**
  String get accountsUnavailable;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment and try again.'**
  String get pleaseWait;

  /// No description provided for @couldNotSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not select photo.'**
  String get couldNotSelectPhoto;

  /// No description provided for @couldNotSavePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not save selected photo.'**
  String get couldNotSavePhoto;

  /// No description provided for @quoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Quote cannot exceed {count} characters'**
  String quoteTooLong(int count);

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you a code.'**
  String get resetPasswordIntro;

  /// No description provided for @resetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an account uses this address, a code is on its way. Enter it with your new password.'**
  String get resetCodeSent;

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get resetCode;

  /// No description provided for @resetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired.'**
  String get resetCodeInvalid;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one.'**
  String get passwordChanged;

  /// No description provided for @signOutDataNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'ll return to Guest mode. Your account\'s tasks stay on this device unless you remove them. Tasks you haven\'t synced can\'t be recovered after that.'**
  String get signOutDataNotice;

  /// No description provided for @signOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all devices'**
  String get signOutEverywhere;

  /// No description provided for @signOutRemoveData.
  ///
  /// In en, this message translates to:
  /// **'Sign out and remove data'**
  String get signOutRemoveData;

  /// No description provided for @dataExplanationAccount.
  ///
  /// In en, this message translates to:
  /// **'This removes your tasks and profile from this device and signs you out. Tasks you haven\'t synced will be lost. Data you have synced to your account is not deleted.'**
  String get dataExplanationAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountExplanation.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, tasks, profile and photo from the cloud and from this device. It can\'t be undone.'**
  String get deleteAccountExplanation;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
