import '../../app/letter_cards.dart';
import '../../app/app_state.dart';
import '../../app/unlocks.dart';
import '../../app/deck_catalog.dart';
import '../../app/course_download.dart';
import '../../l10n/app_localizations.dart';
import '../downloads/course_download_note.dart';
import '../../core/data/course_path.dart' show Milestone, PlanUnit;
import '../../core/achievements/known_history.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/models/reading.dart' show QuestionCard;
import '../../core/models/review_event.dart';
import '../../core/private/private_ids.dart';
import '../../core/progress/unlocks.dart' show isSentenceCard;
import 'word_mastery.dart';

/// What the Decks tab and a unit's screen read out of a course's path, kept
/// apart from the widgets so that it can be tested without pumping
/// anything (the owner's design).
///
/// The path is read only through `AppState`'s course and unit API
/// (`courseUnits`, `coursePathOf`, `isFinished`, `scriptLearned`), so that a
/// change to how paths are written reaches this file through it.

/// The CEFR levels a course's path is marked with, A1 to B1, the level a
/// whole course reaches (`language-paths.md`, "Target level").
enum CefrLevel {
  a1('A1'),
  a2('A2'),
  b1('B1');

  const CefrLevel(this.label);

  /// How the level is written: an international code, the same in every
  /// language, like a language code.
  final String label;
}

/// A unit a course's B1 plan names but that is not written yet: shown on the
/// path as coming, and never opened. Its level is the one its path marks
/// it in; null on a path that marks none, which shows it after the units.
typedef ComingUnit = ({
  String title,
  CefrLevel? level,

  /// Its planned size in words, if the plan gives one.
  int? words,
});

/// What a course's B1 plan says beyond its written units: where each level
/// ends, and the units still to be written (`b1-plans.md`). [coursePlanOf]
/// reads it from the course's path; tests and the debug gallery pass a
/// plan of their own.
class CoursePlan {
  const CoursePlan({
    this.levelEnds = const <CefrLevel, String>{},
    this.coming = const <ComingUnit>[],
    this.comingDecks = const <ComingUnit, List<String>>{},
  });

  /// No levels marked and nothing coming.
  static const CoursePlan none = CoursePlan();

  /// For each level marked, a deck in the unit that ends it.
  final Map<CefrLevel, String> levelEnds;

  /// The units still being written, in order.
  final List<ComingUnit> coming;

  /// The decks, by core id, that the path lists for a unit of [coming]: it
  /// may be written, and only not downloaded yet (#2441).
  final Map<ComingUnit, List<String>> comingDecks;

  bool get isEmpty => levelEnds.isEmpty && coming.isEmpty;
}

/// The plan of [language]'s course, from its path (ADR-0036): where each
/// level its path marks ends (`milestone:`), at the last unit of that level
/// the course teaches, and each unit "Coming": planned and not written
/// yet, or written but with no deck in any of the course's languages yet.
/// [CoursePlan.none] for a course without a path, or one whose path plans
/// nothing.
CoursePlan coursePlanOf(AppState state, String language) {
  final units = state.courseUnits(language);
  if (units.isEmpty) return CoursePlan.none;
  final path = state.coursePathOf(language);
  if (path == null) return CoursePlan.none;
  final plan = path.plan;
  final whole = state.languagePathOf(language)?.plan;
  final taught = <String>{
    for (final unit in units)
      for (final entry in unit) entry.id,
  };

  // Where each marked level ends, by its index in [plan].
  final marks = <(int, CefrLevel)>[
    for (final (i, unit) in plan.indexed)
      if (unit.milestone case final m?) (i, _levelOf(m)),
  ];
  CefrLevel? levelAt(int index) {
    for (final (end, level) in marks) {
      if (index <= end) return level;
    }
    // After the last mark, the level after it, if there is one.
    if (marks.isEmpty) return null;
    final last = marks.last.$2.index + 1;
    return last < CefrLevel.values.length ? CefrLevel.values[last] : null;
  }

  final levelEnds = <CefrLevel, String>{};
  var start = 0;
  for (final (end, level) in marks) {
    for (var i = end; i >= start; i--) {
      final deck = plan[i].decks.where(taught.contains).firstOrNull;
      if (!plan[i].isComing && deck != null) {
        levelEnds[level] = deck;
        break;
      }
    }
    start = end + 1;
  }

  final coming = <ComingUnit>[];
  final comingDecks = <ComingUnit, List<String>>{};
  for (final (i, unit) in plan.indexed) {
    if (!unit.isComing) continue;
    final written = whole != null && i < whole.length ? whole[i] : null;
    final next = (
      title: _comingTitle(state, unit, written, language),
      level: levelAt(i),
      words: unit.words,
    );
    coming.add(next);
    if (written != null && written.decks.isNotEmpty) {
      comingDecks[next] = written.decks;
    }
  }
  return CoursePlan(
    levelEnds: levelEnds,
    coming: coming,
    comingDecks: comingDecks,
  );
}

/// The units of [plan]'s coming ones that are written and whose decks are
/// still to download, for [language] taught from [native] (#2441). Read
/// live, as a download goes on without the path changing.
Set<ComingUnit> unitsToDownload(
  AppState state,
  CoursePlan plan,
  String language,
  String native,
) {
  if (plan.comingDecks.isEmpty) return const <ComingUnit>{};
  final decks = state.decksToDownload(language, native);
  if (decks.isEmpty) return const <ComingUnit>{};
  return <ComingUnit>{
    for (final MapEntry(key: unit, value: ids) in plan.comingDecks.entries)
      if (ids.any(decks.contains)) unit,
  };
}

/// A unit not to be opened yet, said in a line: still to download, or
/// coming, with its planned size.
String comingUnitText(
  AppLocalizations l10n,
  AppState state,
  ComingUnit unit, {
  required String language,
  required bool toDownload,
}) {
  if (toDownload) {
    return deckToDownloadText(l10n, state.courseDownloadOf(language));
  }
  final words = unit.words ?? 0;
  return words == 0 ? l10n.pathComing : l10n.pathComingWords(words);
}

CefrLevel _levelOf(Milestone milestone) => switch (milestone) {
  Milestone.a1 => CefrLevel.a1,
  Milestone.a2 => CefrLevel.a2,
  Milestone.b1 => CefrLevel.b1,
};

/// A coming unit's name. A planned unit's is its theme's, or for a grammar
/// unit its planned id read as words. A written unit with no deck in any of
/// the course's languages yet takes its theme's name, or its first deck's
/// name, from another course's deck for it, from English first; else its
/// first core id read as words. The decks' data, as a theme's name is, not
/// interface text.
String _comingTitle(
  AppState state,
  PlanUnit unit,
  PlanUnit? written,
  String language,
) {
  String bare(String id) =>
      id.startsWith('$language-') ? id.substring(language.length + 1) : id;
  if (unit.planned case final planned?) {
    if (planned.theme case final theme?) return _themeName(state, theme);
    return _words(bare(planned.id));
  }
  final cores = written?.decks ?? const <String>[];
  for (final core in cores) {
    final others =
        <DeckEntry>[
          for (final entry in state.decksOf(language))
            if (entry.id == '$language-${entry.deck.native.code}-${bare(core)}')
              entry,
        ]..sort(
          (a, b) =>
              (a.deck.native.code == 'en' ? 0 : 1) -
              (b.deck.native.code == 'en' ? 0 : 1),
        );
    for (final entry in others) {
      if (entry.deck.theme case final theme?) return _themeName(state, theme);
    }
    if (others.firstOrNull case final entry?) return entry.deck.name;
  }
  return cores.isEmpty ? '' : _words(bare(cores.first));
}

String _themeName(AppState state, String theme) {
  for (final known in state.themes) {
    if (known.id == theme) return known.name;
  }
  return _words(theme);
}

/// An id read as words: `events-and-news` is "Events and news".
String _words(String id) {
  final text = id.replaceAll('-', ' ').trim();
  if (text.isEmpty) return id;
  return text[0].toUpperCase() + text.substring(1);
}

/// Where a unit stands for the learner.
enum UnitStatus {
  /// Every deck in it that can be learned finished or placed.
  done,

  /// The first unit not done: where the learner is.
  upNext,

  /// After the unit up next, with something of it learnt (#2399).
  inProgress,

  /// After the unit up next, with nothing of it learnt.
  ahead,

  /// Switched off in the language's settings, as culture is: neither done
  /// nor to do (#2398).
  off,

  /// Nothing in it can be drilled, only read: neither done nor to do.
  viewOnly;

  /// Whether the course's counts of units take it.
  bool get counts => this != off && this != viewOnly;

  /// Whether it is still to be finished.
  bool get isToDo => counts && this != done;
}

/// Whether [card] is a sentence or a phrase rather than a single word: a
/// phrase, or anything put in order to produce it (ADR-0024).
bool isSentence(Card card) => isSentenceCard(card);

/// Where a sentence no lesson has taught yet stands (#2401): still waiting for
/// its words and rules, or open to be learned.
enum UntaughtSentence { locked, open }

/// [card] as an [UntaughtSentence], or null for a word, or a sentence taught.
UntaughtSentence? untaughtSentence(AppState state, Card card) {
  if (!isSentence(card) || state.isTaught(card)) return null;
  final language = state.deckOf(card)?.language.code;
  return language == null || state.unlocksFor(language).isOffered(card)
      ? UntaughtSentence.open
      : UntaughtSentence.locked;
}

/// What a unit teaches, as its screen lists it.
class UnitContent {
  UnitContent(this.decks) {
    final seen = <String>{};
    for (final entry in decks) {
      // A grammar deck's table, or a rules deck's (ADR-0036): its cells
      // are forms of words taught elsewhere, not words of their own.
      if (entry.deck.pattern != null || entry.deck.kind == DeckKind.rules) {
        rules.add(entry);
        continue;
      }
      if (entry.deck.kind == DeckKind.reading) {
        passages += entry.deck.passages.length;
        continue;
      }
      for (final card in entry.cards) {
        if (card is QuestionCard || card.practiceOnly) continue;
        if (!seen.add(card.id)) continue;
        (isSentence(card) ? sentences : words).add(card);
        if (card.phrasebook) phrasebook.add(card);
      }
    }
  }

  final List<DeckEntry> decks;

  /// The unit's single words, each once, in order. A script unit's are its
  /// letters.
  final List<Card> words = <Card>[];

  /// Its sentences and phrases, each once, in order.
  final List<Card> sentences = <Card>[];

  /// Its phrasebook chunks, each once, in order: taught whole and never held
  /// back. They are also in [words] or [sentences], by their size.
  final List<Card> phrasebook = <Card>[];

  /// Its rules: the grammar and rules decks, each one table (ADR-0010,
  /// ADR-0036).
  final List<DeckEntry> rules = <DeckEntry>[];

  /// How many reading passages it has.
  int passages = 0;

  /// Whether the unit teaches a script: every deck in it is a script deck.
  bool get isScript =>
      decks.every((e) => e.isScript) ||
      // A deck of letters need not say that it is a script's (#2480).
      (words.isNotEmpty && words.every((card) => card.pos == 'letter'));

  /// Whether what it teaches of a script is Chinese characters, which are not
  /// called letters (#2480).
  bool get isCharacters => words.isNotEmpty && words.every(isHanCharacter);

  /// Every card the unit drills, each once.
  Iterable<String> get cardIds => <String>{
    for (final entry in decks)
      for (final card in entry.cards) card.id,
  };
}

/// How much of a unit is learnt: the one count its tile on the path and its
/// page both show (#2400). Every card of the unit's decks is in it, the
/// phrasebook too. A card is learnt once it has been taught, or placed; how
/// well it is remembered since is its chip's to say. A rule counts once it
/// is known.
typedef UnitCounts = ({
  int words,
  int wordsLearnt,
  int sentences,
  int sentencesLearnt,
  int rules,
  int rulesKnown,
});

/// The [UnitCounts] of [content]. A rule of a rules deck counts by its own
/// answers, a grammar deck's table as one.
UnitCounts unitCounts(AppState state, UnitContent content) {
  final placed = <String>{
    for (final entry in content.decks)
      if (state.isPlaced(entry)) entry.id,
  };
  bool learnt(Card card) =>
      placed.contains(card.deckId) || state.isTaught(card);
  var rules = 0;
  var rulesKnown = 0;
  for (final entry in content.rules) {
    if (entry.deck.kind == DeckKind.rules && entry.deck.rules.isNotEmpty) {
      final gate = state.unlocksFor(entry.language.code);
      for (final rule in entry.deck.rules) {
        rules++;
        if (gate.isRuleKnown(rule.id)) rulesKnown++;
      }
    } else {
      rules++;
      final standing = state.recentAnswers.ofAll(entry.cards.map((c) => c.id));
      if (standing.level == MasteryLevel.known) rulesKnown++;
    }
  }
  return (
    words: content.words.length,
    wordsLearnt: content.words.where(learnt).length,
    sentences: content.sentences.length,
    sentencesLearnt: content.sentences.where(learnt).length,
    rules: rules,
    rulesKnown: rulesKnown,
  );
}

/// One unit's title: its theme deck's name, or else its first deck's.
String unitTitle(AppState state, List<DeckEntry> decks) {
  for (final entry in decks) {
    if (state.themeOf(entry) != null) return entry.deck.name;
  }
  return decks.first.deck.name;
}

/// One step down a course's path, as the Decks tab draws it.
sealed class PathStep {
  const PathStep();
}

/// A written unit: a node to open.
final class UnitStep extends PathStep {
  UnitStep({
    required this.number,
    required this.title,
    required this.content,
    required this.status,
    required this.due,
    required this.onPath,
    this.level,
    this.yourScript = false,
  });

  /// Its place in the course, from 1.
  final int number;
  final String title;
  final UnitContent content;
  final UnitStatus status;

  /// Reviews due now in its decks.
  final int due;

  /// Whether its path lists it. A deck the path leaves out follows the path
  /// as a unit of its own, and opens its deck's screen instead.
  final bool onPath;

  /// The level it belongs to, when the path marks levels.
  final CefrLevel? level;

  /// Whether it is the first unit of the one script the learner learns, in
  /// a language written in several: the path says so. False for a
  /// learner of every script, and for a language with one.
  final bool yourScript;

  List<DeckEntry> get decks => content.decks;
}

/// A unit a plan names that is not written yet.
final class ComingStep extends PathStep {
  const ComingStep(this.unit);

  final ComingUnit unit;
}

/// The start of a level: its can-do line and its size.
final class LevelStep extends PathStep {
  const LevelStep({
    required this.level,
    required this.units,
    required this.done,
    required this.words,
    required this.coming,
    required this.current,
  });

  final CefrLevel level;

  /// Its written units, and how many of them are done: only those that can
  /// be done ([UnitStatus.counts]).
  final int units;
  final int done;

  /// The words its written units teach, not counting a script unit's
  /// letters.
  final int words;

  /// Its units still being written.
  final int coming;

  /// Whether the learner is in it: it holds the unit up next.
  final bool current;
}

/// A level reached, or still to reach, at its end.
final class AchievementStep extends PathStep {
  const AchievementStep({
    required this.level,
    required this.unitsToGo,
    required this.coming,
    this.earnedAt,
  });

  final CefrLevel level;

  /// Its units not done yet, written or coming.
  final int unitsToGo;

  /// How many of those are still being written.
  final int coming;

  /// When the last of its units was finished, if it is reached and the log
  /// says when.
  final DateTime? earnedAt;

  bool get earned => unitsToGo == 0;
}

/// The kinds of milestone on a path (docs/plans/achievements.md, "Basic").
enum MilestoneKind {
  /// Some deck of the course finished.
  firstDeck,

  /// A number of the course's words known, as the achievements count them.
  words,

  /// The script units done.
  script,

  /// A number of the course's rules known.
  rules,

  /// A reading passage's questions answered.
  firstPassage,
}

/// The word counts a words milestone is set at: the design's, then the
/// achievements plan's larger ones.
const List<int> wordMilestones = <int>[50, 100, 250, 500, 1000, 2500];

/// The rule counts a rules milestone is set at: the design's 10, then more.
const List<int> ruleMilestones = <int>[10, 25, 50];

/// A milestone on the path, after the unit that reaches it.
final class MilestoneStep extends PathStep {
  const MilestoneStep({
    required this.kind,
    required this.earned,
    required this.toGo,
    this.count = 0,
    this.earnedAt,
  });

  final MilestoneKind kind;

  /// For [MilestoneKind.words] and [MilestoneKind.rules], how many.
  final int count;

  final bool earned;

  /// When it was earned, if the log says.
  final DateTime? earnedAt;

  /// What is left: words for [MilestoneKind.words], rules for
  /// [MilestoneKind.rules], script units for [MilestoneKind.script]; 0 once
  /// earned, and for the first deck and the first passage.
  final int toGo;
}

/// The decks of one script the learner does not learn, which the path
/// leaves out: they show under the script's name, not under "Other decks".
final class SkippedScript {
  const SkippedScript({required this.script, required this.decks});

  /// The script, as deck files name it (`devanagari`).
  final String script;

  final List<DeckEntry> decks;

  /// The cards in all of [decks].
  int get cards => decks.fold(0, (sum, e) => sum + e.cards.length);
}

/// A course's path, with what the learner has done of it.
class CourseView {
  CourseView({
    required this.language,
    required this.native,
    required this.steps,
    required this.otherDecks,
    required this.plan,
    this.skippedScripts = const <SkippedScript>[],
  });

  final LanguageInfo language;

  /// The language it is taught from.
  final LanguageInfo native;

  final List<PathStep> steps;

  /// The language's decks its course leaves out: those of other courses,
  /// and those that need an alphabet the learner skips. Each opens its own
  /// screen.
  final List<DeckEntry> otherDecks;

  /// The script decks of a script the learner skips, a script at a time, in
  /// the language's script order: they leave [otherDecks] for a section of
  /// their own. Empty unless the language is written in several
  /// scripts and the learner learns some but not all of them.
  final List<SkippedScript> skippedScripts;

  final CoursePlan plan;

  Iterable<UnitStep> get units => steps.whereType<UnitStep>();

  /// The units that can be done, and how many are (#2398).
  int get unitCount => units.where((u) => u.status.counts).length;
  int get doneCount => units.where((u) => u.status == UnitStatus.done).length;

  /// The unit the learner is on, or null when every unit is done.
  UnitStep? get upNext {
    for (final unit in units) {
      if (unit.status == UnitStatus.upNext) return unit;
    }
    return null;
  }

  /// The levels the path marks, in order.
  List<CefrLevel> get levels => <CefrLevel>[
    for (final step in steps)
      if (step is LevelStep) step.level,
  ];
}

/// [language]'s course as its path, for the Decks tab: its units in order,
/// each with its status; the milestones, after the unit that reaches each;
/// and, where [plan] marks levels, each level's start, its units still
/// being written and its achievement. Null if no deck teaches [language].
CourseView? courseView(
  AppState state,
  String language, {
  CoursePlan? plan,
  RecentAnswers? answers,
}) {
  // Kept for the data it reads, unless a plan or answers are given in its
  // place (tests and the gallery).
  if (plan != null || answers != null) {
    return _courseView(state, language, plan: plan, answers: answers);
  }
  return state.memoCourse<CourseView?>(
    language,
    () => _courseView(state, language),
  );
}

CourseView? _courseView(
  AppState state,
  String language, {
  CoursePlan? plan,
  RecentAnswers? answers,
}) {
  // Where a slow build's time goes, for the app log (the owner's device log:
  // 3.5 s to build the Decks tab).
  final watch = Stopwatch()..start();
  final dueWatch = Stopwatch();
  final phases = <String, int>{};
  var lapped = 0;
  void lap(String phase) {
    final now = watch.elapsedMilliseconds;
    phases[phase] = now - lapped;
    lapped = now;
  }

  final units = state.courseUnits(language);
  if (units.isEmpty) return null;
  final thePlan = plan ?? coursePlanOf(state, language);
  final recent = answers ?? state.recentAnswers;
  final first = units.first.first;
  final path = state.coursePathOf(language);

  // Each unit's level: the first level whose end is at or after it.
  final ends = <CefrLevel, int>{
    for (final MapEntry(key: level, value: deckId) in thePlan.levelEnds.entries)
      if (units.indexWhere((u) => u.any((e) => e.id == deckId)) case final i
          when i >= 0)
        level: i,
  };
  CefrLevel? levelOf(int index) {
    for (final level in CefrLevel.values) {
      final end = ends[level];
      if (end != null && index <= end) return level;
    }
    // After the last mark, units belong to the next level a coming unit
    // is planned for, if any.
    for (final level in CefrLevel.values) {
      if (ends[level] == null &&
          thePlan.coming.any((c) => c.level == level) &&
          (ends.isEmpty ||
              ends.keys.every((marked) => marked.index < level.index))) {
        return level;
      }
    }
    return null;
  }

  // A language written in several scripts that the learner learns in some
  // and not all: its skipped script decks get a section of their own, and
  // the first unit of the one script learned a "Your script" mark.
  final courseLanguage = first.language;
  final allScripts = <String>{
    state.primaryScript(language),
    ...courseLanguage.allScripts,
  };
  final learnedScripts = state.learnedScripts(courseLanguage);
  final partial =
      allScripts.length > 1 &&
      learnedScripts.isNotEmpty &&
      learnedScripts.length < allScripts.length;
  final yourScriptAt = !partial || learnedScripts.length != 1
      ? -1
      : units.indexWhere(
          (u) =>
              u.every(state.needsAlphabet) &&
              u.first.language.script == learnedScripts.single,
        );

  lap('plan');

  // Units, with their status.
  final unitSteps = <UnitStep>[];
  var foundNext = false;
  for (final (i, decks) in units.indexed) {
    // A deck switched off, or that nothing can be drilled in, is never
    // finished: it is left out, and a unit of such decks alone counts
    // neither as done nor as to do.
    final on = decks.where((e) => !state.isSwitchedOff(e)).toList();
    final drilled = on.where(state.canDrill).toList();
    final status = on.isEmpty
        ? UnitStatus.off
        : drilled.isEmpty
        ? UnitStatus.viewOnly
        : drilled.every(state.isFinished)
        ? UnitStatus.done
        : !foundNext
        ? UnitStatus.upNext
        : drilled.any((e) => state.isPlaced(e) || e.cards.any(state.isTaught))
        ? UnitStatus.inProgress
        : UnitStatus.ahead;
    if (status == UnitStatus.upNext) foundNext = true;
    dueWatch.start();
    final due = state.dueInDecks(decks);
    dueWatch.stop();
    unitSteps.add(
      UnitStep(
        number: i + 1,
        title: unitTitle(state, decks),
        content: UnitContent(decks),
        status: status,
        due: due,
        onPath: path?.unitOf(decks.first.id) != null,
        level: levelOf(i),
        yourScript: i == yourScriptAt,
      ),
    );
  }

  lap('units');
  // The reviews due are timed apart: they build the day's queue.
  phases['due'] = dueWatch.elapsedMilliseconds;
  phases['units'] = phases['units']! - phases['due']!;

  // Milestones, by the unit they follow.
  final after = <int, List<MilestoneStep>>{};
  void place(int unit, MilestoneStep step) =>
      (after[unit] ??= <MilestoneStep>[]).add(step);

  // Words placement credited were not learned here: no milestone counts them
  // (#2411).
  final learned = <String>{
    for (final entry in state.progress.states.entries)
      if (entry.value.repetitions > 0 &&
          recent.firstPassed(entry.key.cardId) != null)
        entry.key.cardId,
  };

  // The first deck finished, after the first unit.
  DateTime? firstFinished;
  var anyFinished = false;
  for (final unit in units) {
    for (final entry in unit) {
      if (state.isSwitchedOff(entry) ||
          !state.canDrill(entry) ||
          !state.isFinished(entry)) {
        continue;
      }
      final ids = entry.cards.map((c) => c.id).toList();
      if (state.isPlaced(entry)
          ? !ids.every(learned.contains)
          : !ids.any(learned.contains)) {
        continue;
      }
      anyFinished = true;
      final dates = ids.map(recent.firstPassed).nonNulls.toList();
      if (dates.isEmpty) continue;
      final at = dates.reduce((a, b) => a.isAfter(b) ? a : b);
      if (firstFinished == null || at.isBefore(firstFinished)) {
        firstFinished = at;
      }
    }
  }
  place(
    0,
    MilestoneStep(
      kind: MilestoneKind.firstDeck,
      earned: anyFinished,
      earnedAt: firstFinished,
      toGo: 0,
    ),
  );
  lap('finished');

  // The script, after its units: the first run of units that all need the
  // alphabet, as `AppState.scriptLearned` reads it.
  bool script(List<DeckEntry> unit) => unit.every(state.needsAlphabet);
  final scriptStart = units.indexWhere(script);
  if (scriptStart >= 0) {
    var end = scriptStart;
    while (end + 1 < units.length && script(units[end + 1])) {
      end++;
    }
    final run = unitSteps.sublist(scriptStart, end + 1);
    final toGo = run.where((u) => u.status.isToDo).length;
    final dates = <DateTime>[
      for (final unit in run)
        ...unit.content.cardIds.map(recent.firstPassed).nonNulls,
    ];
    place(
      end,
      MilestoneStep(
        kind: MilestoneKind.script,
        earned: toGo == 0 && state.scriptLearned(language),
        earnedAt: toGo == 0 && dates.isNotEmpty
            ? dates.reduce((a, b) => a.isAfter(b) ? a : b)
            : null,
        toGo: toGo,
      ),
    );
  }

  // Words known, after the unit whose words reach each count, by the
  // achievements' one rule (#2487): a word of the course (`countsAsWord`, so
  // no phrase, form or letter) that the learner has ever known, not one
  // placement credited.
  final words = <String>[];
  final counted = <String>{};
  final reachedAt = <int>[];
  for (final (i, unit) in unitSteps.indexed) {
    if (path != null && !unit.onPath) continue;
    for (final entry in unit.decks) {
      if (state.needsAlphabet(entry)) continue;
      for (final card in entry.cards) {
        if (countsAsWord(card, entry.deck.kind) && counted.add(card.id)) {
          words.add(card.id);
          reachedAt.add(i);
        }
      }
    }
  }
  final parameters = state.progress.parameters;
  final history = KnownHistory.of(<ReviewEvent>[
    for (final event in state.progress.log)
      if (languageOfId(event.cardId) == language) event,
  ], parametersOf: (event) => parameters.of(language, event.mode));
  final wordDates = words.map(history.cardKnownAt).nonNulls.toList()..sort();
  for (final count in wordMilestones) {
    if (count > words.length) break;
    final earned = wordDates.length >= count;
    place(
      reachedAt[count - 1],
      MilestoneStep(
        kind: MilestoneKind.words,
        count: count,
        earned: earned,
        earnedAt: earned ? wordDates[count - 1] : null,
        toGo: earned ? 0 : count - wordDates.length,
      ),
    );
  }

  // Rules known, after the unit whose rules reach each count. Known is
  // read from recent answers, so a rule forgotten counts again as to go.
  final rules = <({int unit, bool known})>[
    for (final (i, unit) in unitSteps.indexed)
      for (final rule in unit.content.rules)
        (
          unit: i,
          known:
              recent.ofAll(rule.cards.map((c) => c.id)).level ==
              MasteryLevel.known,
        ),
  ];
  final rulesKnown = rules.where((r) => r.known).length;
  for (final count in ruleMilestones) {
    if (count > rules.length) break;
    final earned = rulesKnown >= count;
    place(
      rules[count - 1].unit,
      MilestoneStep(
        kind: MilestoneKind.rules,
        count: count,
        earned: earned,
        toGo: earned ? 0 : count - rulesKnown,
      ),
    );
  }

  // The first passage read, after the first unit with one: earned when any
  // of the course's passages has a question answered.
  final firstReading = unitSteps.indexWhere((u) => u.content.passages > 0);
  if (firstReading >= 0) {
    DateTime? read;
    for (final unit in unitSteps) {
      for (final entry in unit.decks) {
        if (entry.deck.kind != DeckKind.reading) continue;
        for (final card in entry.cards) {
          final at = recent.firstAnswered(card.id);
          if (at != null && (read == null || at.isBefore(read))) read = at;
        }
      }
    }
    place(
      firstReading,
      MilestoneStep(
        kind: MilestoneKind.firstPassage,
        earned: read != null,
        earnedAt: read,
        toGo: 0,
      ),
    );
  }

  lap('milestones');

  // The steps, in order: each level's start, its units, each followed by
  // its milestones, then its units still being written and its
  // achievement.
  final steps = <PathStep>[];
  final upNextLevel = unitSteps
      .where((u) => u.status == UnitStatus.upNext)
      .firstOrNull
      ?.level;
  void startLevel(CefrLevel level) {
    final inLevel = unitSteps.where((u) => u.level == level);
    steps.add(
      LevelStep(
        level: level,
        units: inLevel.where((u) => u.status.counts).length,
        done: inLevel.where((u) => u.status == UnitStatus.done).length,
        words: inLevel
            .where((u) => !u.content.isScript)
            .fold(0, (sum, u) => sum + u.content.words.length),
        coming: thePlan.coming.where((c) => c.level == level).length,
        current: upNextLevel == level,
      ),
    );
  }

  void endLevel(CefrLevel level) {
    final coming = thePlan.coming.where((c) => c.level == level).toList();
    steps.addAll(coming.map(ComingStep.new));
    final inLevel = unitSteps.where((u) => u.level == level).toList();
    final toGo = inLevel.where((u) => u.status.isToDo).length + coming.length;
    DateTime? at;
    if (toGo == 0) {
      for (final unit in inLevel) {
        for (final id in unit.content.cardIds) {
          final passed = recent.firstPassed(id);
          if (passed != null && (at == null || passed.isAfter(at))) {
            at = passed;
          }
        }
      }
    }
    steps.add(
      AchievementStep(
        level: level,
        unitsToGo: toGo,
        coming: coming.length,
        earnedAt: at,
      ),
    );
  }

  CefrLevel? current;
  for (final (i, unit) in unitSteps.indexed) {
    if (unit.level != current) {
      if (current != null) endLevel(current);
      current = unit.level;
      if (current != null) startLevel(current);
    }
    steps.add(unit);
    steps.addAll(after[i] ?? const <MilestoneStep>[]);
  }
  if (current != null) endLevel(current);
  // Levels planned with no unit written yet.
  for (final level in CefrLevel.values) {
    if (unitSteps.any((u) => u.level == level)) continue;
    if (!thePlan.coming.any((c) => c.level == level)) continue;
    startLevel(level);
    endLevel(level);
  }
  // Units coming on a path that marks no level, after the rest.
  steps.addAll(
    thePlan.coming.where((c) => c.level == null).map(ComingStep.new),
  );

  final inCourse = <String>{
    for (final unit in units)
      for (final entry in unit) entry.id,
  };
  final left = <DeckEntry>[
    for (final entry in state.decksOf(language))
      if (entry.language.code == language && !inCourse.contains(entry.id))
        entry,
  ];
  // The course's own script decks of a script not learned: the decks its
  // units left out (`AppState.courseUnits`).
  final ownDecks = <String>{
    for (final entry in state.courseDecksOf(language)) entry.id,
  };
  bool skipped(DeckEntry e) =>
      partial &&
      ownDecks.contains(e.id) &&
      allScripts.contains(e.language.script) &&
      state.needsAlphabet(e) &&
      !state.learnsScriptOf(e.language);
  final view = CourseView(
    language: first.language,
    native: state.courseNativeInfo(language) ?? first.deck.native,
    steps: steps,
    otherDecks: <DeckEntry>[
      for (final entry in left)
        if (!skipped(entry)) entry,
    ],
    skippedScripts: <SkippedScript>[
      for (final script in allScripts)
        if (<DeckEntry>[
              for (final entry in left)
                if (skipped(entry) && entry.language.script == script) entry,
            ]
            case final decks when decks.isNotEmpty)
          SkippedScript(script: script, decks: decks),
    ],
    plan: thePlan,
  );
  lap('steps');
  if (watch.elapsed >= _slowPathBuild) {
    // [StartupMarks.record] never throws: a failure in it goes to the log.
    state.marks?.record(
      'path build',
      watch.elapsedMilliseconds,
      extra: <String, Object?>{
        'language': language,
        for (final MapEntry(:key, :value) in phases.entries) key: '${value}ms',
      },
    );
  }
  return view;
}

/// A path build at least this long names its phases in the app log.
const Duration _slowPathBuild = Duration(milliseconds: 100);

/// The unit holding [deckId] in its language's course, with its number and
/// level, or null if the course leaves the deck out.
({int number, List<DeckEntry> decks, CefrLevel? level})? unitOfDeck(
  AppState state,
  String deckId, {
  CoursePlan? plan,
}) {
  final entry = state.deckById(deckId);
  if (entry == null) return null;
  final language = entry.language.code;
  final units = state.courseUnits(language);
  final index = units.indexWhere((u) => u.any((e) => e.id == deckId));
  if (index < 0) return null;
  final thePlan = plan ?? coursePlanOf(state, language);
  CefrLevel? level;
  for (final candidate in CefrLevel.values) {
    final end = thePlan.levelEnds[candidate];
    if (end == null) continue;
    final at = units.indexWhere((u) => u.any((e) => e.id == end));
    if (at >= index) {
      level = candidate;
      break;
    }
  }
  return (number: index + 1, decks: units[index], level: level);
}

/// Whether [deckId] opens a unit's screen from the path: its path lists it.
/// A deck outside any path opens its own screen, as before.
bool opensUnit(AppState state, String deckId) {
  final entry = state.deckById(deckId);
  if (entry == null) return false;
  return state.coursePathOf(entry.language.code)?.unitOf(deckId) != null &&
      unitOfDeck(state, deckId) != null;
}
