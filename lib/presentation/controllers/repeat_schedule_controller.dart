import 'package:flutter/material.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/presentation/screens/repeat/models/repeat_choice.dart';
import 'package:tasky/presentation/screens/repeat/models/repeat_unit.dart';

/// Holds the draft state of the repeat schedule screen and turns it into a
/// [RecurrenceRule].
///
/// The domain knows daily / weekly / monthly / custom (every N days). The
/// screen offers "Custom: every N Days or Weeks", which maps to:
/// - Days  -> [RecurrenceFrequency.custom] with the interval
/// - Weeks -> [RecurrenceFrequency.weekly] with the interval and weekdays
class RepeatScheduleController extends ChangeNotifier {
  RepeatScheduleController({
    required DateTime dueDate,
    RecurrenceRule? initialRule,
  }) : _dueDate = dueDate,
       _weekdays = {dueDate.weekday},
       intervalController = TextEditingController(text: '1') {
    final rule = initialRule;
    if (rule != null) _loadRule(rule);
    intervalController.addListener(_onIntervalChanged);
  }

  static const int minInterval = 1;
  static const int maxInterval = 99;

  final DateTime _dueDate;
  final TextEditingController intervalController;

  RepeatChoice _choice = RepeatChoice.daily;
  RepeatUnit _unit = RepeatUnit.days;
  Set<int> _weekdays;
  DateTime? _endDate;
  int _monthlyInterval = 1;
  bool _disposed = false;

  RepeatChoice get choice => _choice;
  RepeatUnit get unit => _unit;
  Set<int> get weekdays => Set.unmodifiable(_weekdays);
  DateTime? get endDate => _endDate;
  DateTime get dueDate => _dueDate;

  bool get showsWeekdays =>
      _choice == RepeatChoice.weekly ||
      (_choice == RepeatChoice.custom && _unit == RepeatUnit.weeks);
  bool get showsMonthDay => _choice == RepeatChoice.monthly;
  bool get showsCustomFields => _choice == RepeatChoice.custom;

  int get monthDay => _dueDate.day;

  int? get _interval {
    final value = int.tryParse(intervalController.text.trim());
    if (value == null || value < minInterval || value > maxInterval) {
      return null;
    }
    return value;
  }

  bool get hasInvalidInterval => showsCustomFields && _interval == null;

  /// Null while the draft is incomplete or invalid.
  RecurrenceRule? get rule {
    if (Validators.recurrence(dueDate: _dueDate, endDate: _endDate) != null) {
      return null;
    }

    final end = _endDate;

    switch (_choice) {
      case RepeatChoice.daily:
        return RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          endDate: end,
        );
      case RepeatChoice.weekly:
        return RecurrenceRule(
          frequency: RecurrenceFrequency.weekly,
          daysOfWeek: _sortedWeekdays,
          endDate: end,
        );
      case RepeatChoice.monthly:
        return RecurrenceRule(
          frequency: RecurrenceFrequency.monthly,
          interval: _monthlyInterval,
          endDate: end,
        );
      case RepeatChoice.custom:
        final interval = _interval;
        if (interval == null) return null;

        return switch (_unit) {
          RepeatUnit.days => RecurrenceRule(
            frequency: RecurrenceFrequency.custom,
            interval: interval,
            endDate: end,
          ),
          RepeatUnit.weeks => RecurrenceRule(
            frequency: RecurrenceFrequency.weekly,
            interval: interval,
            daysOfWeek: _sortedWeekdays,
            endDate: end,
          ),
        };
    }
  }

  bool get canSave => rule != null;

  void selectChoice(RepeatChoice value) {
    if (_disposed || _choice == value) return;

    _choice = value;
    notifyListeners();
  }

  void selectUnit(RepeatUnit value) {
    if (_disposed || _unit == value) return;

    _unit = value;
    notifyListeners();
  }

  void toggleWeekday(int weekday) {
    if (_disposed) return;

    if (_weekdays.contains(weekday)) {
      // A weekly repeat always needs at least one day.
      if (_weekdays.length == 1) return;
      _weekdays = {..._weekdays}..remove(weekday);
    } else {
      _weekdays = {..._weekdays, weekday};
    }

    notifyListeners();
  }

  void setEndDate(DateTime? value) {
    if (_disposed) return;

    final date = value?.dateOnly;
    _endDate = date != null && date.isBefore(_dueDate.dateOnly) ? null : date;
    notifyListeners();
  }

  List<int> get _sortedWeekdays => _weekdays.toList()..sort();

  void _loadRule(RecurrenceRule rule) {
    // The due date may have moved past the old end date; drop it then.
    final end = rule.endDate?.dateOnly;
    _endDate = end != null && end.isBefore(_dueDate.dateOnly) ? null : end;

    switch (rule.frequency) {
      case RecurrenceFrequency.daily || RecurrenceFrequency.custom:
        if (rule.interval == 1) {
          _choice = RepeatChoice.daily;
        } else {
          _setCustom(RepeatUnit.days, rule.interval);
        }
      case RecurrenceFrequency.weekly:
        _weekdays = {...?rule.daysOfWeek};
        if (_weekdays.isEmpty) _weekdays = {_dueDate.weekday};
        if (rule.interval == 1) {
          _choice = RepeatChoice.weekly;
        } else {
          _setCustom(RepeatUnit.weeks, rule.interval);
        }
      case RecurrenceFrequency.monthly:
        _choice = RepeatChoice.monthly;
        _monthlyInterval = rule.interval;
    }
  }

  void _setCustom(RepeatUnit unit, int interval) {
    _choice = RepeatChoice.custom;
    _unit = unit;
    intervalController.text = '$interval';
  }

  void _onIntervalChanged() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    intervalController.dispose();
    super.dispose();
  }
}
