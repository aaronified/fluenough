/// The move to the explaining language (ADR-0064): `language_model` 1.
library;

import 'dart:math' as math;

import '../core/decks/language_summary.dart' show SummaryCourse;
import '../core/languages/language_skills.dart' show englishCode;
import '../core/logs/log_entry.dart' show describeError;
import 'app_state.dart';
import 'course_explaining.dart';
import 'language_skills.dart';

extension LanguageMigration on AppState {
  /// Brings a learner from before the explaining language to it, changing
  /// nothing they see: each course they learn keeps the language it is shown
  /// in today, the most common of those becomes the usual one, and a course
  /// in another keeps it as the learner's own choice. Run at launch, before
  /// anything is drawn or removed, and after a restore, before the restored
  /// languages download. Safe to run twice. Never throws: what fails is
  /// logged and tried again next launch, as is a course with neither an index
  /// nor decks on the phone to say what it is made in.
  void migrateLanguages() {
    if (settings.languageModel.isEmpty) {
      try {
        _toExplaining();
      } on Object catch (e, stack) {
        log.warning(
          describeError('Moving the language choices failed', e, stack),
        );
      }
    }
    settleCourses();
  }

  void _toExplaining() {
    // A new install has nothing to keep, and English is not taken as known.
    if (settings.spokenLanguages.isEmpty && learningCodes.isEmpty) {
      settings.languageModel = '1';
      return;
    }
    // What launch makes of the saved lists, which today's choice reads.
    ensureEnglishKnown();
    dropUnspokenLanguages();
    final learning = learningCodes;
    final codes = learning.isNotEmpty
        ? learning
        : <String>{for (final l in languages) l.code};
    final uses = <String, String>{};
    var waiting = false;
    for (final code in codes) {
      try {
        final use = settings.courseUse(code) ?? _shownToday(code);
        if (use == null) {
          // No decks and no index yet: it can be said next time.
          final downloads = deckDownloads;
          if (downloads != null && downloads.index == null) waiting = true;
          continue;
        }
        uses[code] = use;
        settings.setCourseUse(code, use, offered: _codesOf(code));
      } on Object catch (e, stack) {
        log.warning(describeError('Moving $code failed', e, stack));
        waiting = true;
      }
    }
    if (uses.isNotEmpty) {
      if (settings.explainingLanguage.isEmpty) {
        settings.explainingLanguage = _mostCommon(uses.values);
      }
      final usual = settings.explainingLanguage;
      for (final MapEntry(key: code, value: use) in uses.entries) {
        if (use != usual && settings.courseNative(code) == null) {
          settings.setCourseNative(code, use, offered: _codesOf(code));
        }
      }
    }
    if (!waiting) settings.languageModel = '1';
  }

  List<String> _codesOf(String code) => <String>[
    for (final option in madeIn(code)) option.native.code,
  ];

  /// What [code]'s course showed before ADR-0064: the language chosen for it
  /// while a deck teaches it from it, else the one that covers the most of its
  /// units, ties going to the best known; among those the learner speaks, else
  /// all. Read from the phone's decks, else from the index.
  String? _shownToday(String code) {
    var options = <({String code, int covered})>[
      for (final course in summaryOf(code)?.courses ?? const <SummaryCourse>[])
        (
          code: course.native,
          covered: course.hasPath ? course.coveredUnits : 0,
        ),
    ];
    if (options.isEmpty) {
      options = <({String code, int covered})>[
        for (final option in madeIn(code))
          (code: option.native.code, covered: option.covered ?? 0),
      ];
    }
    final spoken = <({String code, int covered})>[
      for (final option in options)
        if (settings.rankOf(option.code) != null) option,
    ];
    if (spoken.isNotEmpty) options = spoken;
    if (options.isEmpty) return null;
    final chosen = settings.courseNative(code);
    if (chosen != null && options.any((o) => o.code == chosen)) return chosen;
    int rank(String native) =>
        settings.rankOf(native) ?? settings.spokenLanguages.length;
    return options.reduce((best, o) {
      final more = o.covered.compareTo(best.covered);
      if (more != 0) return more > 0 ? o : best;
      return rank(o.code) < rank(best.code) ? o : best;
    }).code;
  }

  /// The language most of [codes] are; of several as common, the app's, else
  /// English, else the first.
  String _mostCommon(Iterable<String> codes) {
    final counts = <String, int>{};
    for (final code in codes) {
      counts[code] = (counts[code] ?? 0) + 1;
    }
    final most = counts.values.reduce(math.max);
    final tied = <String>[
      for (final MapEntry(:key, :value) in counts.entries)
        if (value == most) key,
    ];
    if (tied.contains(appLanguageCode)) return appLanguageCode;
    return tied.contains(englishCode) ? englishCode : tied.first;
  }
}
