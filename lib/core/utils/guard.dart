import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failure.dart';
import 'package:tasky/core/utils/result.dart';

/// Maps a thrown object to a [Failure]. Public so repositories can also use it
/// for errors that arrive inside streams.
Failure mapErrorToFailure(Object error) {
  if (error is AuthException) {
    return AuthFailure(code: error.code, message: error.message);
  }
  if (error is NetworkException) {
    return NetworkFailure(cause: error);
  }
  if (error is ConfigurationException) {
    return ConfigurationFailure(error.message);
  }
  if (error is SyncException) {
    return SyncFailure(error.message);
  }
  if (error is Exception) {
    return StorageFailure(cause: error);
  }
  return UnexpectedFailure(cause: error);
}

Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Ok<T>(await action());
  } catch (e) {
    return Err<T>(mapErrorToFailure(e));
  }
}

Result<T> guardSync<T>(T Function() action) {
  try {
    return Ok<T>(action());
  } catch (e) {
    return Err<T>(mapErrorToFailure(e));
  }
}
