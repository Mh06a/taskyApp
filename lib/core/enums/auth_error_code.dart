/// Stable codes for authentication failures. The UI maps each code to a
/// localized message; server text is never shown to the user.
enum AuthErrorCode {
  invalidCredentials,
  emailAlreadyRegistered,
  weakPassword,
  invalidEmail,
  invalidCode,
  emailNotConfirmed,
  rateLimited,
  notSignedIn,
  unknown,
}
