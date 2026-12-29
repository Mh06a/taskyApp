import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/enums/recurrence_frequency.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/models/recurrence_rule_model.dart';
import 'package:tasky/data/models/task_model.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';

void main() {
  group('TaskModel Serialization & Entity Mapping', () {
    final now = DateTime(2025, 1, 10, 12, 0);

    test('converts Task entity to TaskModel and back to Map cleanly', () {
      final rule = RecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        interval: 2,
        daysOfWeek: const [1, 3],
      );

      final task = Task(
        id: 'task_123',
        userId: 'user_456',
        title: 'Test Task',
        description: 'Description',
        isImportant: true,
        dueDate: now,
        hasDueTime: true,
        createdAt: now,
        updatedAt: now,
        recurrenceRule: rule,
      );

      final model = TaskModel.fromEntity(task);
      final map = model.toMap();

      expect(map['id'], 'task_123');
      expect(map['user_id'], 'user_456');
      expect(map['title'], 'Test Task');
      expect(map['is_important'], 1);
      expect(map['has_due_time'], 1);
      expect(map['recurrence_rule'], isNotNull);

      final restoredModel = TaskModel.fromMap(map);
      final restoredEntity = restoredModel.toEntity();

      expect(restoredEntity.id, task.id);
      expect(restoredEntity.userId, task.userId);
      expect(restoredEntity.title, task.title);
      expect(restoredEntity.isImportant, true);
      expect(
        restoredEntity.recurrenceRule?.frequency,
        RecurrenceFrequency.weekly,
      );
      expect(restoredEntity.recurrenceRule?.interval, 2);
      expect(restoredEntity.recurrenceRule?.daysOfWeek, [1, 3]);
    });

    test('RecurrenceRuleModel handles null and invalid json gracefully', () {
      expect(RecurrenceRuleModel.fromJsonString(null), isNull);
      expect(
        () => RecurrenceRuleModel.fromJsonString('invalid json'),
        throwsA(isA<StorageException>()),
      );
    });
  });
}
