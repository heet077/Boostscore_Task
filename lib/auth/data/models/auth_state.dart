/// Auth state model for the BoostScore authentication flow.
///
/// Represents all possible states during login/OTP verification.
/// Used by [AuthNotifier] to drive UI and routing decisions.
enum AuthStatus {
  /// Initial state — checking secure storage for existing token.
  initial,

  /// OTP has been sent, waiting for user input.
  otpSent,

  /// Verification or storage check in progress.
  loading,

  /// User is authenticated with a valid token.
  authenticated,

  /// Not authenticated — no token found or session expired.
  unauthenticated,

  /// An error occurred during auth flow.
  error,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.token,
    this.emailOrPhone,
    this.errorMessage,
  });

  final AuthStatus status;
  final String? token;
  final String? emailOrPhone;
  final String? errorMessage;

  /// Whether the user has a valid session.
  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? emailOrPhone,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      emailOrPhone: emailOrPhone ?? this.emailOrPhone,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
