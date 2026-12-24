/// Credentials carried to the "guest tasks found" screen, which completes the
/// sign-in once the user chose what happens to the guest tasks.
class GuestTasksArguments {
  const GuestTasksArguments({required this.email, required this.password});

  final String email;
  final String password;
}
