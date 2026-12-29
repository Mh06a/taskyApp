import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/enums/validation_error.dart';

/// Failures carry codes, never text meant for the user. The UI localizes them.
/// The optional `message` fields exist for logs only.
sealed class Failure {
  const Failure({this.cause});

  final Object? cause;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.error);

  final ValidationError error;

  @override
  String toString() => 'ValidationFailure($error)';
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(this.id);

  final String id;

  @override
  String toString() => 'NotFoundFailure($id)';
}

final class StorageFailure extends Failure {
  const StorageFailure({super.cause});

  @override
  String toString() => 'StorageFailure($cause)';
}

final class AuthFailure extends Failure {
  const AuthFailure({this.code = AuthErrorCode.unknown, this.message});

  final AuthErrorCode code;
  final String? message;

  @override
  String toString() => 'AuthFailure($code, $message)';
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.cause});

  @override
  String toString() => 'NetworkFailure($cause)';
}

final class ConfigurationFailure extends Failure {
  const ConfigurationFailure([this.message]);

  final String? message;

  @override
  String toString() => 'ConfigurationFailure($message)';
}

final class SyncFailure extends Failure {
  const SyncFailure([this.message]);

  final String? message;

  @override
  String toString() => 'SyncFailure($message)';
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.cause});

  @override
  String toString() => 'UnexpectedFailure($cause)';
}
