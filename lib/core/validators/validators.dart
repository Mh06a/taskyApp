import 'package:characters/characters.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/extensions/date_extensions.dart';

abstract final class Validators {
  static final RegExp _resetCodePattern = RegExp(r'^\d{6,10}$');
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static ValidationError? taskTitle(String value) {
    if (value.isEmpty) return ValidationError.titleEmpty;
    if (value.characters.length > Limits.taskTitle) {
      return ValidationError.titleTooLong;
    }
    return null;
  }

  static ValidationError? taskDescription(String value) {
    if (value.characters.length > Limits.taskDescription) {
      return ValidationError.descriptionTooLong;
    }
    return null;
  }

  static ValidationError? userName(String value) {
    if (value.isEmpty) return ValidationError.nameEmpty;
    if (value.characters.length > Limits.userName) {
      return ValidationError.nameTooLong;
    }
    return null;
  }

  static ValidationError? quote(String value) {
    if (value.characters.length > Limits.quote) {
      return ValidationError.quoteTooLong;
    }
    return null;
  }

  /// [value] must already be trimmed.
  static ValidationError? email(String value) {
    if (value.isEmpty) return ValidationError.emailEmpty;
    if (value.length > Limits.emailMax || !_emailPattern.hasMatch(value)) {
      return ValidationError.emailInvalid;
    }
    return null;
  }

  /// For creating or changing a password. Passwords are never trimmed.
  static ValidationError? newPassword(String value) {
    if (value.isEmpty) return ValidationError.passwordEmpty;
    if (value.characters.length < Limits.passwordMin) {
      return ValidationError.passwordTooShort;
    }
    if (value.length > Limits.passwordMax) {
      return ValidationError.passwordTooLong;
    }
    return null;
  }

  /// For signing in: existing accounts may predate the current password rules.
  static ValidationError? signInPassword(String value) {
    return value.isEmpty ? ValidationError.passwordEmpty : null;
  }

  /// The one-time code from the reset email. [value] must already be trimmed.
  static ValidationError? resetCode(String value) {
    return _resetCodePattern.hasMatch(value)
        ? null
        : ValidationError.resetCodeInvalid;
  }

  /// A recurring task needs a first date to repeat from, and the rule must not
  /// end before that date.
  static ValidationError? recurrence({
    required DateTime? dueDate,
    required DateTime? endDate,
  }) {
    if (dueDate == null) return ValidationError.recurrenceRequiresDueDate;
    if (endDate != null && endDate.dateOnly.isBefore(dueDate.dateOnly)) {
      return ValidationError.recurrenceEndsBeforeStart;
    }
    return null;
  }
}
