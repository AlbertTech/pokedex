import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.imageUrl,
  });

  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String imageUrl;

  String get displayName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [
    id,
    username,
    firstName,
    lastName,
    email,
    imageUrl,
  ];
}
