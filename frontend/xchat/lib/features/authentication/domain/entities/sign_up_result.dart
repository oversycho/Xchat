import 'package:equatable/equatable.dart';
import 'package:xchat/features/authentication/domain/entities/auth_user.dart';

/// Outcome of creating an account with email + password.
sealed class SignUpResult extends Equatable {
  const SignUpResult();
}

/// The project does not require email confirmation: the user is signed in immediately.
final class SignedUp extends SignUpResult {
  const SignedUp(this.user);
  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

/// The project requires the user to confirm their email before signing in.
final class ConfirmationRequired extends SignUpResult {
  const ConfirmationRequired(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}
