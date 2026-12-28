/// When an introduction may be shown (wiki/Plan-Onboarding.md, section 8):
/// the pace rules, counted on the days the learner practised. Pure Dart.
library;

import '../models/review_event.dart';
import '../progress/streak.dart' show dateOnly;
import 'intros.dart';

/// The introductions, the one that wins first where two are due together.
enum Introduction {
  level,
  shorterDays,
  hardCards,
  reading,
  speaking,
  reviewing,
  reminder,
  languages,
  widget,
  backup,
}

/// The offers that are invitations, by the part of their ids before a colon.
/// A hint, and the test card's days, are none.
const Set<String> _invitationIds = <String>{
  'level',
  'shorter_days',
  'reading',
  IntroId.hardCards,
  IntroId.speaking,
  IntroId.reviewAsk,
  IntroId.reminder,
  IntroId.languages,
  IntroId.widget,
  IntroId.backup,
};

/// The days an invitation was shown: what [invitationAllowed] paces.
List<DateTime> invitationDays(Intros intros) => <DateTime>[
  for (final MapEntry(key: id, value: intro) in intros.entries.entries)
    if (_invitationIds.contains(id.split(':').first)) ...intro.days,
];

/// The day of practice from which the daily reminder is offered.
const int kReminderPracticeDay = 4;

/// The days of practice from which the other introductions are offered.
const int kShorterDaysPracticeDay = 3;
const int kLanguagesPracticeDay = 6;
const int kWidgetPracticeDay = 12;
const int kBackupPracticeDay = 21;

/// How many cards a learner keeps missing before they are offered together.
const int kHardCards = 3;

/// Whether "Make the day shorter?" is due: two of the last three days, of
/// those [missed] says whether the day ended neither finished nor with its
/// minutes used, newest first.
bool shorterDayDue(Iterable<bool> missed) =>
    missed.take(3).where((day) => day).length >= 2;

/// Whether the daily reminder may be offered on [today]: from the fourth day
/// of practice, while it is not [on] and its time never changed
/// ([timeChanged]), and where [mayOffer] allows the offer [asked] stands
/// for.
bool reminderOfferDue({
  required Intro? asked,
  required DateTime today,
  required List<DateTime> practised,
  required bool on,
  required bool timeChanged,
}) =>
    !on &&
    !timeChanged &&
    practised.length >= kReminderPracticeDay &&
    mayOffer(asked, today: today, practised: practised);

/// Whether an invitation may come on [today]: never on the day the offers were
/// [filled] from history, which is the day of the update that brought them or
/// of a restore (section 11), nor before they were.
bool invitationDayReached(DateTime? filled, DateTime today) =>
    filled != null && calendarDaysBetween(filled, today) > 0;

/// The days with an answer in [log], oldest first, each at midnight. A level
/// test's credit is no answer, so a day with nothing else is none.
List<DateTime> practiceDays(Iterable<ReviewEvent> log) =>
    <DateTime>{for (final event in log.practised) dateOnly(event.at.toLocal())}
        .toList()
      ..sort();

/// Whether an invitation may be shown on [today]: [shownOn] are the days one
/// was, [practised] the days practised. [catchingUp] is a course behind, and
/// [busyOpen] an app open in which What's New, the deck update question or
/// the font check came.
bool invitationAllowed({
  required DateTime today,
  required Iterable<DateTime> shownOn,
  required List<DateTime> practised,
  bool catchingUp = false,
  bool busyOpen = false,
}) {
  if (catchingUp || busyOpen) return false;
  final now = dateOnly(today);
  final before = <DateTime>[
    for (final day in practised)
      if (day.isBefore(now)) day,
  ];
  // Not on the first day of practice after more than 14 days away.
  if (before.isNotEmpty && calendarDaysBetween(before.last, now) > 14) {
    return false;
  }
  DateTime? last;
  for (final day in shownOn) {
    final shown = dateOnly(day);
    if (last == null || shown.isAfter(last)) last = shown;
  }
  if (last == null) return true;
  final latest = last;
  // One a day.
  if (!latest.isBefore(now)) return false;
  // A day of practice with none between two.
  if (!before.any((day) => day.isAfter(latest))) return false;
  // After the 14th day of practice, a week apart.
  return before.length < 14 || calendarDaysBetween(latest, now) >= 7;
}

/// Whether the offer [intro] stands for may be shown on [today]: never
/// after it was taken or refused; after "Not now", once more, at least 30
/// days and 10 days of practice later; never a third time.
bool mayOffer(
  Intro? intro, {
  required DateTime today,
  required List<DateTime> practised,
}) {
  if (intro == null) return true;
  if (intro.outcome != null || intro.days.length > 1) return false;
  if (intro.days.isEmpty) return true;
  final first = dateOnly(intro.days.single);
  final now = dateOnly(today);
  return calendarDaysBetween(first, now) >= 30 &&
      practised
              .where((day) => day.isAfter(first) && !day.isAfter(now))
              .length >=
          10;
}
