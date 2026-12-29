# Notification scheduling

Tasky keeps at most 60 local notifications pending. The planner gathers
eligible reminders across one-off tasks and recurring occurrences, then
schedules the globally earliest 60.

Recurring reminders are generated for a rolling 400-day horizon using the
Domain recurrence rules and the device's local timezone. The queue is rebuilt
at startup, when the app resumes, and after task or notification preference
changes. Reminders beyond the current queue are replenished only after one of
those refresh points; operating systems do not guarantee indefinite delivery
for recurring reminders while the app remains closed.
