/// Steps of the "guest tasks found" flow.
enum GuestImportPhase {
  /// The user decides whether to import the guest tasks.
  choosing,

  /// Signing in and moving the guest tasks into the account.
  importing,

  /// Signed in; the guest tasks stay on this device only.
  skipped,
}
