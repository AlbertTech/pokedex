import 'package:pokedex/core/utils/json_map.dart';
import 'package:pokedex/features/auth/domain/entities/auth_user.dart';

/// Reads and writes the user in DummyJSON's format, which is also how it
/// is saved on the device.
abstract final class AuthUserModel {
  static AuthUser fromJson(JsonMap json) => AuthUser(
    id: json['id'] as int,
    username: json['username'] as String,
    firstName: json['firstName'] as String? ?? '',
    lastName: json['lastName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    imageUrl: json['image'] as String? ?? '',
  );

  static JsonMap toJson(AuthUser user) => {
    'id': user.id,
    'username': user.username,
    'firstName': user.firstName,
    'lastName': user.lastName,
    'email': user.email,
    'image': user.imageUrl,
  };
}
