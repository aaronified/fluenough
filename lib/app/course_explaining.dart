/// Which language explains each course the learner takes (ADR-0064,
/// wiki/Plan-Language-Selection.md): the rule of
/// `core/languages/explaining.dart` over what the decks are made in.
library;

import 'dart:ui' show PlatformDispatcher;

import '../core/decks/deck_index.dart';
import '../core/decks/language_summary.dart' show SummaryCourse;
import '../core/languages/explaining.dart';
import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/models/deck.dart';
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'deck_catalog.dart';
import 'deck_downloads.dart';
import 'interface_locale.dart';
import 'language_skills.dart';

extension CourseExplaining on AppState {
  /// The app's own language, as its screens show it.
  String get appLanguageCode => interfaceLocale(
    settings.appLocale,
    PlatformDispatcher.instance.locales,
  ).languageCode;

  /// How well the learner reads [code] ([ReadLevel]), or null when they were
  /// never asked: the Read level of its first script where one is kept. Else
  /// the app's language is known, and English where it is assumed
  /// ([assumedSkills]); a language they speak or a script they read is known
  /// well, and a script they said they do not read is not yet. One barely
  /// understood ([_understood]) reads as not yet.
  int? readLevelOf(String code) {
    final read = _readLevel(code);
    return read == null || _understood(code) ? read : ReadLevel.notYet;
  }

  /// False for a language only known whose Understand was said to be less
  /// than "A little": however well it is read, it cannot explain lessons.
  bool _understood(String code) {
    if (code == appLanguageCode || learningCodes.contains(code)) return true;
    final said = settings.languageLevelsOf(code)?[_hear];
    return said == null || said >= SkillLevel.little;
  }

  static const String _hear = 'hear';

  int? _readLevel(String code) {
    final kept = _keptReadLevel(code);
    if (kept != null) return kept;
    if (assumedSkills(code, appLanguageCode) != null) {
      // An empty entry is one taken out of the languages known.
      return settings.languageSkillsOf(code)?.isEmpty ?? false
          ? null
          : ReadLevel.well;
    }
    final read = settings.scriptsRead[code];
    if (read == false) return ReadLevel.notYet;
    final known =
        read == true ||
        settings.spokenLanguages.contains(code) ||
        knownScriptsOf(code).isNotEmpty;
    return known ? ReadLevel.well : null;
  }

  int? _keptReadLevel(String code) {
    final levels = settings.languageLevelsOf(code);
    if (levels == null) return null;
    final own = levels[SkillKey(SkillKind.read, ownScriptOf(code) ?? '').id];
    if (own != null) return own;
    for (final MapEntry(:key, :value) in levels.entries) {
      if (SkillKey.parse(key)?.kind == SkillKind.read) return value;
    }
    return null;
  }

  /// The languages [language]'s decks on the phone are explained in, in the
  /// order the decks first name them.
  List<String> nativesOnPhone(String language) => <String>[
    for (final course
        in summaryOf(language)?.courses ?? const <SummaryCourse>[])
      course.native,
  ];

  /// The languages [language]'s course is made in, each with how many of its
  /// written units it has a deck of where that is counted: those the deck
  /// index says, and those only the decks on the phone name, such as a deck
  /// the learner added. Without an index, those of the phone.
  List<NativeOption> madeIn(String language) {
    final onPhone = <String, NativeOption>{
      for (final course
          in summaryOf(language)?.courses ?? const <SummaryCourse>[])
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
      // The index is part of the key: one read again may offer other languages.
      derived<List<String>>(
        ('courseChain', language, native, deckDownloads?.index),
        () {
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
        },
      );

  /// The languages a download of [language] takes its decks from, best
  /// first: what its course is shown in, or would be by the rule; empty
  /// where no deck teaches it.
  List<String> downloadChain(String language) {
    final use =
        settings.courseUse(language) ??
        explainByRule(language, <String>[
          for (final option in madeIn(language)) option.native.code,
        ]);
    return use == null ? const <String>[] : courseChain(language, use);
  }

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

  /// What [language]'s course is downloaded for
  /// (wiki/Plan-Language-Selection.md, Downloads): what it is shown through,
  /// what it waits for, and every layer of the courses ticked for review.
  /// Before it is shown in anything, the learner's choice and what fills in
  /// for that, beside the languages they speak.
  CourseWants courseWantsOf(String language) {
    final use = settings.courseUse(language);
    final next = settings.courseNext(language);
    final chosen = settings.courseNative(language);
    return (
      shown: use == null ? const <String>[] : courseChain(language, use),
      next: next == null ? const <String>[] : courseChain(language, next),
      also: <String>{
        ..._reviewNatives(language),
        if (use == null && chosen != null) ...courseChain(language, chosen),
      },
    );
  }

  /// The languages of [language]'s courses the reviewer ticked, or that
  /// their reviewer key unlocks.
  Set<String> _reviewNatives(String language) {
    final ticked = settings.reviewPairs;
    final pasted = settings.reviewerKey?.isNotEmpty ?? false;
    // A choice from before pairs is a whole language.
    final whole =
        ticked == null &&
        (settings.reviewLanguages?.contains(language) ?? false);
    final natives = <String>{
      for (final key in ticked ?? const <String>{})
        if (ReviewPair.parse(key) case final pair? when pair.target == language)
          pair.native,
    };
    if (!whole && !pasted) return natives;
    // Until the keys are read a pasted one says nothing, so every course of
    // the language is kept.
    final key = pasted && reviewing.keysEnabled ? reviewing.key : null;
    final all = whole || (pasted && !reviewing.keysEnabled);
    return <String>{
      ...natives,
      for (final option in madeIn(language))
        if (all ||
            (key?.unlocks(ReviewPair(language, option.native.code)) ?? false))
          option.native.code,
    };
  }

  /// Records what each course the learner takes is shown in, where nothing is
  /// recorded yet: the rule decides for a course newly added, and after it
  /// nothing but the learner's own change moves it. Left to the migration
  /// until that has run.
  void settleCourses() {
    if (settings.languageModel.isEmpty) return;
    _noteAppLanguage();
    for (final code in learningCodes) {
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

  /// Keeps what the "Move lessons too?" card is worked out from. A change of
  /// the app's language, by the learner or the phone, moves nothing: where no
  /// usual language was set, the one before it becomes it, and the card asks.
  void _noteAppLanguage() {
    if (learningCodes.isEmpty) return;
    final app = appLanguageCode;
    final asked = settings.explainingAppAsked;
    if (asked.isEmpty) {
      settings.explainingAppAsked = app;
    } else if (asked != app && settings.explainingLanguage.isEmpty) {
      settings.explainingLanguage = asked;
    }
  }

  /// The app's language, while it has not been asked about, lessons are not
  /// usually explained in it, and moving them would move a course: one with no
  /// choice of its own, made in that language and shown in another.
  String? get appLanguageAsk {
    final app = appLanguageCode;
    final asked = settings.explainingAppAsked;
    if (asked.isEmpty || asked == app || app == usualExplaining) return null;
    final moves = learningCodes.any(
      (course) =>
          course != app &&
          settings.courseNative(course) == null &&
          settings.courseUse(course) != app &&
          madeIn(course).any((o) => o.native.code == app),
    );
    return moves ? app : null;
  }

  /// Answers the card of [appLanguageAsk]: with [move], lessons are explained
  /// in the app's language too.
  void answerAppLanguage({required bool move}) {
    final app = appLanguageCode;
    if (move) {
      chooseUsualExplaining(app);
    } else {
      settings.explainingAppAsked = app;
    }
  }

  /// The language newly made for courses learned that the learner reads and
  /// their lessons are not in, with those courses: the usual language first,
  /// then the app's, then those of the learner's order. A course with its own
  /// choice stays as chosen, so it is not listed. Null when there is none.
  NewlyMade? get newlyMade {
    final courses = <String, List<String>>{};
    for (final course in learningCodes) {
      final use = settings.courseUse(course);
      if (use == null || settings.courseNative(course) != null) continue;
      final seen = settings.useOffered(course);
      final next = settings.courseNext(course);
      for (final option in madeIn(course)) {
        final code = option.native.code;
        if (code == course || code == use || code == next) continue;
        if (seen.contains(code) || !_reads(code)) continue;
        (courses[code] ??= <String>[]).add(course);
      }
    }
    if (courses.isEmpty) return null;
    final order = <String>[
      usualExplaining,
      appLanguageCode,
      ...settings.spokenLanguages,
      ...courses.keys,
    ];
    final to = order.firstWhere(courses.containsKey);
    // The card names one language the courses are still in: those in another
    // are asked about after it.
    final from = settings.courseUse(courses[to]!.first)!;
    return NewlyMade(
      to: to,
      from: from,
      courses: <String>[
        for (final course in courses[to]!)
          if (settings.courseUse(course) == from) course,
      ],
    );
  }

  bool _reads(String code) =>
      code == usualExplaining ||
      code == appLanguageCode ||
      (readLevelOf(code) ?? ReadLevel.notYet) >= ReadLevel.getBy;

  /// Keeps the courses of [made] as they are: the card does not ask again, nor
  /// does the app language's card about the same language.
  void keepNewlyMade(NewlyMade made) {
    for (final course in made.courses) {
      settings.setCourseOffered(course, <String>[made.to]);
    }
    if (appLanguageAsk == made.to) answerAppLanguage(move: false);
  }

  /// Why [language]'s course is explained in [use].
  ExplainWhy whyExplained(String language, String use) => explainWhy(
    course: language,
    use: use,
    chosen: settings.courseNative(language),
    usual: usualExplaining,
    madeInUsual: madeIn(language).any((o) => o.native.code == usualExplaining),
    readLevel: readLevelOf(use),
  );

  /// The language courses are explained in unless they have their own: the
  /// learner's, else the app's.
  String get usualExplaining => settings.explainingLanguage.isEmpty
      ? appLanguageCode
      : settings.explainingLanguage;

  /// The languages the courses learned could be explained in, and how many of
  /// them each is made for.
  Map<String, int> explainingCounts() {
    final counts = <String, int>{};
    for (final course in learningCodes) {
      for (final option in madeIn(course)) {
        if (option.native.code == course) continue;
        counts[option.native.code] = (counts[option.native.code] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Makes [code] the usual language: the courses with no choice of their own
  /// follow it where they are made in it.
  void chooseUsualExplaining(String code) {
    settings.explainingLanguage = code;
    // A choice of usual language answers the app language's card.
    settings.explainingAppAsked = appLanguageCode;
    for (final course in learningCodes) {
      if (settings.courseNative(course) != null) continue;
      _followRule(course);
    }
  }

  /// Gives [course] back to the usual language and the rule, without a choice
  /// of its own.
  void followUsualExplaining(String course) {
    settings.removeCourseNative(course);
    _followRule(course);
  }

  void _followRule(String course) {
    final offered = <String>[for (final o in madeIn(course)) o.native.code];
    final use = explainByRule(course, offered);
    if (use == null) return;
    // A change still waiting for its download gives way to the latest choice,
    // also where that is the language the course is shown in.
    if (use != settings.courseUse(course) ||
        settings.courseNext(course) != null) {
      showCourseIn(course, use, offered: offered);
    } else {
      settings.setCourseOffered(course, offered);
    }
  }

  /// What reading [language] at [read] "Read", or taking it out of the
  /// languages known (null), would mean for the courses it explains: null
  /// when the learner need not be asked. Asked only where the level falls,
  /// below "I get by", for a language that is not the app's and explains a
  /// course: the usual one, or a course's own or current one. A course that
  /// waits for a language counts as in that one, so that Move takes back the
  /// wait.
  ExplainingMove? explainingMoveFor(String language, int? read) {
    final learning = learningCodes;
    final usual = usualExplaining;
    String? heading(String course) =>
        settings.courseNext(course) ?? settings.courseUse(course);
    final explains =
        usual == language ||
        learning.any(
          (c) => settings.courseNative(c) == language || heading(c) == language,
        );
    if (!explains || language == appLanguageCode) return null;
    if (read != null) {
      if (read >= ReadLevel.getBy) return null;
      final now = readLevelOf(language);
      if (now != null && read >= now) return null;
    }
    int? levelThen(String code) =>
        code == language ? read ?? ReadLevel.notYet : readLevelOf(code);

    var to = usual;
    if (usual == language) {
      final counts = explainingCounts()..remove(language);
      if (counts.containsKey(appLanguageCode)) {
        to = appLanguageCode;
      } else {
        to = englishCode;
        var best = 0;
        for (final code in counts.keys) {
          final level = levelThen(code) ?? ReadLevel.notYet;
          if (level >= ReadLevel.little && level > best) {
            best = level;
            to = code;
          }
        }
      }
      if (to == language) return null;
    }

    final moved = <String, String>{};
    final stay = <String>[];
    for (final course in learning) {
      final use = heading(course);
      final own = settings.courseNative(course);
      if (use != language && own != language) continue;
      final next = explainingLanguage(
        course: course,
        offered: <String>[for (final o in madeIn(course)) o.native.code],
        app: appLanguageCode,
        readLevel: levelThen,
        chosen: own == language ? null : own,
        usual: usual == language ? to : usual,
        order: settings.spokenLanguages,
      );
      if (next == null || next == language) {
        if (use == language) stay.add(course);
      } else if (next != use) {
        moved[course] = next;
      }
    }
    if (moved.isEmpty && usual != language) return null;
    return ExplainingMove(
      from: language,
      to: to,
      moved: moved,
      stay: stay,
      usual: usual == language,
    );
  }

  /// Moves the lessons as [move] says.
  void applyExplainingMove(ExplainingMove move) {
    if (move.usual) settings.explainingLanguage = move.to;
    for (final course in learningCodes) {
      if (settings.courseNative(course) == move.from) {
        settings.removeCourseNative(course);
      }
    }
    for (final MapEntry(key: course, value: native) in move.moved.entries) {
      showCourseIn(
        course,
        native,
        offered: <String>[for (final o in madeIn(course)) o.native.code],
      );
    }
  }
}

/// Why [course] is explained in [use]: [chosen] is the learner's own choice
/// for it, [usual] the language every course is explained in unless it has
/// its own, and [readLevel] how well [use] is read.
ExplainWhy explainWhy({
  required String course,
  required String use,
  required String? chosen,
  required String usual,
  required bool madeInUsual,
  required int? readLevel,
}) {
  if (chosen == use) return ExplainWhy.ownChoice;
  if (usual == course) return ExplainWhy.self;
  if (use == usual || madeInUsual) return ExplainWhy.usual;
  if (use == englishCode && readLevel != null && readLevel < ReadLevel.little) {
    return ExplainWhy.noEnglish;
  }
  if (readLevel == null) return ExplainWhy.notSaid;
  return readLevel == ReadLevel.little ? ExplainWhy.little : ExplainWhy.notMade;
}

/// Why a course is explained in the language it is.
enum ExplainWhy {
  /// The learner chose it for this course.
  ownChoice,

  /// It is the usual language, or what a course not made in that was in
  /// already.
  usual,

  /// The course is not made in the usual language.
  notMade,

  /// The same, and the language it is in is read a little.
  little,

  /// In English, which the learner said they do not read.
  noEnglish,

  /// In a language never asked about.
  notSaid,

  /// The usual language is the course's own.
  self,
}

/// What moving the lessons out of [from] does.
class ExplainingMove {
  const ExplainingMove({
    required this.from,
    required this.to,
    required this.moved,
    required this.stay,
    required this.usual,
  });

  final String from;

  /// The language the lessons move to.
  final String to;

  /// The courses that change, each with its new language.
  final Map<String, String> moved;

  /// The courses that stay in [from], made in no other.
  final List<String> stay;

  /// Whether [from] is the usual language, which becomes [to].
  final bool usual;
}

/// A language newly made for courses the learner takes
/// ([CourseExplaining.newlyMade]).
class NewlyMade {
  const NewlyMade({
    required this.to,
    required this.from,
    required this.courses,
  });

  /// The language newly made.
  final String to;

  /// The language [courses] are explained in now.
  final String from;

  /// The courses newly made in [to] and explained in [from].
  final List<String> courses;
}
