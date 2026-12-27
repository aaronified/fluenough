import '../core/languages/language_levels.dart';
import '../core/languages/language_skills.dart';
import '../core/models/drill_mode.dart';
import '../core/placement/placement_check.dart';
import '../core/placement/placement_questions.dart' show PlacementSkill;
import '../core/scheduling/placement_withdrawal.dart';
import '../core/scheduling/replay.dart' show LoggedReview, logged;
import 'app_state.dart';
import 'course_explaining.dart';
import 'placement_run_setup.dart';

/// Checking a placement again (wiki, Plan-Placement-V2, point 17): which
/// moments of a language's credit are unconfirmed, what level they hold, and
/// what Keep the old level writes. What Use the new level writes is
/// `writePlacementRun` with `recheck`.
extension PlacementRecheck on AppState {
  /// The moments of [code]'s credit an earlier version found and the learner
  /// has not confirmed: at or after 0.9.0, with no model stamp or the stamp of
  /// the model before V3, not kept, and
  /// with credit still in the log. Worked out each time, never stored.
  Set<int> unconfirmedMomentsOf(String code) {
    final placed = settings.placedAtOf(code);
    // Credit of V3 is confirmed; that of the guess-proof model of 0.9.2 and
    // the unstamped credit of 0.9.0 and 0.9.1 are not (thin evidence).
    final stamped = <int>{
      for (final MapEntry(:key, :value)
          in settings.placedModelsOf(code).entries)
        if (isConfirmedModel(value)) key,
    };
    final kept = settings.placementKeptOf(code);
    // Most profiles have none: their log is never looked at.
    final candidates = flaggableMoments(
      placedAt: placed,
      stamped: stamped,
      kept: kept,
    );
    if (candidates.isEmpty) return const <int>{};
    final live = <int>{};
    for (final e in progress.log) {
      if (e.grade != 5 || e.answerGiven != null) continue;
      final moment = momentOf(e.at);
      if (!candidates.contains(moment) || live.contains(moment)) continue;
      if (deckLanguage(e.deckId) != code) continue;
      if (hasCreditShape(logged(e))) live.add(moment);
    }
    return unconfirmedMoments(
      placedAt: placed,
      stamped: stamped,
      kept: kept,
      live: live,
    );
  }

  /// For each word skill, the highest path index of a deck of [plan] that
  /// holds a credited pair of the skill's drills at an unconfirmed moment,
  /// after earlier withdrawals (point 17.4). Worked out from the log, never
  /// stored; a skill with no such credit is not in the map (-1 is "from the
  /// start" on the screen, but there is nothing to compare for it).
  ///
  /// With [all], from every moment of the language, confirmed or not: what a
  /// new run is compared with, to ask before it starts the learner lower. A
  /// word deck past the end of [plan] then counts as its last.
  Map<PlacementSkill, int> creditedLevelsOf(
    String code,
    PlacementRunPlan plan, {
    bool all = false,
  }) {
    final moments = all
        ? settings.placedAtOf(code)
        : unconfirmedMomentsOf(code);
    if (moments.isEmpty) return const <PlacementSkill, int>{};
    final index = <String, int>{
      for (final (i, entry) in plan.decks.indexed) entry.id: i,
    };
    const word = <PlacementSkill>[
      PlacementSkill.read,
      PlacementSkill.hear,
      PlacementSkill.say,
      PlacementSkill.write,
    ];
    final out = <PlacementSkill, int>{};
    for (final e in progress.log) {
      if (e.grade != 5 || e.answerGiven != null || e.script != null) continue;
      final at = index[e.deckId] ?? (all ? plan.decks.length - 1 : null);
      if (at == null || !moments.contains(momentOf(e.at))) continue;
      if (deckLanguage(e.deckId) != code || !hasCreditShape(logged(e))) {
        continue;
      }
      for (final skill in word) {
        if (!placementModesOf(skill).contains(e.mode)) continue;
        final was = out[skill];
        if (was == null || at > was) out[skill] = at;
      }
    }
    return out;
  }

  /// Keep the old level: the unconfirmed moments are kept, nothing else is
  /// written (no credit, labels or Verified marks), and the paused run is
  /// dropped.
  void keepOldLevel(String code) {
    settings.keepPlacementMoments(code, unconfirmedMomentsOf(code));
    settings.setPlacementRun(code, null);
  }

  /// Whether placement holds anything of [code]: a deck it placed, or credit
  /// still in the log. Letters skipped with no check ever finished are a
  /// passed script test's, not placement's.
  bool holdsPlacement(String code) {
    final moments = settings.placedAtOf(code);
    if (settings.placedDecks.any(
      (id) =>
          deckLanguage(id) == code &&
          (moments.isNotEmpty || !(deckStandingFor(id)?.isScript ?? false)),
    )) {
      return true;
    }
    if (moments.isEmpty) return false;
    return progress.log.any(
      (e) =>
          e.grade == 5 &&
          moments.contains(momentOf(e.at)) &&
          deckLanguage(e.deckId) == code &&
          hasCreditShape(logged(e)),
    );
  }

  /// Starts [code] from the beginning again (#2417): every credit placement
  /// wrote for it is withdrawn, in every drill and script, and what placement
  /// kept in the settings goes with it. Nothing leaves the review log
  /// (AGENTS.md rule 9), and every real review stays and counts as before.
  void withdrawPlacement(String code) {
    final moments = settings.placedAtOf(code);
    final credited = <LoggedReview>[
      for (final e in progress.log)
        if (e.grade == 5 && deckLanguage(e.deckId) == code) logged(e),
    ];
    final at = now();
    final found = <PlacementWithdrawal>[
      for (final script in <String?>{for (final r in credited) r.script})
        ...withdrawalsAbove(
          language: code,
          reviews: credited,
          moments: moments,
          modes: DrillMode.values.toSet(),
          script: script,
          above: (_) => true,
          at: at,
        ),
    ];
    for (final w in found) {
      progress.withdrawCredit(w);
    }
    settings.clearPlacement(code);
  }

  /// The keys a script known from another language started as Know in
  /// [code] (`autoKnownFrom`), over [shape]'s scripts and the learner's other
  /// languages, with the app's and, where it is assumed, English, less what was
  /// said not to be known of it ([assumedLess]). Worked out at run time, never
  /// stored (point 17.6).
  Set<SkillKey> autoKnownKeysOf(String code, List<SkillKey> shape) {
    final scripts = <String>{
      for (final key in shape)
        if (key.script != null) key.script!,
    };
    final app = appLanguageCode;
    // A script practised and known well is stored as learnt, not as known.
    LanguageSkills withWell(LanguageSkills skills, String other) {
      var next = skills;
      for (final MapEntry(:key, :value)
          in (settings.languageLevelsOf(other) ?? const <String, int>{})
              .entries) {
        final skill = SkillKey.parse(key);
        if (value == SkillLevel.well && (skill?.kind.isScript ?? false)) {
          next = next.withState(skill!, SkillState.know);
        }
      }
      return next;
    }

    final others = <String, LanguageSkills>{
      for (final other in settings.languagesWithSkills)
        if (settings.languageSkillsOf(other) case final stored?
            when stored.isNotEmpty)
          other: withWell(LanguageSkills.fromStored(stored), other),
      // Over what is saved of English: a skill never asked about stays known.
      if (assumesEnglish(app))
        englishCode: assumedLess(
          englishKnownByDefault(),
          settings.languageLevelsOf(englishCode) ?? const <String, int>{},
        ),
      // The app's language is known whatever is saved of it.
      app: assumedSkills(app, app)!,
    }..remove(code);
    return autoKnownFrom(scripts: scripts, others: others).keys.toSet();
  }
}
