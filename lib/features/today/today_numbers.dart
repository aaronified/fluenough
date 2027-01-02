import '../../app/app_state.dart';
import '../../app/daily_plan.dart';
import '../../app/memory_progress.dart';
import '../../app/session.dart';
import '../../app/skill.dart';
import '../../app/today_summary.dart';
import '../../core/models/deck.dart';
import '../../core/models/drill_mode.dart';
import '../../core/progress/streak.dart' show streakRuns;
import '../../core/scheduling/script_split.dart';
import '../../core/scheduling/skill_fit.dart';
import '../../ui/widgets/pace_parts.dart';

/// The skills Today draws a tile for: Recognition, Hear, Say, Write and
/// Grammar (ADR-0034), and after them the Script tile ([TodayScript]), which
/// is not a [Skill]. Minimal pairs have none: they are drilled from their
/// own decks (#31). Speaking has one only while it is switched on
/// (ADR-0030), and Reading only while questions about passages wait.
const List<Skill> todaySkills = <Skill>[
  Skill.recognition,
  Skill.listening,
  Skill.speaking,
  Skill.production,
  Skill.grammar,
];

/// What Today's Script tile shows (owner, 2026-10-24): script reading and
/// script writing together, the script decks' Recognition and Write. They
/// are left out of Recognition's and Write's tiles.
typedef TodayScript = ({
  /// Cards waiting in the script decks' Recognition and Write: what the tile
  /// shows and what tapping it starts, so the same as [due] (#1009).
  int count,

  /// Cards a review of them holds, which tapping starts.
  int due,

  /// With nothing [due], the words it can revise.
  int revisable,
});

/// The script skills' modes: what the Script tile counts and paces.
const Set<DrillMode> scriptModes = <DrillMode>{
  DrillMode.readScript,
  DrillMode.writeScript,
};

/// One day in Today's week row.
enum WeekDayStatus {
  /// At least one review that day, today included.
  done,

  /// Today, with no review yet.
  today,

  /// An earlier day with no review.
  other,
}

/// One of the last seven days, and whether it was practised.
typedef WeekDay = ({DateTime date, WeekDayStatus status});

/// What Today shows of the learner's pace (ADR-0035,
/// "Shown prominently"): a mark on each adjusted skill's tile.
typedef TodayPace = ({
  /// Which way each adjusted skill moved, in the languages learned
  /// together. A skill not adjusted has none.
  Map<Skill, PaceDirection> marks,

  /// Which way the Script tile moved, from Read script and Write script
  /// together, as a skill's does; null if neither is adjusted.
  PaceDirection? scriptMark,
});

/// [state]'s [TodayPace], or null before any skill is adjusted, which is
/// read from the stored fits alone: nothing is worked out until then.
///
/// Only [onScreen] does it ask for the paces to be worked out; else it
/// takes the last worked out, so that Today, built behind a drill or
/// another tab, starts no job for each answer recorded there.
TodayPace? todayPaceOf(AppState state, {bool onScreen = true}) {
  final pacing = state.pacing;
  if (!pacing.adjusted) return null;
  final paces = onScreen ? pacing.paces : pacing.latest;
  if (paces == null) {
    return (marks: const <Skill, PaceDirection>{}, scriptMark: null);
  }
  // Only the language shown, while one is chosen in the menu (#461).
  final profile = state.currentProfile;
  final language = state.shownLanguage;
  final learned = <SkillPace>[
    for (final p in paces.values)
      if (profile.learns(p.key.language) &&
          (language == null || p.key.language == language))
        p,
  ];
  final shown = learned.isEmpty && language == null
      ? <SkillPace>[...paces.values]
      : learned;
  PaceDirection? markOf(bool Function(DrillMode mode) of) =>
      switch (SkillFit.together(<SkillPace>[
        for (final p in shown)
          if (p.adjusted && of(p.key.mode)) p,
      ])) {
        final moved? => PaceDirection.of(moved.start, moved.now),
        _ => null,
      };
  return (
    marks: <Skill, PaceDirection>{
      for (final skill in todaySkills) skill: ?markOf(skill.modes.contains),
    },
    scriptMark: markOf(scriptModes.contains),
  );
}

/// Everything Today shows, computed from the state rather than drawn from the
/// design's sample numbers (streak 12, 8 new cards, and so on).
///
/// The count comes from `buildSession(DrillRequest.today())`, the same queue
/// Start review drills. That queue holds one item per card
/// (`SessionQueue.build`), so the number is the number of words the session
/// asks, whatever number of skills a word is due in.
///
/// A skill tile counts something else, and exactly what tapping it serves
/// (#1009): every card waiting in its skill ([AppStateSessions.skillTile]), a
/// word due in several skills in each of them.
class TodayNumbers {
  const TodayNumbers({
    required this.hasDecks,
    required this.due,
    required this.bySkill,
    required this.noVoice,
    required this.streak,
    required this.newWords,
    this.newLetters = 0,
    required this.week,
    this.pastStreak = (last: 0, best: 0),
    this.languages = const <LanguageInfo>[],
    this.daily = const <DailyPlan>[],
    this.dueIn = const <Skill, int>{},
    this.revisable = const <Skill, int>{},
    this.pace,
    this.script,
  });

  /// [onScreen]: whether Today is on view, so that the pace may be worked
  /// out ([todayPaceOf]).
  factory TodayNumbers.of(AppState state, {bool onScreen = true}) =>
      state.memoToday<TodayNumbers>(
        onScreen,
        () => TodayNumbers._worked(state, onScreen: onScreen),
      );

  static TodayNumbers _worked(AppState state, {required bool onScreen}) {
    final now = state.now();
    final progress = state.progress;
    final decks = state.profileDecks;
    final queue = state.buildSession(const DrillRequest.today());
    // The script decks' Recognition and Write are the Script tile's.
    final split = ScriptSplit(progress.skills.scriptDecks);

    // "No voice" only once every language has been asked about and none can
    // be spoken, so the tile does not flash it while the check runs.
    final languages = {for (final d in decks) d.language.code: d.language};
    final noVoice =
        decks.isNotEmpty &&
        state.settings.isEnabled(Skill.listening) &&
        languages.values.every(
          (l) => state.voiceStatus(l) == VoiceStatus.missing,
        );

    final today = dateOnly(now);
    // Words taught today: first drilled today, in any skill.
    final newWords = state.newWordsToday(now);

    // Each language's day, in the order the learner chose them. A language
    // with nothing left today and nothing spent has no ring of its own, but
    // the first keeps one, so that Today always says where the day stands.
    final chosen = state.settings.learningLanguages;
    final order = <String>[
      ...chosen.where(languages.containsKey),
      ...languages.keys.where((code) => !chosen.contains(code)),
    ];
    // The first few languages' days are worked out now, the rest in idle
    // slots, one at a time (#852): until then the last one shows.
    final plans = <DailyPlan>[
      for (final (index, code) in order.indexed)
        ?state.lazyFor<DailyPlan>(
          'plan',
          code,
          () => state.dailyPlanFor(languages[code]!),
          first: AppState.firstLanguage(index),
        ),
    ];
    final daily = <DailyPlan>[
      for (final plan in plans)
        if (!plan.nothingLeft || plan.spent > Duration.zero) plan,
    ];
    if (daily.isEmpty && plans.isNotEmpty) daily.add(plans.first);
    WeekDay dayOf(int back) {
      final date = addDays(today, -back);
      final status = progress.practisedOn(date)
          ? WeekDayStatus.done
          : back == 0
          ? WeekDayStatus.today
          : WeekDayStatus.other;
      return (date: date, status: status);
    }

    // A tile counts what tapping it serves, from one queue
    // ([AppState.skillTile]): all the skill's pending cards, whatever the
    // day's time budget, and only those that can be drilled now (#1009).
    final bySkill = <Skill, int>{
      for (final skill in todaySkills)
        if (skill != Skill.speaking ||
            (state.settings.isEnabled(skill) &&
                state.features.isAvailable(skill.feature)))
          skill: state.skillTile(skill).length,
      // The questions of reading passages have a tile only while some wait,
      // so that the tiles hold every kind of review the plan counts (#2413).
      if (state.skillTile(Skill.reading).length case final n when n > 0)
        Skill.reading: n,
    };
    // A passage deck listed with the letter decks has nothing for the tile.
    final hasScript = decks.any(
      (d) =>
          split.scriptDecks.contains(d.id) &&
          state.letterScriptOf(d) != null &&
          !state.leavesOut(d),
    );
    final scriptDue = hasScript
        ? state.buildSession(const DrillRequest.script()).length
        : 0;
    final streak = progress.streakAt(now);
    return TodayNumbers(
      hasDecks: decks.isNotEmpty,
      due: queue.length,
      bySkill: bySkill,
      dueIn: bySkill,
      // A skill switched off has nothing to revise from its tile.
      revisable: <Skill, int>{
        for (final MapEntry(key: skill, value: due) in bySkill.entries)
          if (due == 0 && state.settings.isEnabled(skill))
            skill: state.revisableIn(
              <Skill>{skill},
              script: ScriptScope.without,
              drillableOnly: true,
            ),
      },
      script: !hasScript
          ? null
          : (
              count: scriptDue,
              due: scriptDue,
              revisable: scriptDue == 0
                  ? state.revisableIn(null, script: ScriptScope.only)
                  : 0,
            ),
      noVoice: noVoice,
      streak: streak,
      pastStreak: streak > 0
          ? (last: 0, best: 0)
          : streakRuns(<DateTime>[
              for (final e in progress.log.practised) e.at,
            ]),
      newWords: newWords,
      newLetters: state.newLettersToday(now),
      week: <WeekDay>[for (var back = 6; back >= 0; back--) dayOf(back)],
      languages: state.todayLanguages,
      daily: daily,
      pace: todayPaceOf(state, onScreen: onScreen),
    );
  }

  /// The numbers last saved ([TodaySummary]), for Today to draw its tiles
  /// while the catalog loads (#875). What the summary does not hold is
  /// empty: no day plans, week, languages or pace.
  factory TodayNumbers.fromSummary(TodaySummary saved) => TodayNumbers(
    hasDecks: saved.hasDecks,
    due: saved.due,
    bySkill: saved.bySkill,
    dueIn: saved.dueIn,
    revisable: saved.revisable,
    script: saved.script,
    noVoice: saved.noVoice,
    streak: saved.streak,
    pastStreak: saved.pastStreak,
    newWords: saved.newWords,
    newLetters: saved.newLetters,
    week: const <WeekDay>[],
  );

  /// What is kept of these numbers for the next launch.
  TodaySummary get summary => TodaySummary(
    hasDecks: hasDecks,
    due: due,
    bySkill: bySkill,
    dueIn: dueIn,
    revisable: revisable,
    script: script,
    noVoice: noVoice,
    streak: streak,
    pastStreak: pastStreak,
    newWords: newWords,
    newLetters: newLetters,
  );

  /// Whether the profile learns any language that has a deck.
  final bool hasDecks;

  /// Words in today's session: due reviews, and the new skills of words
  /// already taught, each word once, in the one skill it is asked in. It
  /// says whether anything is left, not what a tile shows. New
  /// words come in [lessons] (ADR-0024). A reading passage's questions are
  /// cards of their own (ADR-0019) and count one each.
  final int due;

  /// Each skill tile's count, for each skill with a tile, in [todaySkills]
  /// order: all the cards waiting in the skill, whatever the day's time
  /// budget, that can be drilled now, and exactly what tapping the tile
  /// serves (#1009). A word due in several skills is counted in each. A
  /// skill whose drills cannot run (no voice or recogniser yet, sound off)
  /// counts none.
  final Map<Skill, int> bySkill;

  /// What tapping each tile starts (ADR-0030): the same as [bySkill], kept
  /// under its own name for what is saved between launches.
  final Map<Skill, int> dueIn;

  /// For a tile whose skill has nothing due: how many words it can revise
  /// (ADR-0030). A skill not listed has none.
  final Map<Skill, int> revisable;

  /// The Script tile: script reading and writing together.
  /// Null when no deck the profile learns is a script deck: there is
  /// nothing for it to hold.
  final TodayScript? script;

  /// Whether any tile still counts a card.
  bool get anyWaiting =>
      bySkill.values.any((count) => count > 0) || (script?.count ?? 0) > 0;

  /// Listening is on, but no language the profile learns has a voice on
  /// this phone.
  final bool noVoice;

  /// Days in a row with a review, ending today or yesterday.
  final int streak;

  /// With no [streak], the one that ended last and the longest there was
  /// (#2410); 0 for a learner who never had one.
  final ({int last, int best}) pastStreak;

  /// Words taught today, in lessons.
  final int newWords;

  /// Of [newWords], those that are letters of a script.
  final int newLetters;

  /// Each language's day, in the order the learner chose them (#521).
  final List<DailyPlan> daily;

  /// The last seven days, oldest first, ending today.
  final List<WeekDay> week;

  /// The languages with something to do today, in the order they are
  /// drilled: one session each, with a break between.
  final List<LanguageInfo> languages;

  /// The learner's pace, once some skill is adjusted; null before.
  final TodayPace? pace;

  /// Nothing to drill now.
  bool get allDone => due == 0;
}
