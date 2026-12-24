/// What the notifications screen knows about reminders.
///
/// The app cannot read the operating system's permission, so this reflects
/// the reminder setting and the answer given in this session.
enum NotificationsState { notRequested, allowed, disabled }
