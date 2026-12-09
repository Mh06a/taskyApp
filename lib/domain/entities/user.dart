import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.isGuest,
    required this.createdAt,
    this.email,
  });

  final String id;
  final String? email;
  final bool isGuest;
  final DateTime createdAt;

  static const _unset = Object();

  User copyWith({
    String? id,
    Object? email = _unset,
    bool? isGuest,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: identical(email, _unset) ? this.email : email as String?,
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, email, isGuest, createdAt];

  @override
  String toString() => 'User(id: $id, email: $email, guest: $isGuest)';
}
