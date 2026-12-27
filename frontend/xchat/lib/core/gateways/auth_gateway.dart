final class AuthIdentity {
  const AuthIdentity({required this.id, this.email, this.phone});
  final String id;
  final String? email;
  final String? phone;
}

/// Authentication access. Hides the Supabase Auth SDK; implementations throw only `AppException`s.
abstract interface class AuthGateway {
  AuthIdentity? get currentIdentity;

  /// Emits the current identity on subscription, then on every sign-in / sign-out.
  Stream<AuthIdentity?> get identityChanges;

  Future<void> sendPhoneOtp(String phone);
  Future<AuthIdentity> verifyPhoneOtp({required String phone, required String code});
  Future<AuthIdentity> signInWithEmail({required String email, required String password});

  /// Returns null when the project requires email confirmation first (no session yet).
  Future<AuthIdentity?> signUpWithEmail({required String email, required String password});

  Future<void> signOut();

  /// Calls the server-side `delete-account` function, then drops the local session.
  Future<void> deleteAccount();
}
