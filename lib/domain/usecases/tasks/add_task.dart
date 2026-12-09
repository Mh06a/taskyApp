import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/services/id_generator.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class AddTask {
  const AddTask({
    required TasksRepository repository,
    required IdGenerator idGenerator,
    required Clock clock,
    NotificationRepository? notificationRepository,
  })  : _repository = repository,
        _idGenerator = idGenerator,
        _clock = clock,
        _notificationRepository = notificationRepository;

  final TasksRepository _repository;
  final IdGenerator _idGenerator;
  final Clock _clock;
  final NotificationRepository? _notificationRepository;

  Future<Result<Task>> call({
    required String title,
    String description = '',
    bool isImportant = false,
    DateTime? dueDate,
    bool hasDueTime = false,
    DateTime? reminderTime,
    RecurrenceRule? recurrenceRule,
    String? userId,
  }) async {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();

    final error = Validators.taskTitle(cleanTitle) ??
        Validators.taskDescription(cleanDescription);
    if (error != null) return Err<Task>(ValidationFailure(error));

    final now = _clock();
    final task = Task(
      id: _idGenerator.generate(),
      title: cleanTitle,
      description: cleanDescription,
      isImportant: isImportant,
      dueDate: dueDate,
      hasDueTime: dueDate != null && hasDueTime,
      reminderTime: reminderTime,
      createdAt: now,
      updatedAt: now,
      recurrenceRule: recurrenceRule,
      userId: userId,
    );

    final saved = await _repository.addTask(task);
    if (saved.isErr) return Err<Task>(saved.failureOrNull!);

    if (task.canHaveReminder && _notificationRepository != null) {
      try {
        await _notificationRepository.scheduleReminder(task);
      } catch (_) {
        // Notification failure must not cause task creation to fail.
      }
    }

    return Ok<Task>(task);
  }
}
