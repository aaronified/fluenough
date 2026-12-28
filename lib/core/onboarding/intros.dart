/// What the app has offered and what became of it (wiki/Plan-Onboarding.md,
/// sections 8 and 11): the setting `intros`, an entry for each invitation,
/// hint and card by a permanent id, and the review tests taken. Pure Dart.
library;

import 'dart:convert';

import '../progress/streak.dart' show dateOnly;

/// The version of the offers this app brings. An install filled for an
/// earlier one is filled from its history again at launch, for the offers
/// brought since, so a change that brings a new offer raises this and lists
/// it in [kIntroSince].
const int kIntroVersion = 1;

/// The version of the offers that first brought each offer, by its id without
/// what follows a colon.
const Map<String, int> kIntroSince = <String, int>{
  IntroId.hardCards: 1,
  IntroId.speaking: 1,
  IntroId.reviewAsk: 1,
  IntroId.reviewCard: 1,
  IntroId.reminder: 1,
  IntroId.languages: 1,
  IntroId.widget: 1,
  IntroId.backup: 1,
  IntroId.swipe: 1,
  IntroId.sound: 1,
  IntroId.languageBar: 1,
  'level': 1,
  'level_card': 1,
  'shorter_days': 1,
  'reading': 1,
  'no_voice': 1,
};

/// The version of the offers that first brought [id].
int introSince(String id) => kIntroSince[id.split(':').first] ?? kIntroVersion;

/// The ids of the offers. They are stored, so they never change.
abstract final class IntroId {
  static const String hardCards = 'hard_cards';
  static const String speaking = 'speaking';
  static const String reviewAsk = 'review_ask';
  static const String reviewCard = 'review_card';

  /// The days the reviewing question's card was held back, after a change of
  /// the app's language. No offer: the pace does not count it.
  static const String reviewHeld = 'review_held';
  static const String reminder = 'reminder';
  static const String languages = 'languages';
  static const String widget = 'widget';
  static const String backup = 'backup';
  static const String swipe = 'swipe';
  static const String sound = 'sound';
  static const String languageBar = 'language_bar';
  static String level(String code) => 'level:$code';
  static String levelCard(String code) => 'level_card:$code';
  static String shorterDays(String code) => 'shorter_days:$code';
  static String reading(String code) => 'reading:$code';
  static String noVoice(String code) => 'no_voice:$code';
}

/// What became of an offer: taken, or already in use ([done]), or turned
/// down for good ([refused]).
enum IntroOutcome { done, refused }

/// One offer: the days it was shown or dismissed, and what became of it.
class Intro {
  const Intro({this.days = const <DateTime>[], this.outcome});

  final List<DateTime> days;

  /// Null while nothing was decided.
  final IntroOutcome? outcome;
}

/// Every offer's [Intro], by id, with the version of the offers it was filled
/// for and the day it was filled.
class Intros {
  const Intros({
    this.entries = const <String, Intro>{},
    this.version = 0,
    this.filled,
  });

  final Map<String, Intro> entries;

  /// The [kIntroVersion] it was last filled for, or 0 for never.
  final int version;

  /// The day it was last filled.
  final DateTime? filled;

  Intro? operator [](String id) => entries[id];

  /// This with [id] shown, or dismissed, on [day].
  Intros shownOn(String id, DateTime day) {
    final old = entries[id];
    return _with(
      id,
      Intro(days: _days(<DateTime>[...?old?.days, day]), outcome: old?.outcome),
    );
  }

  /// This with [id] kept, shown on no day: a course's level test moved to
  /// Today's card from an offer the pace rules did not count.
  Intros noted(String id) =>
      entries.containsKey(id) ? this : _with(id, const Intro());

  /// This with [id] ended as [outcome]. A refusal stays one.
  Intros ended(String id, IntroOutcome outcome) {
    final old = entries[id];
    if (old?.outcome == IntroOutcome.refused) return this;
    return _with(
      id,
      Intro(days: old?.days ?? const <DateTime>[], outcome: outcome),
    );
  }

  /// This filled from history on [day]: each of [done] where nothing was
  /// decided. History is read once for an offer, when a version first brings
  /// it (section 11), so only those [since] the [version] last filled for are
  /// marked, or every one [again], as after a restore. An offer shown and not
  /// yet decided is left to come back.
  Intros filledWith(
    Iterable<String> done,
    DateTime day, {
    bool again = false,
    int Function(String id) since = introSince,
  }) {
    final next = <String, Intro>{...entries};
    for (final id in done) {
      if (!again && since(id) <= version) continue;
      final old = next[id];
      if (old?.outcome != null) continue;
      next[id] = Intro(
        days: old?.days ?? const <DateTime>[],
        outcome: IntroOutcome.done,
      );
    }
    return Intros(entries: next, version: kIntroVersion, filled: dateOnly(day));
  }

  /// What a restore of [backup] leaves: this phone's entries and the
  /// backup's, with the days of both; where both decided an offer, this
  /// phone's stands.
  Intros mergedWith(Intros backup) => Intros(
    entries: <String, Intro>{
      for (final id in <String>{...entries.keys, ...backup.entries.keys})
        id: Intro(
          days: _days(<DateTime>[
            ...?entries[id]?.days,
            ...?backup.entries[id]?.days,
          ]),
          outcome: entries[id]?.outcome ?? backup.entries[id]?.outcome,
        ),
    },
    version: version > backup.version ? version : backup.version,
    filled: filled ?? backup.filled,
  );

  Intros _with(String id, Intro intro) => Intros(
    entries: <String, Intro>{...entries, id: intro},
    version: version,
    filled: filled,
  );

  static List<DateTime> _days(Iterable<DateTime> days) =>
      <DateTime>{for (final day in days) dateOnly(day)}.toList()..sort();

  /// As the setting keeps it: empty where there is nothing to keep.
  String toStored() {
    if (entries.isEmpty && version == 0 && filled == null) return '';
    final ids = entries.keys.toList()..sort();
    return jsonEncode(<String, Object?>{
      'v': version,
      if (filled case final day?) 'filled': _text(day),
      'offers': <String, Object?>{
        for (final id in ids)
          id: <String, Object?>{
            'days': <String>[for (final d in entries[id]!.days) _text(d)],
            if (entries[id]!.outcome case final outcome?) 'was': outcome.name,
          },
      },
    });
  }

  /// What [text] keeps, or null where it cannot be read. An entry, day or
  /// outcome that is not one is left out.
  static Intros? tryParse(String text) {
    if (text.isEmpty) return const Intros();
    final Object? read;
    try {
      read = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (read is! Map<String, Object?>) return null;
    final entries = <String, Intro>{};
    if (read['offers'] case final Map<String, Object?> offers) {
      for (final MapEntry(:key, :value) in offers.entries) {
        if (value is! Map<String, Object?>) continue;
        final days = value['days'];
        entries[key] = Intro(
          days: _days(<DateTime>[
            if (days is List<Object?>)
              for (final day in days) ?_day(day),
          ]),
          outcome: IntroOutcome.values.asNameMap()[value['was']],
        );
      }
    }
    return Intros(
      entries: entries,
      version: switch (read['v']) {
        final int v => v,
        _ => 0,
      },
      filled: _day(read['filled']),
    );
  }
}

/// What history shows of each offer, for an install that had no `intros`
/// for it (section 11).
class IntroEvidence {
  const IntroEvidence({
    this.answered = false,
    this.started = const <String>{},
    this.setUp = false,
    this.reviewing = false,
    this.reminder = false,
    this.hardCards = false,
    this.readingWithoutLatin = const <String>{},
    this.widget = false,
    this.backup = false,
    this.handMinutes = const <String>{},
  });

  /// Any answer in the log.
  final bool answered;

  /// The courses already started, those with a level offer still queued aside.
  final Set<String> started;

  /// Setup finished: it asked the languages known and checked the sound.
  final bool setUp;

  /// Reviewing on, a reviewer code or key, or the guide seen.
  final bool reviewing;

  /// The reminder on, or its time changed.
  final bool reminder;

  /// Already met: the learner has lived with the hard cards.
  final bool hardCards;

  /// Courses whose script is learnt with the Latin reading still shown.
  final Set<String> readingWithoutLatin;

  /// The phone has the widget.
  final bool widget;

  /// A backup made by hand, or read from a file, is among those kept.
  final bool backup;

  /// The courses whose daily minutes were set by hand.
  final Set<String> handMinutes;

  /// The ids the evidence marks done.
  List<String> get done => <String>[
    if (answered) ...<String>[
      IntroId.swipe,
      IntroId.sound,
      IntroId.languageBar,
    ],
    for (final code in started) ...<String>[
      IntroId.level(code),
      IntroId.levelCard(code),
    ],
    if (setUp) ...<String>[IntroId.languages, IntroId.speaking],
    if (reviewing) IntroId.reviewAsk,
    if (reminder) IntroId.reminder,
    if (hardCards) IntroId.hardCards,
    for (final code in readingWithoutLatin) IntroId.reading(code),
    if (widget) IntroId.widget,
    if (backup) IntroId.backup,
    for (final code in handMinutes) IntroId.shorterDays(code),
  ];
}

/// A review test taken (section 7): the day, the language its questions were
/// explained in, and its result.
typedef ReviewTestRecord = ({DateTime day, String native, String result});

/// [test] as the setting and the review files write it: the day, the language
/// its questions were explained in, and its result.
Map<String, Object?> reviewTestToJson(ReviewTestRecord test) =>
    <String, Object?>{
      'day': _text(test.day),
      'native': test.native,
      'result': test.result,
    };

/// The setting `review_tests`: [tests] by the language tested. Empty for none.
String reviewTestsToStored(Map<String, ReviewTestRecord> tests) {
  if (tests.isEmpty) return '';
  return jsonEncode(<String, Object?>{
    for (final code in tests.keys.toList()..sort())
      code: reviewTestToJson(tests[code]!),
  });
}

/// The tests [text] keeps, or null where it cannot be read. One that is not
/// whole is left out.
Map<String, ReviewTestRecord>? tryParseReviewTests(String text) {
  if (text.isEmpty) return const <String, ReviewTestRecord>{};
  final Object? read;
  try {
    read = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (read is! Map<String, Object?>) return null;
  final code = RegExp(r'^[a-z]{2,3}$');
  final tests = <String, ReviewTestRecord>{};
  for (final MapEntry(:key, :value) in read.entries) {
    if (!code.hasMatch(key) || value is! Map<String, Object?>) continue;
    final day = _day(value['day']);
    final native = value['native'];
    final result = value['result'];
    if (day == null || native is! String || result is! String) continue;
    tests[key] = (day: day, native: native, result: result);
  }
  return tests;
}

/// The whole calendar days from [from] to [to], whatever the clocks did.
int calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

String _text(DateTime day) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-${two(day.month)}-'
      '${two(day.day)}';
}

DateTime? _day(Object? text) {
  if (text is! String) return null;
  final match = RegExp(r'^(\d{4})-(\d\d)-(\d\d)$').firstMatch(text);
  if (match == null) return null;
  return DateTime(
    int.parse(match[1]!),
    int.parse(match[2]!),
    int.parse(match[3]!),
  );
}
