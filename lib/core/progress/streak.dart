/// Midnight at the start of [time]'s calendar day, in its time zone.
DateTime dateOnly(DateTime time) => time.isUtc
    ? DateTime.utc(time.year, time.month, time.day)
    : DateTime(time.year, time.month, time.day);

/// [day] moved by whole calendar days, safe across daylight saving changes.
DateTime addDays(DateTime day, int days) => day.isUtc
    ? DateTime.utc(day.year, day.month, day.day + days)
    : DateTime(day.year, day.month, day.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The current streak at [now] over the moments [times] of answers:
/// consecutive days with an answer, ending today, or yesterday if today has
/// none yet, so that a streak is not broken before the day is over. Once a
/// whole day has been missed it is 0. The one rule Today, the summary and the
/// streak achievements all use.
int streakOfTimes(Iterable<DateTime> times, DateTime now) {
  final days = <DateTime>{for (final t in times) dateOnly(t)};
  var day = dateOnly(now);
  if (!days.contains(day)) day = addDays(day, -1);
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = addDays(day, -1);
  }
  return streak;
}

/// The runs of consecutive days with an answer over the moments [times]: how
/// long the latest was, whether or not it still holds, and the longest. Both
/// 0 with no answer.
({int last, int best}) streakRuns(Iterable<DateTime> times) {
  final days = <DateTime>{for (final t in times) dateOnly(t)}.toList()..sort();
  var last = 0;
  var best = 0;
  for (var i = 0; i < days.length; i++) {
    last = i > 0 && isSameDay(addDays(days[i - 1], 1), days[i]) ? last + 1 : 1;
    if (last > best) best = last;
  }
  return (last: last, best: best);
}
