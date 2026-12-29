/// Result of a sign-in or sign-up attempt.
enum AuthOutcome {
  /// The user is now signed in.
  success,

  /// The account was created but the email address must be confirmed first.
  confirmationRequired,

  /// Nothing changed; `AuthController.errorMessage` explains why.
  failed,
}
