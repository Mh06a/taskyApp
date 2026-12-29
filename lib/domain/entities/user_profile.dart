import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.userId,
    required this.name,
    this.quote = '',
    this.avatarPath,
    this.avatarStoragePath,
    this.email,
    this.isGuest = true,
    this.updatedAt,
  });

  final String userId;
  final String name;
  final String quote;
  final String? avatarPath;
  final String? avatarStoragePath;
  final String? email;
  final bool isGuest;
  final DateTime? updatedAt;

  static const _unset = Object();

  UserProfile copyWith({
    String? userId,
    String? name,
    String? quote,
    Object? avatarPath = _unset,
    Object? avatarStoragePath = _unset,
    Object? email = _unset,
    bool? isGuest,
    Object? updatedAt = _unset,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      quote: quote ?? this.quote,
      avatarPath: identical(avatarPath, _unset)
          ? this.avatarPath
          : avatarPath as String?,
      avatarStoragePath: identical(avatarStoragePath, _unset)
          ? this.avatarStoragePath
          : avatarStoragePath as String?,
      email: identical(email, _unset) ? this.email : email as String?,
      isGuest: isGuest ?? this.isGuest,
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : updatedAt as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    userId,
    name,
    quote,
    avatarPath,
    avatarStoragePath,
    email,
    isGuest,
    updatedAt,
  ];

  @override
  String toString() => 'UserProfile($userId, name: $name, guest: $isGuest)';
}
