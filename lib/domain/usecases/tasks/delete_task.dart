import 'dart:developer' as developer;

import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/services/clock.dart';
import 'package:tasky/core/utils/result.dart';
import 'package:tasky/domain/repositories/notification_repository.dart';
import 'package:tasky/domain/repositories/tasks_repository.dart';

final class DeleteTask {
  const DeleteTask(
    this._repository, {
    required Clock clock,
    NotificationRepository? notificationRepository,
  }) : _clock = clock,
       _notificationRepository = notificationRepository;

  final TasksRepository _repository;
  final Clock _clock;
  final NotificationRepository? _notificationRepository;

  Future<Result<void>> call(String id, String userId) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Err<void>(const ValidationFailure(ValidationError.invalidUserId));
    }

    final now = _clock();
    final result = await _repository.deleteTask(id, cleanUserId, now);

    if (result.isOk) {
      // Best effort: a reminder problem must not fail the deletion.
      final reminderResult = await _notificationRepository?.cancelReminder(id);
      if (reminderResult?.isErr == true) {
        developer.log(
          'Could not cancel reminder for deleted task $id.',
          name: 'tasky.notifications',
          error: reminderResult?.failureOrNull,
        );
      }
    }

    return result;
  }
}
