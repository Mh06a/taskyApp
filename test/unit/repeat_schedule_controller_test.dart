import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/presentation/controllers/repeat_schedule_controller.dart';

void main() {
  group('RepeatScheduleController end date', () {
    test('starts without an optional end date', () {
      final controller = RepeatScheduleController(
        dueDate: DateTime(2025, 1, 1),
      );
      addTearDown(controller.dispose);

      expect(controller.endDate, isNull);
      expect(controller.canSave, isTrue);
    });

    test('keeps a valid existing end date', () {
      final controller = RepeatScheduleController(
        dueDate: DateTime(2025, 1, 1),
        initialRule: RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          endDate: DateTime(2025, 1, 10),
        ),
      );
      addTearDown(controller.dispose);

      expect(controller.endDate, DateTime(2025, 1, 10));
    });

    test('drops an old end date before the moved due date', () {
      final controller = RepeatScheduleController(
        dueDate: DateTime(2025, 1, 20),
        initialRule: RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          endDate: DateTime(2025, 1, 10),
        ),
      );
      addTearDown(controller.dispose);

      expect(controller.endDate, isNull);
      expect(controller.canSave, isTrue);
    });

    test('accepts a new end date on or after the due date', () {
      final controller = RepeatScheduleController(
        dueDate: DateTime(2025, 1, 20),
      );
      addTearDown(controller.dispose);

      controller.setEndDate(DateTime(2025, 1, 21));

      expect(controller.endDate, DateTime(2025, 1, 21));
      expect(controller.canSave, isTrue);
    });

    test('clears the optional end date', () {
      final controller = RepeatScheduleController(
        dueDate: DateTime(2025, 1, 1),
        initialRule: RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          endDate: DateTime(2025, 1, 10),
        ),
      );
      addTearDown(controller.dispose);

      controller.setEndDate(null);

      expect(controller.endDate, isNull);
      expect(controller.canSave, isTrue);
    });
  });
}
