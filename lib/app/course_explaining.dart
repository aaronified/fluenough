/// Which language explains each course the learner takes (ADR-0064,
/// wiki/Plan-Language-Selection.md): the rule of
/// `core/languages/explaining.dart` over what the decks are made in.
library;

import 'dart:ui' show PlatformDispatcher;

import '../core/decks/deck_index.dart';
import '../core/decks/language_summary.dart' show SummaryCourse;
import '../core/languages/explaining.dart';
import '../core/languages/language_skills.dart' show englishCode;
import '../core/models/deck.dart';
import 'app_state.dart';
import 'deck_catalog.dart';
import 'interface_locale.dart';
import 'language_skills.dart';

extension CourseExplaining on AppState {
  /// The app's own language, as its screens show it.
  String get appLanguageCode => interfaceLocale(
    settings.appLocale,
    PlatformDispatcher.instance.locales,
  ).languageCode;

  /// How well the learner reads [code] ([ReadLevel]), or null when they were
  /// never asked: English is known, a language they speak or a script they
  /// read is known well, and a script they said they do not read is not yet.
  int? readLevelOf(String code) {
    if (code == englishCode) return ReadLevel.well;
    final read = settings.scriptsRead[code];
    if (read == false) return ReadLevel.notYet;
    final known =
        read == true ||
        settings.spokenLanguages.contains(code) ||
        knownScriptsOf(code).isNotEmpty;
    return known ? ReadLevel.well : null;
  }

  /// The languages [language]'s decks on the phone are explained in, in the
  /// order the decks first name them.
  List<String> nativesOnPhone(String language) => <String>[
    for (final course in summaryOf(language)?.courses ?? const <SummaryCourse>[])
      course.native,
  ];

  /// The languages [language]'s course is made in, each with how many of its
  /// written units it has a deck of where that is counted: those the deck
  /// index says, and those only the decks on the phone name, such as a deck
  /// the learner added. Without an index, those of the phone.
  List<NativeOption> madeIn(String language) {
    final onPhone = <String, NativeOption>{
      for (final course in summaryOf(language)?.courses ?? const <SummaryCourse>[])
        course.native: (
          native: course.nativeLanguage,
          covered: course.hasPath ? course.coveredUnits : null,
          total: course.hasPath ? course.writtenUnits : null,
        ),
    };
    final index = deckDownloads?.index?.language(language);
    if (index == null) return onPhone.values.toList();
    final counted = index.units.isNotEmpty;
    return <NativeOption>[
      for (final native in index.natives)
        (
          native: onPhone[native.code]?.native ?? _nativeInfo(native),
          covered: counted
              ? index.unitsIn(native.code)
              : onPhone[native.code]?.covered,
          total: counted ? index.writtenUnits : onPhone[native.code]?.total,
        ),
      for (final option in onPhone.values)
        if (!index.natives.any((n) => n.code == option.native.code)) option,
    ];
  }

  LanguageInfo _nativeInfo(IndexNative native) =>
      languages.where((l) => l.code == native.code).firstOrNull ??
      LanguageInfo(code: native.code, iso639_3: native.code, name: native.name);

  /// The language that explains [language]'s course by the rule, of
  /// [offered]; null when none of them can.
  String? explainByRule(String language, Iterable<String> offered) =>
      explainingLanguage(
        course: language,
        offered: offered,
        app: appLanguageCode,
        readLevel: readLevelOf,
        chosen: settings.courseNative(language),
        usual: settings.explainingLanguage,
        order: settings.spokenLanguages,
      );

  /// The languages [language]'s course, explained in [native], takes its
  /// decks from, one deck at a time, best first.
  List<String> courseChain(String language, String native) =>
      derived<List<String>>(('courseChain', language, native), () {
        final covered = <String, int>{
          for (final option in madeIn(language))
            option.native.code: option.covered ?? 0,
        };
        return explainingChain(
          course: language,
          use: native,
          fallback: fallbackLanguage(
            course: language,
            use: native,
            offered: covered.keys,
            app: appLanguageCode,
            readLevel: readLevelOf,
            units: (code) => covered[code] ?? 0,
            order: settings.spokenLanguages,
          ),
        );
      });

  /// The languages [language]'s course takes its decks from, in one string:
  /// what a value worked out from the course is kept against. Null when no
  /// deck teaches it.
  String? courseKeyOf(String language) {
    final native = courseNative(language);
    return native == null ? null : courseChain(language, native).join(',');
  }

  /// [entries], decks of [language], those explained as its course is first,
  /// language by language ([courseChain]), the rest after, each group in the
  /// order it had. What a card written in two languages is taken from.
  List<DeckEntry> inCourseOrder(String language, List<DeckEntry> entries) {
    final native = courseNative(language);
    if (native == null) return entries;
    final chain = courseChain(language, native);
    return <DeckEntry>[
      for (final code in chain)
        for (final entry in entries)
          if (entry.deck.native.code == code) entry,
      for (final entry in entries)
        if (!chain.contains(entry.deck.native.code)) entry,
    ];
  }

  /// What a download of [language] carries beside the languages the learner
  /// speaks: their choice for it, what it is shown in, and what fills in for
  /// a unit not written in that. Nothing before either is recorded.
  Iterable<String> downloadNatives(String language) {
    final chosen = settings.courseNative(language);
    final use = settings.courseUse(language) ?? chosen;
    if (use == null) return const <String>[];
    return <String>{?chosen, ...courseChain(language, use)};
  }

  /// Records what each course the learner takes is shown in, where nothing is
  /// recorded yet: the rule decides for a course newly added, and after it
  /// nothing but the learner's own change moves it. Left to the migration
  /// until that has run.
  void settleCourses() {
    if (settings.languageModel.isEmpty) return;
    final learning = learningCodes;
    final codes = learning.isNotEmpty
        ? learning
        : <String>{for (final l in languages) l.code};
    for (final code in codes) {
      if (settings.courseUse(code) != null) continue;
      try {
        final offered = <String>[for (final o in madeIn(code)) o.native.code];
        final use = explainByRule(code, offered);
        if (use != null) {
          settings.setCourseUse(code, use, offered: offered);
        }
      } on Object catch (e) {
        log.warning('Explaining language: could not settle $code: $e');
      }
    }
  }
}
