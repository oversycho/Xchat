import 'package:equatable/equatable.dart';

final class AuthUser extends Equatable {
  const AuthUser({required this.id, this.email, this.phone});
  final String id;
  final String? email;
  final String? phone;

  /// What to show in the UI as "who is signed in".
  String get label => email ?? phone ?? id;

  @override
  List<Object?> get props => [id, email, phone];
}
