import 'package:equatable/equatable.dart';
import 'package:tasky/domain/entities/user.dart';

sealed class AuthResult extends Equatable {
  const AuthResult();

  @override
  List<Object?> get props => [];
}

final class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class EmailConfirmationRequired extends AuthResult {
  const EmailConfirmationRequired(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}
