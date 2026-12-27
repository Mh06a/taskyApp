/// What the notifications screen knows about reminders.
///
/// The app reads the operating system's permission, so this reflects
/// the reminder setting and the OS permission status.
enum NotificationsState { notRequested, allowed, disabled }
