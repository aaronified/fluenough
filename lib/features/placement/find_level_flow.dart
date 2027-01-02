import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_info.dart';
import '../../app/app_state.dart';
import '../../app/invitations.dart';
import '../../app/placement_plan.dart';
import '../../app/placement_outcomes.dart';
import '../../app/placement_profiles.dart';
import '../../app/placement_recheck.dart';
import '../../app/placement_run_setup.dart';
import '../../core/data/course_path.dart' show Milestone;
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../core/onboarding/intros.dart';
import '../../core/placement/assurance_model.dart';
import '../../core/onboarding/review_test.dart';
import '../../core/placement/declaration_options.dart';
import '../../core/placement/placement_questions.dart';
import '../../core/placement/item_bank.dart' show ItemBank;
import '../../core/placement/item_generators.dart' show GenContext;
import '../../core/placement/item_registry.dart' show RegItem;
import '../../core/placement/saved_run.dart' show placementDeckSetKey;
import '../../core/placement/saved_v3_run.dart';
import '../../core/placement/sentence_gate.dart' show SentenceFault;
import '../../core/placement/v3_result.dart';
import '../../core/placement/v3_session.dart';
import '../../core/placement/skills_in_play.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/snack.dart';
import 'find_level_labels.dart';
import 'find_level_declaration.dart';
import 'find_level_preparing.dart';
import 'path_places.dart';
import 'v3_run_page.dart';

/// What a tap of Find my level checks and what it is called, for a language
/// whose skills are [skills] (see [selectFindLevelSkills]).
///
/// [scripts] are the names of the course's own scripts in path order; reading
/// them takes a walk over the whole course, so a caller that asks often (a
/// row drawn on every build) keeps them ([findLevelScriptNames]).
FindLevelSkills findLevelSkillsOf(
  AppState state,
  String code, {
  required LanguageSkills skills,
  required List<SkillKey> shape,
  List<String>? scripts,
}) => selectFindLevelSkills(
  skills.stateOf,
  shape,
  verified: state.settings.verifiedSkillsOf(code),
  scripts: scripts ?? findLevelScriptNames(state, code),
  // Letters known from another language are not words known (owner,
  // 2026-11-07): worked out now, never stored.
  autoKnown: state.autoKnownKeysOf(code, shape),
);

/// The names of [code]'s own scripts, in path order, as
/// [AppState.placementScripts] finds them.
List<String> findLevelScriptNames(AppState state, String code) => <String>[
  for (final script in state.placementScripts(code)) script.script,
];

/// [AppState.placementRunPlan] after [code]'s decks are read, which is shown
/// as a spinner over the screen: the loading state of placement.
Future<PlacementRunPlan?> _readThenPlan(
  BuildContext context,
  AppState state,
  String code,
  String? native,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final label = AppLocalizations.of(context)!.learnLoading;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator(semanticsLabel: label)),
      ),
    ),
  );
  try {
    await state.ensureLoaded(code);
  } finally {
    navigator.pop();
  }
  return state.placementRunPlan(code, native: native);
}

/// How a tap of Find my level ended.
enum FindLevelEnd {
  /// Backed out, paused, or there was nothing to check: nothing was decided.
  cancelled,

  /// The learner said they start from nothing.
  beginner,

  /// The check was finished and its outcome kept.
  done,
}

/// A review test (wiki/Plan-Onboarding.md, section 7): the same run, of the
/// course explained in [native], that records only that it was taken. It
/// reads and writes nothing the level test does: no review, placed deck,
/// verified mark, label, calibration outcome or profile version, and its
/// paused run is kept apart (`review_runs`).
class ReviewTestMode {
  const ReviewTestMode({required this.native, required this.onTaken});

  /// The language the reviewed course is taught from, whose questions are
  /// explained in it.
  final String native;

  /// Told what the finished run found. Throws when it cannot be kept.
  final ValueChanged<V3Result> onTaken;
}

/// Find my level, after the decks are on the phone (wiki/Plan-Placement-V2.md,
/// steps 3 and 4): a paused run is offered back; else the declaration
/// ("How well do you know it?"), whose Back cancels everything and writes
/// nothing and whose Beginner starts from the beginning with nothing asked;
/// else the run, which writes its outcome when it ends.
///
/// [built] is how many levels the path is written to the end of
/// (`B1Progress.builtLevel`): below A1 nothing is offered. [declared] is what
/// the learner already said of their level, on the language page: the
/// declaration is then not asked again. A result below a level said there is
/// kept for the page to show both ([SettingsNotifier.levelClashOf]).
///
/// The check is held as a lesson is ([AppStateLoading.beginLesson]): a course
/// that waits for another language goes on as it is, and no deck the check asks
/// about is deleted, until it ends (ADR-0064).
Future<FindLevelEnd> startFindLevel(
  BuildContext context, {
  required AppState state,
  required String code,
  required String name,
  required int built,
  required LanguageSkills skills,
  required List<SkillKey> shape,
  PlacementDeclaration? declared,
  ReviewTestMode? review,
}) async {
  state.beginLesson();
  try {
    final end = await _checkLevel(
      context,
      state: state,
      code: code,
      name: name,
      built: built,
      skills: skills,
      shape: shape,
      declared: declared,
      review: review,
    );
    // Answered, "Beginner" included: neither the summary nor Today offers
    // the level test of this course again.
    if (review == null && end != FindLevelEnd.cancelled) {
      state.endIntro(IntroId.level(code), IntroOutcome.done);
    }
    return end;
  } finally {
    state.endLesson();
  }
}

/// [startFindLevel], while it holds the course.
Future<FindLevelEnd> _checkLevel(
  BuildContext context, {
  required AppState state,
  required String code,
  required String name,
  required int built,
  required LanguageSkills skills,
  required List<SkillKey> shape,
  PlacementDeclaration? declared,
  ReviewTestMode? review,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context);
  if (built < builtA1) return FindLevelEnd.cancelled;
  final native = review?.native ?? state.courseNative(code);
  final planned = state.placementRunPlan(code, native: native);
  // One language at a time (ADR-0062): a language whose decks are not read
  // yet is read first, behind a spinner, and placement goes on from it.
  final reading = planned == null && state.isLanguageReading(code);
  final plan = reading
      ? await _readThenPlan(context, state, code, native)
      : planned;
  if (!context.mounted) return FindLevelEnd.cancelled;
  if (plan == null) {
    showAppSnackBar(context, l10n.findLevelNoCourse(name));
    return FindLevelEnd.cancelled;
  }
  // The cards kept out of the sentence questions (a phrase, a template, a
  // reading deck's question) are logged with their cause, for the deck
  // builders: docs/placement-bad-sentences.md.
  try {
    final kept = GenContext.rejectionsOf(plan.data);
    if (kept.isNotEmpty) {
      final byCause = <SentenceFault, int>{};
      for (final r in kept) {
        byCause[r.fault] = (byCause[r.fault] ?? 0) + 1;
      }
      state.log.warning(
        'Find my level ($code): ${kept.length} cards left out of the '
        'sentence questions: '
        '${byCause.entries.map((e) => '${e.key.name} ${e.value}').join(', ')}',
      );
      for (final r in kept) {
        if (r.fault == SentenceFault.questionCard) continue;
        state.log.warning(
          'Find my level ($code): card ${r.cardId} is not a sentence '
          '(${r.fault.name}): ${r.detail}',
        );
      }
    }
  } on Object catch (error) {
    state.log.warning('Find my level ($code): sentence check failed: $error');
  }
  // The question bank is made in the background from here on.
  final bank = state.placementBanks.jobFor(plan.data);
  // The calibration profile of this language and level, as the file has it
  // (the built-in default when it does not, or the kill switch is on).
  final fileProfile = (await loadPlacementProfiles()).resolve(
    code,
    bandOfBuilt(built),
  );
  if (!context.mounted) return FindLevelEnd.cancelled;
  final settings = state.settings;
  final scripts = <String>[for (final script in plan.scripts) script.script];
  // A review test asks what the person says they know, whatever a level test
  // once verified or a script known from elsewhere.
  final pick = review == null
      ? findLevelSkillsOf(
          state,
          code,
          skills: skills,
          shape: shape,
          scripts: scripts,
        )
      : selectFindLevelSkills(
          skills.stateOf,
          shape,
          verified: const <String>{},
          scripts: scripts,
        );
  // Hear needs sound on and a voice, or its questions could not be heard.
  final canPlay = settings.soundOn && state.hasVoice(plan.language);
  // Say needs the recogniser for the language, and the long sentences are
  // said back in the learner's own language.
  final canSpeak =
      state.canHearAfterAsking(plan.language) &&
      state.canHearAfterAsking(plan.native);
  // A Check again: the credit an earlier version wrote and the learner has not
  // confirmed (point 17). The run is the same, and its end shows both levels.
  // A review test has nothing to do with credit.
  final unconfirmed =
      review == null && state.unconfirmedMomentsOf(code).isNotEmpty;
  final before = unconfirmed
      ? state.creditedLevelsOf(code, plan)
      : const <PlacementSkill, int>{};
  // What any earlier check credited: a result below it asks before it takes
  // the credit above it back (#2417).
  final held = review == null
      ? state.creditedLevelsOf(code, plan, all: true)
      : const <PlacementSkill, int>{};
  bool lowers(V3Result result, Map<PlacementSkill, int> overrides) =>
      result.skills.any(
        (s) =>
            // Read and Write that wait for the script start from nothing.
            (s.placed || s.status == V3Status.needsScript) &&
            (overrides[s.skill] ?? s.startUnit) - 1 < (held[s.skill] ?? -1),
      );
  // A review test begun in one explaining language is not carried on in
  // another, so the language is part of what its paused run must fit.
  final deckSet = review == null
      ? placementDeckSetKey(plan.data)
      : '${placementDeckSetKey(plan.data)}|${review.native}';
  int nowSeconds() => state.now().millisecondsSinceEpoch ~/ 1000;
  // A review test's paused run has a setting of its own, so that it never
  // meets a level test of the same language.
  String? pausedRun() => review == null
      ? settings.placementRunOf(code)
      : settings.reviewTestRunOf(code);
  void keepRun(String? json) => review == null
      ? settings.setPlacementRun(code, json)
      : settings.setReviewTestRun(code, json);

  // A run paused within the last 7 days, on the same decks and app version.
  SavedV3Run? saved;
  var droppedForDevice = false;
  if (pausedRun() case final json?) {
    try {
      saved = SavedV3Run.fromJson(jsonDecode(json));
    } on FormatException {
      saved = null;
    }
    if (saved == null ||
        !saved.isFresh(
          nowSeconds: nowSeconds(),
          deckSet: deckSet,
          appVersion: AppInfo.version,
          profile: fileProfile.version,
        )) {
      keepRun(null);
      saved = null;
    } else if (!saved.fitsDevice(audio: canPlay, recogniser: canSpeak)) {
      // A voice or recogniser the run was begun with is gone: its answers
      // would replay onto other questions, so the next one is asked as a new
      // run. The learner is told, and the saved run is deleted only when the
      // new one starts, so that backing out of the declaration keeps it.
      saved = null;
      droppedForDevice = true;
      showAppSnackBar(context, l10n.findLevelResumeDeviceChanged);
    }
  }
  if (saved != null && saved.events.isNotEmpty) {
    final carryOn = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.findLevelResumeTitle),
        content: Text(
          (review == null
              ? l10n.findLevelResumeBody
              : l10n.reviewTestResumeBody)(
            name,
            saved!.events.where((e) => e != 'k' && e != 'm').length,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.findLevelResumeNew),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.findLevelResumeGo),
          ),
        ],
      ),
    );
    if (carryOn == null || !context.mounted) return FindLevelEnd.cancelled;
    if (!carryOn) {
      keepRun(null);
      saved = null;
    }
  } else {
    saved = null;
  }

  // The learner's own reviews since earlier placements are joined with them
  // (a new run only: a resumed run keeps the constants it began with), and the
  // profile is moved one bounded step further toward the language's edge when
  // the evidence is enough.
  if (saved == null && review == null) {
    state.refreshPlacementSignals(code, plan);
  }
  final profile = state.correctedPlacementProfile(code, fileProfile);
  final PlacementDeclaration? declaration;
  final Set<PlacementSkill> inPlay;
  final int seed;
  final bool audio;
  final bool recogniser;
  final V3ScriptStart scriptStart;
  if (saved != null) {
    declaration = saved.declaration;
    inPlay = saved.skills;
    seed = saved.seed;
    audio = saved.audio;
    recogniser = saved.recogniser;
    scriptStart = saved.scriptStart;
  } else {
    // A review test with nothing marked checks everything the language has.
    final wanted = <PlacementSkill>{
      ...pick.skills,
      ...before.keys,
      if (review != null && pick.skills.isEmpty)
        ...placementSkillsOf(shape, scripts: scripts),
    };
    if (wanted.isEmpty) {
      showAppSnackBar(context, l10n.findLevelNothingToCheck);
      return FindLevelEnd.cancelled;
    }
    inPlay = placementSkillsForDevice(wanted, voice: canPlay);
    // Hear was the only skill and there is no voice: nothing can be checked,
    // so nothing is asked and nothing is written.
    if (inPlay.isEmpty) {
      showAppSnackBar(context, l10n.findLevelNothingToCheckNoVoice(name));
      return FindLevelEnd.cancelled;
    }
    // A review test has no "Beginner": where one answer is left there is
    // nothing to ask.
    final options = review == null
        ? declarationOptionsFor(built)
        : reviewDeclarationOptions(built);
    final answer =
        declared ??
        (review != null && options.length == 1
            ? options.single
            : await navigator.push<PlacementDeclaration>(
                MaterialPageRoute<PlacementDeclaration>(
                  settings: const RouteSettings(
                    name: '/find-level-declaration',
                  ),
                  builder: (_) => FindLevelDeclarationPage(
                    language: name,
                    options: options,
                  ),
                ),
              ));
    // Back: the whole of Find my level is cancelled and nothing is written.
    if (answer == null || !context.mounted) return FindLevelEnd.cancelled;
    // Beginner skips the run: nothing is asked or credited, and the learner
    // starts from the beginning with the skills as they are. What an earlier
    // check credited is taken back first, once they say so (#2417).
    if (answer == PlacementDeclaration.beginner) {
      if (state.holdsPlacement(code)) {
        final sure = await _confirmBeginner(context, name);
        if (sure != true || !context.mounted) return FindLevelEnd.cancelled;
        state.withdrawPlacement(code);
      }
      showAppSnackBar(context, l10n.findLevelBeginnerToast(name));
      return FindLevelEnd.beginner;
    }
    declaration = answer;
    seed = nowSeconds() & 0x7fffffff;
    audio = canPlay;
    recogniser = canSpeak;
    scriptStart = V3ScriptStart.ask;
  }

  // The questions are made from the decks, once per language and deck set,
  // in the background (it was started when Find my level opened, while the
  // learner answered the declaration): normally they are ready and kept.
  // A paused run is replayed on exactly the pool it began on: the whole
  // bank, or the first formats' items cut from it (the same list, whichever
  // way it is cut). It therefore waits for the whole bank. A new run begins on
  // the first formats when the whole bank is not ready (the audit's verdict
  // for the course is stored, so those items are audited), and takes the rest
  // when it arrives.
  var job = bank;
  var items = saved != null ? job.items : job.startable;
  if (items == null) {
    items = await navigator.push<List<RegItem>>(
      MaterialPageRoute<List<RegItem>>(
        settings: const RouteSettings(name: '/find-level-preparing'),
        builder: (_) => FindLevelPreparingPage(
          job: job,
          waitForAll: saved != null,
          retry: () => job = state.placementBanks.jobFor(plan.data),
        ),
      ),
    );
    // Back or Cancel: nothing is asked or written; the build goes on.
    if (items == null || !context.mounted) return FindLevelEnd.cancelled;
  }

  var ready = items;
  final resumed = saved != null;
  final resumedStarter = saved?.starter == true;
  // The calibration profile of this language and level, as the file has it
  // (the built-in default when it does not, or the kill switch is on): a
  // resumed run reads the version it began with.
  var restarts = 0;
  V3Run newRun({
    Iterable<String> events = const <String>[],
    V3ScriptStart start = V3ScriptStart.ask,
    int? runSeed,
  }) {
    final whole = job.items;
    // A resumed run is what it was saved as; a new one begins on the whole
    // bank if it is there, else on what is ready.
    final onStarter = resumed && events.isNotEmpty
        ? resumedStarter
        : whole == null;
    return V3Run.replay(
      data: plan.data,
      skills: inPlay,
      audio: audio,
      recogniser: recogniser,
      seed: runSeed ?? seed,
      declaration: declaration,
      scriptStart: start,
      items: onStarter
          ? (whole != null ? ItemBank.starterOf(whole) : ready)
          : (whole ?? ready),
      startedWithStarter: onStarter,
      fullItems: whole,
      profile: profile,
      events: events,
    );
  }

  var current = newRun(
    events: saved?.events ?? const <String>[],
    start: scriptStart,
  );
  // The rest of the bank arrives while the run goes on: the run takes it.
  unawaited(
    job.result.then<void>((all) {
      ready = all;
      current.extendItems(all);
    }, onError: (Object _) {}),
  );
  var currentStart = scriptStart;
  var currentSeed = seed;

  void save(V3Run now) => keepRun(
    jsonEncode(
      SavedV3Run(
        language: code,
        declaration: declaration,
        skills: inPlay,
        seed: currentSeed,
        audio: audio,
        recogniser: recogniser,
        scriptStart: currentStart,
        starter: now.startedWithStarter,
        profile: profile.version,
        deckSet: deckSet,
        appVersion: AppInfo.version,
        savedAt: nowSeconds(),
        events: now.events,
      ).toJson(),
    ),
  );

  // The run that no longer fits this phone is replaced now that the new one
  // begins.
  if (droppedForDevice) keepRun(null);
  String? toast;
  final done = await navigator.push<bool>(
    MaterialPageRoute<bool>(
      settings: const RouteSettings(name: '/find-level'),
      builder: (_) => V3RunPage(
        run: current,
        languageName: name,
        language: plan.language,
        shown: plan.shown,
        native: plan.native,
        cardOf: plan.card ?? plan.data.cardById,
        // A new run: "I do read it" skips the script check, "Check the
        // letters again" asks it again.
        restart: (start) {
          restarts++;
          currentStart = start;
          currentSeed = (seed + restarts * 7919) & 0x7fffffff;
          current = newRun(start: start, runSeed: currentSeed);
          return current;
        },
        onProgress: save,
        onTaken: review?.onTaken,
        places: review == null
            ? PathPlaces.of(state, code, native: native)
            : PathPlaces.none,
        // The skills the learner has in play that this phone cannot check.
        untested: <PlacementSkill>[
          for (final skill in pick.skills)
            if (!inPlay.contains(skill)) skill,
        ],
        lowers: lowers,
        onKeepOld: () {
          state.keepOldLevel(code);
          toast = l10n.findLevelToastOldKept(name);
        },
        // The outcome is written when Done is pressed, and the paused run
        // dropped once it is: a write that throws keeps the run to be
        // carried on.
        onFinish: (result, overrides) {
          // A re-check that placed nothing has nothing to put in place of
          // the old level: it is kept, and the toast says so.
          final placedAny =
              result.skills.any((s) => s.placed) || overrides.isNotEmpty;
          if (unconfirmed && !placedAny) {
            state.keepOldLevel(code);
            toast = l10n.findLevelToastOldKept(name);
            return;
          }
          final lower = lowers(result, overrides);
          state.logPlacementOutcome(
            code,
            current,
            result,
            profile,
            bandOfBuilt(built),
          );
          state.settings.setPlacementProfile(code, profile.version);
          state.writePlacementV3(
            code,
            plan,
            result,
            overrides: <PlacementSkill, int>{
              if (lower)
                for (final s in result.skills)
                  if (s.status == V3Status.needsScript) s.skill: 0,
              ...overrides,
            },
            native: native,
            recheck: unconfirmed || lower,
          );
          _noteLowerResult(state, code, plan, result, overrides);
          if (unconfirmed || lower) toast = l10n.findLevelToastNewSet(name);
        },
        recheck: unconfirmed
            ? FindLevelRecheck(
                before: before,
                onUse: () {},
                onKeep: () {
                  state.keepOldLevel(code);
                  toast = l10n.findLevelToastOldKept(name);
                },
              )
            : null,
      ),
    ),
  );
  if (done != true) return FindLevelEnd.cancelled;
  // A review test says it is finished on a page of its own.
  if (review == null && context.mounted) {
    showAppSnackBar(context, toast ?? l10n.languagesToastLevel(name));
  }
  return FindLevelEnd.done;
}

/// Asks before Beginner takes back what an earlier check credited.
Future<bool?> _confirmBeginner(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.findLevelBeginnerTitle(name)),
      content: Text(l10n.findLevelTakeBackBody),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          key: const ValueKey<String>('find-level-beginner-sure'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.placementStartAtBeginning),
        ),
      ],
    ),
  );
}

/// Keeps, for the language page, the first skill the check found lower than
/// the learner had said, so that it can offer both (wiki,
/// Plan-Language-Selection); clears what an earlier check left.
void _noteLowerResult(
  AppState state,
  String code,
  PlacementRunPlan plan,
  V3Result result,
  Map<PlacementSkill, int> overrides,
) {
  try {
    final kept = state.settings.languageLevelsOf(code);
    if (kept == null) return;
    final path = state.coursePathOf(code);
    final end = path?.milestoneIndex(Milestone.a1);
    int? a1;
    if (path != null && end != null) {
      final ids = <String>{
        for (final unit in path.plan.take(end + 1)) ...unit.decks,
      };
      a1 = plan.decks.where((e) => ids.contains(e.id)).length;
    }
    for (final found in result.skills) {
      final reached =
          overrides[found.skill] ?? (found.placed ? found.startUnit : null);
      if (reached == null) continue;
      // Read's and Write's levels say how well the letters are known, which
      // the check of the language's words does not find.
      final key = switch (found.skill) {
        PlacementSkill.hear => const SkillKey(SkillKind.hear),
        PlacementSkill.say => const SkillKey(SkillKind.speak),
        _ => null,
      };
      final said = key == null ? null : kept[key.id];
      if (key == null || said == null) continue;
      final level = levelOfCheck(reached, total: plan.decks.length, a1: a1);
      if (level < said) {
        state.settings.setLevelClash(code, (
          skill: key.id,
          said: said,
          found: level,
        ));
        return;
      }
    }
    state.settings.setLevelClash(code, null);
  } on Object catch (error) {
    state.log.warning('Find my level ($code): the level said: $error');
  }
}
