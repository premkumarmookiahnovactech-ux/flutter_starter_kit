import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? accessToken;
  final String? refreshToken;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.accessToken,
    this.refreshToken,
  });

  @override
  List<Object?> get props => [id, name, email];
}
