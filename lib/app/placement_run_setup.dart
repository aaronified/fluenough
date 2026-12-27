import '../core/data/course_path.dart' show Milestone, PlanUnit;
import '../core/languages/language_skills.dart' show latinScript;
import '../core/models/card.dart';
import '../core/models/deck.dart' show LanguageInfo;
import '../core/models/drill_mode.dart';
import '../core/placement/admission.dart' show admissionKey;
import '../core/placement/assurance_readout.dart';
import '../core/placement/placed_outcome.dart';
import '../core/placement/joint_model.dart' show JointReadout;
import '../core/placement/assurance_model.dart' show PlacementLevels;
import '../core/placement/v3_result.dart';
import '../core/placement/v3_session.dart' show kScriptSkills;
import '../core/placement/placement_check.dart' show kOlderPlacementModel;
import '../core/placement/placement_data.dart';
import '../core/placement/placement_questions.dart';
import '../core/private/private_ids.dart' show coreIdOfDeck;
import '../core/scheduling/placement_withdrawal.dart';
import '../core/scheduling/replay.dart' show LoggedReview, logged;
import '../core/placement/joint_model.dart' show PlacementConfidence;
import 'app_state.dart';
import 'settings.dart' show PlacementRange;
import 'deck_catalog.dart';
import 'placement.dart';
import 'placement_credit.dart';
import 'placement_plan.dart';
import 'placement_recheck.dart';

/// A card whose review has a stability of this many days or more is one the
/// learner has learned in the app, so a run never asks it (plan, section
/// 2.2: "a stable card says learned in the app, not known before").
const double _stableDays = 30;

/// What one Find my level run reads of a course (wiki/Plan-Placement-V2.md,
/// section 11, "Not done in step 2"): the decks up to B1 in path order, as
/// the question builder wants them, and what the page needs to say and play
/// them.
class PlacementRunPlan {
  const PlacementRunPlan({
    required this.data,
    required this.decks,
    required this.scripts,
    required this.language,
    LanguageInfo? shown,
    required this.native,
    this.card,
  }) : shown = shown ?? language;

  /// What the question builder reads.
  final PlacementLanguageData data;

  /// The word decks of [data], in the same order.
  final List<DeckEntry> decks;

  /// The scripts of the course that have a script check, in path order.
  final List<PlacementScript> scripts;

  /// The language learned, as its first deck writes it.
  final LanguageInfo language;

  /// [language] in the script the questions are written in: [language]'s own,
  /// or the only one the learner learns.
  final LanguageInfo shown;

  /// A card of the course by its id, as the deck writes it: what a voice says.
  final Card? Function(String id)? card;

  /// The language the course is taught from: the "English" a long sentence is
  /// said back in.
  final LanguageInfo native;
}

/// Find my level's reading of a course, and the write at the end of a run.
extension PlacementRunSetup on AppState {
  /// [code]'s course as a run asks it, or null when it has no word deck. One
  /// language at a time (ADR-0062) that is also null while its decks are not
  /// read: the caller reads them first ([AppState.ensureLoaded]), as Find my
  /// level does behind a spinner.
  /// The decks stop at the unit marked B1 (section 1: "from the first A1
  /// deck to the unit marked B1"); a path with no B1 mark gives every deck.
  PlacementRunPlan? placementRunPlan(String code, {String? native}) {
    final decks = placementDecks(code, native: native);
    if (decks.isEmpty) return null;
    final path = coursePathOf(code, native: native);
    final plan = path?.plan ?? const <PlanUnit>[];
    final marks = <int>[];
    for (final milestone in Milestone.values) {
      final end = path?.milestoneIndex(milestone);
      if (end == null) continue;
      final ids = <String>{
        for (final unit in plan.take(end + 1)) ...unit.decks,
      };
      final at = decks.lastIndexWhere((entry) => ids.contains(entry.id));
      if (at >= 0 && !marks.contains(at)) marks.add(at);
    }
    final families = <String, List<String>>{
      for (final unit in plan)
        for (final id in unit.decks) id: unit.grammar,
    };
    final scripts = placementScripts(code, native: native);
    final language = decks.first.language;
    final stable = <String>{
      for (final entry in decks)
        for (final card in entry.cards)
          if (DrillMode.values.any(
            (mode) =>
                (progress.stateOf(card.id, mode)?.stability ?? 0) >=
                _stableDays,
          ))
            card.id,
    };
    // A learner of only another of the course's scripts is asked in it, as
    // the drills show it (#2419).
    final script = _otherScriptOf(decks);
    final data = PlacementLanguageData(
      language: code,
      decks: <PlacementDeck>[
        for (final entry in decks)
          PlacementDeck(
            id: entry.id,
            cards: entry.cards,
            grammarFamilies: families[entry.id] ?? const <String>[],
          ),
      ],
    );
    return PlacementRunPlan(
      data: PlacementLanguageData(
        language: code,
        wordScript: script,
        verdictKey: script == null ? null : admissionKey(data),
        decks: <PlacementDeck>[
          for (final entry in decks)
            PlacementDeck(
              id: entry.id,
              cards: script == null || entry.language.script == script
                  ? entry.cards
                  : <Card>[
                      for (final card in entry.cards)
                        ?placementCardIn(card, script),
                    ],
              grammarFamilies: families[entry.id] ?? const <String>[],
              native: entry.deck.native.code,
            ),
        ],
        scripts: <PlacementScriptData>[
          for (final script in scripts)
            PlacementScriptData(
              script: script.script,
              letters: _cardsOfKind(script, ScriptDeckKind.letters),
              joined: _cardsOfKind(script, ScriptDeckKind.joined),
              words: <PlacementScriptWord>[
                for (final word in script.words)
                  PlacementScriptWord(card: word.card, spelling: word.spelling),
              ],
            ),
        ],
        sounds: soundsFor(language),
        levelMarkDecks: marks,
        stableCardIds: stable,
      ),
      decks: decks,
      scripts: scripts,
      language: language,
      shown: script == null ? language : language.inScript(script),
      card: data.cardById,
      native: courseNativeInfo(code, native: native) ?? decks.first.deck.native,
    );
  }

  /// The script [decks]' cards are shown in to this learner, when it is not
  /// the one they are written in; null otherwise.
  String? _otherScriptOf(List<DeckEntry> decks) {
    for (final entry in decks) {
      for (final card in entry.cards) {
        if (card.targetScripts.isEmpty) continue;
        final shown = targetShown(card, entry.language).language.script;
        if (shown != entry.language.script) return shown;
      }
    }
    return null;
  }

  /// The word decks a run asks about, in path order: [walkDecks] up to the
  /// unit marked B1, or all of them on a path with no such mark. A stored
  /// [PlacementRange] counts in these decks.
  List<DeckEntry> placementDecks(String code, {String? native}) {
    final words = walkDecks(code, native: native);
    if (words.isEmpty) return words;
    final path = coursePathOf(code, native: native);
    final b1 = path?.milestoneIndex(Milestone.b1);
    if (path == null || b1 == null) return words;
    final upTo = <String>{
      for (final unit in path.plan.take(b1 + 1)) ...unit.decks,
    };
    final cut = <DeckEntry>[
      for (final entry in words)
        if (upTo.contains(entry.id)) entry,
    ];
    return cut.isEmpty ? words : cut;
  }

  List<Card> _cardsOfKind(PlacementScript script, ScriptDeckKind kind) =>
      <Card>[
        for (final entry in script.decks)
          if (entry.isScript && scriptDeckKind(entry) == kind) ...entry.cards,
      ];

  /// What a run's end writes (section 5.5): for each tested skill, the decks
  /// up to its placed level are credited in its own modes through
  /// [creditPlacement]; the decks of the course's path count as placed up to
  /// the lowest of the word skills' levels, so that no skill is denied a
  /// lesson it still needs; a script placed at the top class is credited as
  /// read; and each skill's Verified mark is set to what the run found for
  /// the skills it tested, and left alone for the others.
  ///
  /// A run only ever adds credit: one that places a skill lower than an
  /// earlier one leaves the earlier credit, unless the learner confirmed
  /// taking it back ([recheck], below; section 4.4). It never changes a
  /// skill's Leave, Know or Learn.
  ///
  /// The code's paused run is dropped last, once all of this is written: a
  /// write that throws leaves the run to be carried on.
  ///
  /// With [recheck] (Check again, wiki Plan-Placement-V2, point 17.3) the
  /// credit above each tested skill's new level is withdrawn first, from
  /// every moment of the language, and the language's placed decks are
  /// replaced rather than added to; the moments that were unconfirmed are
  /// then confirmed. Every real review stays.
  /// The write of a V3 run's result (build step 7): each placed skill up to
  /// its start, never above what its items proved, with the learner's changes
  /// ([overrides], how many word decks each skill starts after); a skill left
  /// out writes nothing.
  void writePlacementV3(
    String code,
    PlacementRunPlan plan,
    V3Result result, {
    Map<PlacementSkill, int> overrides = const <PlacementSkill, int>{},
    String? native,
    bool recheck = false,
  }) {
    final assurances = result.assurances(
      overrides: overrides,
      scripts: plan.scripts.length,
      // Latin letters have no letter check: reading the words written in
      // them is the check (English, for a learner from Hindi).
      readByWords: plan.shown.script == latinScript
          ? plan.scripts.indexWhere((s) => s.script == latinScript)
          : -1,
    );
    writePlacementReadout(
      code,
      plan,
      assurances,
      topClass: result.levels.topClass,
      covered: assurances.keys,
      native: native,
      recheck: recheck,
    );
    // Where each placed skill starts, with its range and confidence word.
    // A skill this run did not place loses its old range (as it loses its
    // old label); one the run did not cover keeps it.
    final ranges = <String, PlacementRange>{
      for (final MapEntry(:key, :value)
          in settings.placementRangesOf(code).entries)
        if (!assurances.keys.any((skill) => skill.name == key)) key: value,
    };
    for (final s in result.skills) {
      final changed = overrides[s.skill];
      if (!s.placed && changed == null) continue;
      final unit = changed ?? s.startUnit;
      ranges[s.skill.name] = PlacementRange(
        start: unit,
        low: changed == null ? s.lowUnit : unit,
        high: changed == null ? s.highUnit : unit,
        label: changed != null
            ? AssuranceLabel.sure.name
            : switch (s.confidence) {
                PlacementConfidence.high => AssuranceLabel.sure.name,
                PlacementConfidence.medium => AssuranceLabel.fairlySure.name,
                _ => AssuranceLabel.notSureYet.name,
              },
      );
    }
    // A script checked by its letters has no unit: 1 is "read", 0 is "still
    // to learn", for the line under its row.
    for (final skill in kScriptSkills) {
      final found = assurances[skill];
      if (found == null || found.label == AssuranceLabel.notTested) continue;
      final reads = found.placedClass == result.levels.topClass ? 1 : 0;
      ranges[skill.name] = PlacementRange(
        start: reads,
        low: reads,
        high: reads,
        label: found.label.name,
      );
    }
    settings.setPlacementRanges(code, ranges);
  }

  /// The same write for a V3 readout (wiki/Plan-Placement-V3.md): each
  /// scored skill is credited up to its lower edge, never above the level
  /// its items proved; a skill that was not tested or only self-rated (Say
  /// without a recogniser) writes nothing and is left out of the lowest
  /// level, so that it never pulls the course's placed decks down.
  void writePlacementJoint(
    String code,
    PlacementRunPlan plan,
    JointReadout readout,
    PlacementLevels levels, {
    String? native,
    bool recheck = false,
  }) => writePlacementReadout(
    code,
    plan,
    assurancesFromJoint(readout, levels),
    topClass: levels.topClass,
    covered: readout.skills.keys,
    native: native,
    recheck: recheck,
  );

  /// What a run found, written to the learner's data: [writePlacementV3]'s and
  /// [writePlacementJoint]'s common part. [covered] are the skills the run
  /// covered, whose stored labels it replaces.
  void writePlacementReadout(
    String code,
    PlacementRunPlan plan,
    Map<PlacementSkill, SkillAssurance> readout, {
    required int topClass,
    required Iterable<PlacementSkill> covered,
    String? native,
    bool recheck = false,
  }) {
    final flagged = recheck ? unconfirmedMomentsOf(code) : const <int>{};
    _writeOutcome(
      code,
      plan,
      readout,
      topClass: topClass,
      covered: covered,
      native: native,
      recheck: recheck,
    );
    if (flagged.isNotEmpty) settings.keepPlacementMoments(code, flagged);
    settings.setPlacementRun(code, null);
  }

  void _writeOutcome(
    String code,
    PlacementRunPlan plan,
    Map<PlacementSkill, SkillAssurance> readout, {
    required int topClass,
    required Iterable<PlacementSkill> covered,
    String? native,
    bool recheck = false,
  }) {
    final tested = <PlacementSkill, SkillAssurance>{
      for (final MapEntry(:key, :value) in readout.entries)
        if (value.label != AssuranceLabel.notTested) key: value,
    };
    _writeSkillLabels(code, covered, tested);
    if (tested.isEmpty) return;
    Set<String> idsUpTo(int level) => <String>{
      for (final entry in plan.decks.take(level + 1)) entry.id,
    };
    if (recheck) withdrawAboveNewLevel(code, plan, tested, topClass);

    // The lowest level over the word skills that were TESTED: a skill that
    // was not tested, or only self-rated (Say without a recogniser), is not
    // in [tested] and never pulls the course's placed decks down.
    int? lowest;
    for (final skill in _wordSkills) {
      final found = tested[skill];
      if (found == null) continue;
      if (found.placedLevel >= 0) {
        creditPlacement(
          code,
          placed: idsUpTo(found.placedLevel),
          native: native,
          only: _modesOf(skill),
        );
      }
      lowest = lowest == null || found.placedLevel < lowest
          ? found.placedLevel
          : lowest;
    }

    final standings = <String, ScriptStanding>{};
    final scriptPlaced = <String>{};
    for (final (i, skill) in <PlacementSkill>[
      PlacementSkill.script,
      PlacementSkill.secondScript,
    ].indexed) {
      final found = tested[skill];
      if (found == null || i >= plan.scripts.length) continue;
      final script = plan.scripts[i];
      final standing = found.placedClass == topClass
          ? ScriptStanding.reads
          : ScriptStanding.newTo;
      standings[script.script] = standing;
      scriptPlaced.addAll(ScriptCheck.placedFor(script.decks, standing));
    }
    if (scriptPlaced.isNotEmpty) {
      creditPlacement(
        code,
        placed: scriptPlaced,
        standings: standings,
        native: native,
        only: const <DrillMode>{},
      );
    }

    // A level below the end of the run's decks says nothing past them is
    // known either: a word deck beyond them is no longer placed.
    final belowEnd = lowest != null && lowest < plan.decks.length - 1;
    final wordDecks = <String>{
      for (final entry in plan.decks) entry.id,
      if (belowEnd)
        for (final id in settings.placedDecks)
          if (!(deckStandingFor(id)?.isScript ?? false)) id,
    };
    final testedScriptDecks = <String>{
      for (final (i, skill) in <PlacementSkill>[
        PlacementSkill.script,
        PlacementSkill.secondScript,
      ].indexed)
        if (tested.containsKey(skill) && i < plan.scripts.length)
          for (final entry in plan.scripts[i].decks) entry.id,
    };
    // Another language's layers of them too, placed before the course changed
    // language, which stand for these ([isPlaced]).
    final testedScriptCores = <String>{
      for (final id in testedScriptDecks) ?coreIdOfDeck(id),
    };
    settings.placedDecks = <String>{
      for (final id in settings.placedDecks)
        // A check again replaces the language's placed decks: the words
        // when a word skill was tested, and the decks of a script tested.
        if (!recheck ||
            deckLanguage(id) != code ||
            (!(lowest != null && wordDecks.contains(id)) &&
                !testedScriptDecks.contains(id) &&
                !testedScriptCores.contains(coreIdOfDeck(id))))
          id,
      if (lowest != null && lowest >= 0) ...idsUpTo(lowest),
      ...scriptPlaced,
    };
    settings.setVerifiedSkills(code, <String>{
      for (final name in settings.verifiedSkillsOf(code))
        if (!tested.keys.any((skill) => skill.name == name)) name,
      for (final MapEntry(:key, :value) in tested.entries)
        if (value.isVerified) key.name,
    });
  }

  /// How sure each tested skill was, for the language's skill rows. A skill
  /// the run covered but could not test (no microphone, a sound that would
  /// not play) loses its stored label, so that an older run's name is never
  /// shown as if this run had found it; a skill the run did not cover keeps
  /// its label. The labels are not tied to the deck set they were found
  /// with: they stay until the next run covers the skill.
  void _writeSkillLabels(
    String code,
    Iterable<PlacementSkill> covered,
    Map<PlacementSkill, SkillAssurance> tested,
  ) {
    settings.setSkillLabels(code, <String, String>{
      for (final MapEntry(:key, :value) in settings.skillLabelsOf(code).entries)
        if (!covered.any((skill) => skill.name == key)) key: value,
      for (final MapEntry(:key, :value) in tested.entries)
        key.name: value.label.name,
    });
  }

  static const List<PlacementSkill> _wordSkills = <PlacementSkill>[
    PlacementSkill.read,
    PlacementSkill.hear,
    PlacementSkill.say,
    PlacementSkill.write,
  ];

  /// The drills a skill's credit is written in: Read recognises words and
  /// grammar and reads passages, Write produces them, Hear listens, Say
  /// speaks.
  static Set<DrillMode> _modesOf(PlacementSkill skill) => switch (skill) {
    PlacementSkill.read => const <DrillMode>{
      DrillMode.recognition,
      DrillMode.reading,
      DrillMode.grammarUnderstood,
    },
    PlacementSkill.write => const <DrillMode>{
      DrillMode.production,
      DrillMode.grammar,
    },
    PlacementSkill.hear => const <DrillMode>{DrillMode.listening},
    PlacementSkill.say => const <DrillMode>{DrillMode.speaking},
    _ => const <DrillMode>{},
  };
}

/// The drills a skill's credit is written in: Read recognises words and
/// grammar and reads passages, Write produces them, Hear listens, Say speaks.
Set<DrillMode> placementModesOf(PlacementSkill skill) =>
    PlacementRunSetup._modesOf(skill);

/// The skills a run tested, by what each found; the names are the readout's.
typedef TestedSkills = Map<PlacementSkill, SkillAssurance>;

/// Takes back, for each tested skill, the credit above the level the run
/// found, from every moment of the language (point 17.3, step 1): word
/// skills by the decks above their placed level, in their modes; a script
/// skill by the decks its new standing does not place, in its script.
extension PlacementCreditWithdrawal on AppState {
  void withdrawAboveNewLevel(
    String code,
    PlacementRunPlan plan,
    TestedSkills tested,
    int topClass,
  ) {
    final moments = settings.placedAtOf(code);
    if (moments.isEmpty) return;
    final at = now();
    final index = <String, int>{
      for (final (i, entry) in plan.decks.indexed) entry.id: i,
    };
    final credited = <LoggedReview>[
      for (final e in progress.log)
        if (e.grade == 5 && deckLanguage(e.deckId) == code) logged(e),
    ];
    final found = <PlacementWithdrawal>[];
    void takeBack(PlacementSkill skill, int level, Set<int> moments) {
      // A word deck past the run's decks is above every level but the last.
      final beyond = level < plan.decks.length - 1 ? plan.decks.length : -1;
      found.addAll(
        withdrawalsAbove(
          language: code,
          reviews: credited,
          moments: moments,
          modes: placementModesOf(skill),
          script: null,
          above: (id) => (index[id] ?? beyond) > level,
          at: at,
        ),
      );
    }

    int? highest;
    for (final MapEntry(key: skill, value: result) in tested.entries) {
      if (placementModesOf(skill).isEmpty) continue;
      takeBack(skill, result.placedLevel, moments);
      if (highest == null || result.placedLevel > highest) {
        highest = result.placedLevel;
      }
    }
    // The older check credited every drill from the few words it asked, Hear
    // and Speak included, so its credit in a skill this run did not test goes
    // back to the highest level this run found.
    final models = settings.placedModelsOf(code);
    final older = <int>{
      for (final moment in moments)
        if (models[moment] == kOlderPlacementModel) moment,
    };
    if (highest != null && older.isNotEmpty) {
      for (final skill in PlacementRunSetup._wordSkills) {
        if (!tested.containsKey(skill)) takeBack(skill, highest, older);
      }
    }
    for (final (i, skill) in <PlacementSkill>[
      PlacementSkill.script,
      PlacementSkill.secondScript,
    ].indexed) {
      final result = tested[skill];
      if (result == null || i >= plan.scripts.length) continue;
      final script = plan.scripts[i];
      final standing = result.placedClass == topClass
          ? ScriptStanding.reads
          : ScriptStanding.newTo;
      final placed = ScriptCheck.placedFor(script.decks, standing);
      final scriptDecks = <String>{
        for (final entry in script.decks)
          if (entry.isScript) entry.id,
      };
      found.addAll(
        withdrawalsAbove(
          language: code,
          reviews: credited,
          moments: moments,
          modes: const <DrillMode>{DrillMode.recognition, DrillMode.production},
          script: script.script,
          above: (id) => scriptDecks.contains(id) && !placed.contains(id),
          at: at,
        ),
      );
    }
    for (final w in found) {
      progress.withdrawCredit(w);
    }
  }
}
