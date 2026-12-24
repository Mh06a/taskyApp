/// What the sign-in screen should do after the user submits the form.
enum SignInStep {
  /// A field is invalid; the form shows the errors.
  invalid,

  /// The device holds guest tasks and the user must decide what to do with
  /// them before the sign-in is carried out.
  chooseGuestData,

  /// The user is signed in.
  signedIn,

  /// Signing in failed; `SignInController.errorMessage` explains why.
  failed,
}
