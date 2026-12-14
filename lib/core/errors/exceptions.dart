import 'package:tasky/core/enums/auth_error_code.dart';

final class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => 'StorageException($message)';
}

final class AuthException implements Exception {
  const AuthException(this.message, {this.code = AuthErrorCode.unknown});

  final String message;
  final AuthErrorCode code;

  @override
  String toString() => 'AuthException($code, $message)';
}

final class ConfigurationException implements Exception {
  const ConfigurationException(this.message);

  final String message;

  @override
  String toString() => 'ConfigurationException($message)';
}

final class SyncException implements Exception {
  const SyncException(this.message);

  final String message;

  @override
  String toString() => 'SyncException($message)';
}

/// The device could not reach the server (offline, timeout, DNS).
final class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException($message)';
}
