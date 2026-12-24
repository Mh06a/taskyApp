import 'package:flutter/material.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/domain/entities/recurrence_rule.dart';
import 'package:tasky/domain/entities/task.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';

class TaskFormController extends ChangeNotifier with ErrorMessageMixin {
  TaskFormController({
    required TasksController tasksController,
    Task? editingTask,
  }) : _tasksController = tasksController,
       _editingTask = editingTask,
       titleController = TextEditingController(text: editingTask?.title),
       descriptionController = TextEditingController(
         text: editingTask?.description,
       ),
       _isImportant = editingTask?.isImportant ?? false,
       _dueDate = editingTask?.dueDate,
       _hasDueTime = editingTask?.hasDueTime ?? false,
       _recurrenceRule = editingTask?.recurrenceRule {
    titleController.addListener(_clearTitleError);
    descriptionController.addListener(_clearDescriptionError);
  }

  final TasksController _tasksController;
  final Task? _editingTask;

  final TextEditingController titleController;
  final TextEditingController descriptionController;

  bool _isImportant;
  DateTime? _dueDate;
  bool _hasDueTime;
  RecurrenceRule? _recurrenceRule;
  bool _isSaving = false;
  bool _disposed = false;

  ValidationError? _titleError;
  ValidationError? _descriptionError;

  bool get isEditing => _editingTask != null;
  DateTime? get dueDate => _dueDate;
  bool get hasDueTime => _hasDueTime && _dueDate != null;
  RecurrenceRule? get recurrenceRule => _recurrenceRule;
  bool get isSaving => _isSaving;
  bool get isImportant => _isImportant;

  void setImportant(bool value) {
    if (_disposed || _isImportant == value) return;
    _isImportant = value;
    notifyListeners();
  }

  DateTime get now => _tasksController.currentTime;

  TimeOfDay? get time {
    if (!hasDueTime || _dueDate == null) return null;

    return TimeOfDay.fromDateTime(_dueDate!);
  }

  String? get titleErrorText => switch (_titleError) {
    ValidationError.titleEmpty => 'Task title is required',
    ValidationError.titleTooLong => 'Maximum ${Limits.taskTitle} characters',
    _ => null,
  };

  String? get descriptionErrorText => switch (_descriptionError) {
    ValidationError.descriptionTooLong =>
      'Maximum ${Limits.taskDescription} characters',
    _ => null,
  };

  void setRecurrenceRule(RecurrenceRule? rule) {
    if (_disposed || _dueDate == null || _recurrenceRule == rule) return;

    _recurrenceRule = rule;
    notifyListeners();
  }

  void setDate(DateTime selected) {
    if (_disposed) return;
    final current = _dueDate;

    _dueDate = DateTime(
      selected.year,
      selected.month,
      selected.day,
      hasDueTime ? current?.hour ?? 0 : 0,
      hasDueTime ? current?.minute ?? 0 : 0,
    );

    notifyListeners();
  }

  void setTime(TimeOfDay value) {
    if (_disposed) return;
    final current = _dueDate;
    if (current == null) return;

    _dueDate = DateTime(
      current.year,
      current.month,
      current.day,
      value.hour,
      value.minute,
    );

    _hasDueTime = true;
    notifyListeners();
  }

  void removeTime() {
    if (_disposed) return;
    final current = _dueDate;

    if (current != null) {
      _dueDate = DateTime(current.year, current.month, current.day);
    }

    _hasDueTime = false;
    notifyListeners();
  }

  void removeDate() {
    if (_disposed) return;
    _dueDate = null;
    _hasDueTime = false;
    _recurrenceRule = null;
    notifyListeners();
  }

  /// Validates and saves the task.
  /// Returns true when the operation succeeds.
  Future<bool> submit() async {
    if (_disposed || _isSaving) return false;

    clearError();

    if (!_validate()) return false;

    _isSaving = true;
    notifyListeners();

    try {
      final title = titleController.text.trim();
      final description = descriptionController.text.trim();

      final editingTask = _editingTask;

      final success = editingTask == null
          ? await _tasksController.addNewTask(
              title: title,
              description: description,
              isImportant: _isImportant,
              dueDate: _dueDate,
              hasDueTime: hasDueTime,
              recurrenceRule: _recurrenceRule,
            )
          : await _tasksController.updateExistingTask(
              editingTask.copyWith(
                title: title,
                description: description,
                isImportant: _isImportant,
                dueDate: _dueDate,
                hasDueTime: hasDueTime,
                recurrenceRule: _recurrenceRule,
              ),
            );

      if (_disposed) return success;

      if (!success) {
        errorMessage = _tasksController.errorMessage ?? 'Could not save task.';
      }

      return success;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  bool _validate() {
    _titleError = Validators.taskTitle(titleController.text.trim());
    _descriptionError = Validators.taskDescription(
      descriptionController.text.trim(),
    );

    _notify();

    return _titleError == null && _descriptionError == null;
  }

  void _clearTitleError() {
    if (_disposed || _titleError == null) return;

    _titleError = null;
    _notify();
  }

  void _clearDescriptionError() {
    if (_disposed || _descriptionError == null) return;

    _descriptionError = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
