import 'package:tasky/domain/entities/user.dart';

final class UserModel extends User {
  const UserModel({
    required super.id,
    required super.isGuest,
    required super.createdAt,
    super.email,
  });

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      isGuest: user.isGuest,
      createdAt: user.createdAt,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawGuest = map['is_guest'];
    final bool isGuest;
    if (rawGuest is bool) {
      isGuest = rawGuest;
    } else if (rawGuest is int) {
      isGuest = rawGuest == 1;
    } else {
      isGuest = true;
    }

    final rawCreatedAt = map['created_at'];
    final DateTime createdAt;
    if (rawCreatedAt is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(rawCreatedAt);
    } else if (rawCreatedAt is String) {
      createdAt = DateTime.parse(rawCreatedAt);
    } else {
      createdAt = DateTime.now();
    }

    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String?,
      isGuest: isGuest,
      createdAt: createdAt,
    );
  }

  User toEntity() {
    return User(id: id, email: email, isGuest: isGuest, createdAt: createdAt);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'is_guest': isGuest ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }
}
