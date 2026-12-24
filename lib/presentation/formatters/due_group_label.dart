import 'package:tasky/core/enums/due_group.dart';
import 'package:tasky/l10n/app_localizations.dart';

abstract final class DueGroupLabel {
  /// Display order of the open groups on a task list.
  static const List<DueGroup> order = [
    DueGroup.overdue,
    DueGroup.today,
    DueGroup.later,
    DueGroup.noDate,
  ];

  static String of(DueGroup group, AppLocalizations l10n) {
    return switch (group) {
      DueGroup.overdue => l10n.overdue,
      DueGroup.today => l10n.today,
      DueGroup.later => l10n.upcoming,
      DueGroup.noDate => l10n.noDate,
    };
  }
}
