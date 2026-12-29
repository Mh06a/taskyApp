import 'package:tasky/presentation/screens/tasks/models/tasks_tab.dart';
import 'package:tasky/l10n/app_localizations.dart';

extension TasksTabLabel on TasksTab {
  String label(AppLocalizations l10n) => switch (this) {
    TasksTab.all => l10n.all,
    TasksTab.open => l10n.open,
    TasksTab.completed => l10n.completed,
    TasksTab.overdue => l10n.overdue,
  };
}
