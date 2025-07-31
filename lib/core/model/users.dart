import 'package:json_annotation/json_annotation.dart';
part 'users.g.dart';

@JsonSerializable(explicitToJson: true)
class Users {
  @JsonKey(defaultValue: <User>[])
  final List<User> users;

  const Users({required this.users});

  factory Users.fromJson(Map<String, dynamic> json)=> _$UsersFromJson(json);

  Map<String, dynamic> toJson() => _$UsersToJson(this);
}

@JsonSerializable(explicitToJson: true)
class User {
  final String userId;
  final String name;
  final String email;
  final String profilePicture;

  @JsonKey(unknownEnumValue: UserStatus.unknown)
  final UserStatus status;

  @JsonKey(unknownEnumValue: UserRole.unknown)
  final UserRole role;

  const User({
    required this.userId,
    required this.name,
    required this.email,
    required this.profilePicture,
    required this.status,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}

enum UserStatus {
  @JsonValue('online')
  online,
  @JsonValue('offline')
  offline,
  @JsonValue('away')
  away,
  @JsonValue('do_not_disturb')
  doNotDisturb,

  // 미정의 값 대비
  unknown,
}

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('member')
  member,

  // 미정의 값 대비
  unknown,
}