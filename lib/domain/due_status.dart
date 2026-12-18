/// State of a due date. It is always computed from the current day and never
/// saved in the DB, where it would become outdated.
enum DueStatus { none, expired, expiringSoon, valid }

/// From how many days before the due date we start to warn the user.
const expiringSoonDays = 30;

/// Days left before [dueDate]: 0 is today, negative values are in the past.
int daysUntil(DateTime dueDate, {DateTime? today}) {
  final now = today ?? DateTime.now();
  // In UTC every day lasts 24 hours. With local times, the days when the clock
  // changes last 23 or 25 hours and the result could be wrong by one.
  return DateTime.utc(dueDate.year, dueDate.month, dueDate.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
}

DueStatus dueStatusOf(DateTime? dueDate, {DateTime? today}) {
  if (dueDate == null) return DueStatus.none;

  final days = daysUntil(dueDate, today: today);
  if (days < 0) return DueStatus.expired;
  if (days <= expiringSoonDays) return DueStatus.expiringSoon;
  return DueStatus.valid;
}

/// The same day one year after [date], proposed as the due date of a renewal.
/// February 29 becomes February 28 when the next year is not a leap year
/// (DateTime would move it to March 1).
DateTime oneYearAfter(DateTime date) {
  final next = DateTime(date.year + 1, date.month, date.day);
  if (next.month == date.month) return next;
  // Day 0 of a month is the last day of the month before.
  return DateTime(date.year + 1, date.month + 1, 0);
}
