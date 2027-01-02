/// One language's page (wiki/Plan-Language-Selection.md, the mockup
/// `skills-practise`): a card for its skills spoken and one for each script's
/// letters, what explains its lessons, Find my level, the details, and
/// learning or stopping it. Every change is saved at once. Also the cards
/// alone, "Skills in X", in a sheet.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_skills.dart';
import '../../app/placement_recheck.dart';
import '../../app/review_tests.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/language_resources.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../core/placement/declaration_options.dart';
import '../../core/placement/placement_questions.dart' show PlacementSkill;
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/system_bar.dart';
import '../decks/path_parts.dart' show joinParts;
import '../downloads/download_text.dart';
import '../placement/added_course_offer.dart';
import '../placement/find_level_entry.dart';
import '../placement/find_level_flow.dart';
import '../placement/find_level_labels.dart';
import '../placement/path_places.dart';
import '../placement/skill_labels_line.dart';
import '../review/review_ask.dart';
import '../review/review_test_flow.dart';
import '../review/review_waiting.dart' show courseDownloadSize, courseOnPhone;
import 'explaining_sheets.dart';
import 'language_names.dart';
import 'language_skills_sheet.dart';
import 'language_views.dart';
import 'skill_checks.dart';
import 'skill_sliders.dart';
import '../../ui/widgets/fit_title.dart';

/// "Which script for X?": one of [language]'s scripts, or both of two, or
/// null when the sheet is left. [name] is the language's name as the page
/// calls it.
Future<Set<String>?> askScript(
  BuildContext context,
  SpokenLanguage language,
  String name,
) {
  final l10n = AppLocalizations.of(context)!;
  final scripts = language.scripts;
  // The app's language is known in its own script, so where it has one other,
  // that is what there is to learn.
  if (scripts.length == 2 &&
      language.code == Localizations.localeOf(context).languageCode) {
    return Future<Set<String>?>.value(<String>{scripts.last});
  }
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      Widget row(String key, String title, String? sub, Set<String> pick) =>
          GroupedTile(
            key: ValueKey<String>('script-$key'),
            title: title,
            subtitle: sub,
            onTap: () => Navigator.of(context).pop(pick),
          );
      return SingleChildScrollView(
        // Clear of the system navigation bar, which the sheet is drawn under.
        padding: const EdgeInsetsDirectional.fromSTEB(
          16,
          0,
          16,
          16,
        ).clearingSystemBar(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.scriptAsk(name),
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 12),
            GroupedList(
              children: <Widget>[
                for (final script in scripts)
                  if (language.ownNames[script] case final own?)
                    row(script, own, l10n.scriptNameOr(script, name), <String>{
                      script,
                    })
                  else
                    row(script, l10n.scriptNameOr(script, name), null, <String>{
                      script,
                    }),
                if (scripts.length == 2)
                  row('both', l10n.scriptBoth, null, scripts.toSet()),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.scriptLater,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Opens [view]'s page over [context]'s screen: [all] names the languages
/// that explain and are explained. Closing it asks the reviewing question,
/// where it gave the first course to review.
Future<void> showLanguagePage(
  BuildContext context,
  List<SpokenLanguage> all,
  LanguageView view,
) => askAfterLanguages(
  context,
  () => Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: '/languages/${view.code}'),
      builder: (_) => LanguagePage(view: view, all: all),
    ),
  ),
  justSaved: view.code,
  all: all,
);

/// The sliders of [view]'s skills in a sheet of their own, "Skills in X".
/// Closing it asks the reviewing question, as the page does.
Future<void> showSkillsSliders(
  BuildContext context,
  List<SpokenLanguage> all,
  LanguageView view,
) => askAfterLanguages(
  context,
  () => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SkillsSlidersSheet(view: view, all: all),
  ),
  justSaved: view.code,
  all: all,
);

/// Moving a language's skills and saving what was said, for the page and the
/// sheet of its sliders.
mixin _SkillMoves<T extends StatefulWidget> on State<T> {
  LanguageView get view;
  List<SpokenLanguage> get all;

  AppState get state => AppScope.read(context);
  SpokenLanguage get language => view.language;
  String get code => view.code;
  List<SkillKey> get shape => state.skillShape(language);

  /// The skills lessons took up that the phone has not been checked for.
  final Set<SkillKey> pending = <SkillKey>{};

  /// Whether [language] is a course: lessons take it, even with every switch
  /// off, as Settings can leave it.
  bool isCourse(LanguageStanding standing) =>
      standing.practised.isNotEmpty ||
      (state.learningCodes.contains(code) && !state.isWhollyLocked(language));

  Future<void> moveSkill(SkillKey key, int stop) async {
    if (state.lockedKeys(language).contains(key)) return;
    final standing = state.standingOf(language);
    final course = isCourse(standing);
    final result = standing.moved(key, stop, shape: shape);
    final next = result.standing;
    final moved = next.changedFrom(standing);
    if (moved.isEmpty) return;
    final turnedOn = next.practised.difference(standing.practised);
    if (!await saveStanding(next) || !mounted) return;
    // A level said by hand answers what a check found.
    state.settings.setLevelClash(code, null);
    state.haptics.select();
    announceLinked(
      context,
      <SkillKey>[
        for (final k in moved)
          if (k != key) k,
      ],
      standing: next,
      shape: shape,
      course: course,
      language: view.nameIn(AppLocalizations.of(context)!),
      notation: language.isNotation,
    );
    if (result.keptOn) {
      // "Know it" left the only skill of lessons in them.
      state.haptics.error();
      showAppSnackBar(context, AppLocalizations.of(context)!.skillsKeptOn);
    }
    setState(() {
      pending.removeWhere((k) => !next.practises(k));
      pending.addAll(turnedOn.where((k) => skillNeedsCheck(state, view, k)));
    });
  }

  /// Turns lessons' practice of [key] on or off, as its switch says; they keep
  /// at least one skill.
  void flipSkill(SkillKey key) {
    final standing = state.standingOf(language);
    final result = standing.flipped(key, held: state.heldKeys(language));
    if (result.refused) {
      state.haptics.error();
      showAppSnackBar(context, AppLocalizations.of(context)!.skillsNeedOne);
      return;
    }
    final next = result.standing;
    // An Undo still showing would take this change back with its own.
    hideAppSnackBar();
    state.applyStanding(language, next);
    final on = next.practises(key);
    state.haptics.toggle(on);
    setState(() {
      pending.removeWhere((k) => !next.practises(k));
      if (on && skillNeedsCheck(state, view, key)) pending.add(key);
    });
  }

  /// Saves [next]. Where it takes the reading of a language that explains
  /// lessons below "I get by", asks first whether they move; false when that
  /// was dismissed, and nothing is saved.
  Future<bool> saveStanding(LanguageStanding next) async {
    final before = state.standingOf(language);
    final read = state.readKeyOf(language);
    ExplainingMove? move;
    var move_ = false;
    if (read != null && next.level(read) < before.level(read)) {
      move = state.explainingMoveFor(code, next.level(read));
      if (move != null) {
        final answer = await askExplainingMove(
          context,
          state,
          all,
          move,
          level: next.level(read),
        );
        if (answer == null || !mounted) return false;
        move_ = answer;
      }
    }
    // An Undo still showing would take this change back with its own, when
    // it was made without a tap, as a screen reader makes it.
    hideAppSnackBar();
    state.applyStanding(language, next);
    if (move != null && move_) state.applyExplainingMove(move);
    return true;
  }

  /// "Test the sound" or "Check the script", while one is owed.
  Widget? checkButton(AppLocalizations l10n) {
    if (pending.isEmpty) return null;
    final sound = pending.any((key) => !key.kind.isScript);
    return FilledButton.tonal(
      key: const ValueKey<String>('languages-check'),
      onPressed: _runChecks,
      child: Text(
        sound ? l10n.languagesTestSound : l10n.languagesCheckScript,
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<void> _runChecks() => runChecks(
    checksOwed(pending.toList()),
    (check) => switch (check) {
      SoundCheck() => runSoundCheck(context, state, view),
      ScriptCheck(:final script) => runScriptCheck(
        context,
        state,
        view,
        script,
      ),
    },
    // A check that failed or was dismissed is skipped, not owed: the font
    // check is offered again where a deck is opened.
    (check, _) => setState(
      () => pending.removeWhere(
        (k) => switch (check) {
          SoundCheck() => !k.kind.isScript,
          ScriptCheck(:final script) => k.script == script,
        },
      ),
    ),
    stop: () => !mounted,
  );

  /// The language's skill cards, with their switches where it is a course.
  Widget sliders(AppLocalizations l10n, LanguageStanding standing) =>
      SkillSliders(
        standing: standing,
        shape: shape,
        course: isCourse(standing),
        language: view.nameIn(l10n),
        notation: language.isNotation,
        facts: SkillFacts.of(state, language),
        onSet: moveSkill,
        onFlip: flipSkill,
      );

  /// What the cards are for, over them where they have switches.
  Widget intro(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Text(
      l10n.skillsIntro,
      style: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key, required this.view, required this.all});

  final LanguageView view;

  /// The catalog of languages.
  final List<SpokenLanguage> all;

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage>
    with _SkillMoves<LanguagePage> {
  @override
  LanguageView get view => widget.view;

  @override
  List<SpokenLanguage> get all => widget.all;

  /// Where else to learn the language, once its file is read.
  List<LanguageResource> _found = const <LanguageResource>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_readResources());
  }

  Future<void> _readResources() async {
    final found = await AppScope.read(context).deckDownloads
        ?.resourcesFor(code);
    if (mounted && found != null && !identical(found, _found)) {
      setState(() => _found = found);
    }
  }

  /// How many levels of the course are written to their end.
  int get _builtLevel =>
      view.course
          ?.progressFor(
            state.settings.spokenLanguages,
            native: state.courseNative(code),
          )
          ?.builtLevel ??
      0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        app.settings,
        app.deckDownloads,
      ]),
      builder: (context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final standing = state.standingOf(language);
    final learning = isCourse(standing);
    final listed = state.listsLanguage(language);
    final name = view.nameIn(l10n);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final downloads = state.deckDownloads;
    final download = downloads?.progressOf(code);
    final hasDecks = downloads?.hasDecks(code) ?? false;
    final read = state.readKeyOf(language);
    final canExplain =
        !language.isNotation &&
        !language.isSign &&
        read != null &&
        code != state.appLanguageCode &&
        _teaches();
    final spoken = state.settings.spokenLanguages;
    final soleSpoken = spoken.length == 1 && spoken.first == code;
    final pendingDecks =
        hasDecks &&
        !learning &&
        state.settings.languageSkillsOf(code) != null &&
        !state.reviewsLanguage(code);
    final use = learning ? state.courseNative(code) : null;
    final clash = state.settings.levelClashOf(code);
    final why = _why(l10n);

    final rows = <Widget>[
      if (learning &&
          view.canLearn &&
          !language.isNotation &&
          // Below A1 no placement is offered (owner, 2026-11-05).
          _builtLevel >= builtA1)
        _levelRow(l10n),
      if (learning || hasDecks)
        GroupedTile(
          key: const ValueKey<String>('languages-details'),
          leading: const Icon(Icons.tune),
          title: l10n.moreDetails,
          trailing: const Icon(Icons.chevron_right),
          onTap: _details,
        ),
      if (learning)
        GroupedTile(
          key: const ValueKey<String>('languages-stop'),
          leading: const Icon(Icons.delete_outline),
          title: l10n.stopLearning,
          subtitle: l10n.stopBody,
          onTap: _stop,
        ),
      if (!learning && view.canLearn && !state.isWhollyLocked(language))
        GroupedTile(
          key: const ValueKey<String>('languages-learn'),
          leading: const Icon(Icons.add),
          title: l10n.learnNamed(name),
          onTap: _learn,
        ),
      if (!learning && listed && code != state.appLanguageCode && !soleSpoken)
        GroupedTile(
          key: const ValueKey<String>('languages-forget'),
          leading: const Icon(Icons.close),
          title: l10n.forgetRow,
          onTap: _forget,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: FitTitle(
          // A course by its title; a language known by what the app calls it.
          // The app's language in two scripts is named in both, as one of
          // them is known here.
          learning
              ? code == state.appLanguageCode && language.scripts.length > 1
                    ? languageTitle(
                        l10n,
                        language,
                        LanguageStanding(practised: shape.toSet()),
                        view.nameIn(l10n),
                      )
                    : courseTitle(l10n, state, all, code)
              : shippedName(code) ??
                    languageTitle(l10n, language, standing, view.nameIn(l10n)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: <Widget>[
            // A check's finding is not offered for a locked skill.
            if (clash != null &&
                !state
                    .lockedKeys(language)
                    .contains(SkillKey.parse(clash.skill)))
              ..._clash(l10n, standing, clash),
            if (learning && use != null) ...<Widget>[
              GroupedList(children: <Widget>[_explainedRow(l10n, use)]),
              ..._waiting(l10n),
              const SizedBox(height: 16),
            ],
            if (!listed) _Note(text: l10n.notSaved),
            if (!view.canLearn && view.needsApp == null && view.course == null)
              _Note(text: l10n.languagesNoCourseNote(name)),
            if (pendingDecks) _Note(text: l10n.languagesDecksRemoved),
            if (download != null) ...<Widget>[
              LinearProgressIndicator(
                value: download.total == 0
                    ? null
                    : download.done / download.total,
              ),
              const SizedBox(height: 12),
            ],
            Semantics(
              header: true,
              child: Text(
                learning ? l10n.skillsHeading : l10n.levelHow,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            if (why != null) ...<Widget>[why, const SizedBox(height: 8)],
            if (learning) ...<Widget>[intro(l10n), const SizedBox(height: 12)],
            sliders(l10n, standing),
            if (!learning && canExplain) ...<Widget>[
              const SizedBox(height: 8),
              Text(l10n.levelReadHint, style: muted),
            ],
            if (learning && _startsWithScript(standing)) ...<Widget>[
              const SizedBox(height: 8),
              Text(l10n.startsWithScript, style: muted),
            ],
            if (checkButton(l10n) case final button?) ...<Widget>[
              const SizedBox(height: 12),
              button,
            ],
            if (rows.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              GroupedList(children: rows),
            ],
            if (!learning) ..._reviewTest(l10n, name),
            ..._resources(l10n, name, learning),
          ],
        ),
      ),
    );
  }

  /// On a known language's page, where the person can review a course of it
  /// that has a test: the row that takes it, with when it was taken, or what
  /// will download (wiki/Plan-Onboarding.md, section 7). It stays after the
  /// code.
  List<Widget> _reviewTest(AppLocalizations l10n, String name) {
    final course = state.reviewTestOf(code);
    if (course == null) return const <Widget>[];
    final taken = state.settings.reviewTests[code];
    return <Widget>[
      const SizedBox(height: 16),
      GroupedList(
        children: <Widget>[
          GroupedTile(
            key: const ValueKey<String>('languages-review-test'),
            leading: const Icon(Icons.rate_review_outlined),
            title: l10n.reviewTestRow(name),
            subtitle: taken != null
                ? l10n.reviewTestTakenOn(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(taken.day),
                  )
                : joinParts(l10n, <String>[
                    l10n.reviewTestNotTaken,
                    if (!courseOnPhone(state, course))
                      l10n.setupSize(
                        formatSize(l10n, courseDownloadSize(state, course)),
                      ),
                  ]),
            subtitleMaxLines: 2,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => takeReviewTest(context, state, course),
          ),
        ],
      ),
    ];
  }

  /// Where else to learn the language (#832), under the details: a line and a
  /// button for each resource. The learner of a language learned can hide one
  /// for good.
  List<Widget> _resources(AppLocalizations l10n, String name, bool learning) {
    final shown = <LanguageResource>[
      for (final r in _found)
        if (!state.settings.hiddenResources.contains(r.id)) r,
    ];
    if (shown.isEmpty) return const <Widget>[];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return <Widget>[
      const SizedBox(height: 16),
      Material(
        key: const ValueKey<String>('sheet-resources'),
        color: scheme.surfaceContainerLow,
        shape: AppCards.shape(scheme),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  l10n.resourceTitle(name),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              for (final r in shown) ...<Widget>[
                const SizedBox(height: 8),
                Text(r.why, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.tonal(
                      key: ValueKey<String>('sheet-resource-${r.id}'),
                      onPressed: () => openLink(
                        context,
                        r.url,
                        copied: l10n.resourceLinkCopied,
                      ),
                      child: Text(l10n.resourceVisit(r.name)),
                    ),
                    if (learning)
                      TextButton(
                        key: ValueKey<String>('sheet-resource-hide-${r.id}'),
                        onPressed: () => state.settings.hideResource(r.id),
                        child: Text(l10n.resourceHide),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  /// Whether some course is explained in this language.
  bool _teaches() =>
      state.explainingCounts().containsKey(code) ||
      (state.deckDownloads?.index?.languages.any(
            (l) => l.natives.any((n) => n.code == code),
          ) ??
          false);

  /// Speaks it, cannot read its script: lessons start with the letters. Not
  /// said of English, whose card says it, nor of Latin letters.
  bool _startsWithScript(LanguageStanding standing) {
    if (code == englishCode) return false;
    final locked = state.lockedKeys(language);
    final read = shape
        .where((k) => k.kind == SkillKind.read && !locked.contains(k))
        .firstOrNull;
    return read != null &&
        read.script != latinScript &&
        standing.level(const SkillKey(SkillKind.speak)) >= SkillLevel.getBy &&
        standing.level(read) < SkillLevel.getBy;
  }

  /// On the page of the app's own language, why its locked sliders do not
  /// move.
  Widget? _why(AppLocalizations l10n) {
    if (code != state.appLanguageCode) return null;
    final untaught = state.untaughtKeys(language);
    if (untaught.isEmpty) return null;
    final script = untaught
        .where((k) => k.kind == SkillKind.read)
        .firstOrNull
        ?.script;
    // Where a second script is left to learn, the line names the known one.
    final text = untaught.length == shape.length || script == null
        ? l10n.skillsWhyLocked(l10n.localeOwnName)
        : l10n.skillsWhyLockedScript(
            l10n.localeOwnName,
            l10n.scriptNameOr(script, view.nameIn(l10n)),
          );
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: <Widget>[
        Icon(Icons.lock, size: 20, color: color),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium!.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  Widget _explainedRow(AppLocalizations l10n, String use) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final why = explainWhyLine(l10n, state, all, code, use);
    return MergeSemantics(
      child: Semantics(
        button: true,
        // hint-ok: shows text
        child: InkWell(
          key: const ValueKey<String>('languages-explained'),
          onTap: () {
            showCourseExplainSheet(context, all: all, course: code);
            state.haptics.tap();
          },
          child: Padding(
            padding: GroupedTile.defaultPadding,
            child: Row(
              children: <Widget>[
                Icon(Icons.school_outlined, color: scheme.onSurfaceVariant),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.explainedIn, style: small),
                      Text(
                        explainerName(state, all, use),
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (why.isNotEmpty) Text(why, style: small),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// While the course waits for the language chosen to download
  /// (ADR-0064): what it changes to and how much is left, why the last try
  /// failed, Try again, and Keep for the language it is in.
  List<Widget> _waiting(AppLocalizations l10n) {
    final next = state.settings.courseNext(code);
    final use = state.settings.courseUse(code);
    final downloads = state.deckDownloads;
    if (next == null || use == null || downloads == null) {
      return const <Widget>[];
    }
    final bytes = downloads
        .missingIn(code, state.courseChain(code, next))
        .fold(0, (sum, file) => sum + file.size);
    final failure = downloads.failureOf(code);
    return <Widget>[
      const SizedBox(height: 8),
      _Note(
        text: l10n.explainWaiting(
          explainerName(state, all, next),
          formatSize(l10n, bytes),
        ),
      ),
      if (failure != null) _Note(text: downloadFailureText(l10n, failure)),
      Wrap(
        spacing: 8,
        children: <Widget>[
          if (!downloads.hasJob(code))
            TextButton(
              onPressed: () => unawaited(_fetchWaiting(downloads)),
              child: Text(l10n.commonRetry),
            ),
          TextButton(
            onPressed: () => state.chooseNative(code, use),
            child: Text(l10n.explainKeep(explainerName(state, all, use))),
          ),
        ],
      ),
    ];
  }

  /// "Try again" for the language the course waits for.
  Future<void> _fetchWaiting(DeckDownloads downloads) async {
    await downloads.downloadRest(code, state.settings.spokenLanguages);
    await state.settleDownloads();
  }

  /// A check found a skill lower than said: both, and which to keep.
  List<Widget> _clash(
    AppLocalizations l10n,
    LanguageStanding standing,
    LevelClash clash,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final key = SkillKey.parse(clash.skill);
    // A check finds how much of the language is known, never how well its
    // letters are, so Read and Write are never offered.
    if (key == null || key.kind.isScript) return const <Widget>[];
    final ink = scheme.onSecondaryContainer;
    return <Widget>[
      Material(
        key: const ValueKey<String>('languages-clash'),
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                skillSliderName(
                  l10n,
                  key,
                  shape: shape,
                  language: view.nameIn(l10n),
                  notation: language.isNotation,
                ),
                style: theme.textTheme.titleSmall!.copyWith(color: ink),
              ),
              Text(
                l10n.clashBody(
                  levelName(l10n, clash.said),
                  levelName(l10n, clash.found),
                ),
                style: theme.textTheme.bodyMedium!.copyWith(color: ink),
              ),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: ink),
                    onPressed: () => _useCheck(key, clash.found),
                    child: Text(l10n.clashUse),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: ink),
                    onPressed: () {
                      state.settings.setLevelClash(code, null);
                      state.haptics.tap();
                    },
                    child: Text(l10n.clashKeep),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  Future<void> _useCheck(SkillKey key, int found) async {
    final next = state.standingOf(language).withLevel(key, found, shape: shape);
    if (!await saveStanding(next) || !mounted) return;
    state.settings.setLevelClash(code, null);
    state.haptics.confirm();
  }

  Widget _levelRow(AppLocalizations l10n) {
    final found = state.levelFound(code);
    // A level an earlier version found, which the learner has not confirmed
    // (wiki, Plan-Placement-V2, point 17.5).
    final again = state.unconfirmedMomentsOf(code).isNotEmpty;
    return GroupedTile(
      key: const ValueKey<String>('languages-level'),
      leading: const Icon(Icons.show_chart),
      title: again
          ? l10n.languagesCheckAgain
          : found
          ? l10n.languagesFitMyLevel
          : l10n.languagesFindLevel,
      subtitle: again
          ? l10n.languagesCheckAgainSub
          : found
          ? _levelFoundText(l10n)
          : l10n.checkSub,
      trailing: const Icon(Icons.chevron_right),
      onTap: _findLevel,
    );
  }

  /// What the last level check found, a word skill at a time, and the word
  /// skills it did not test. The older check, which kept no result, credited
  /// all four.
  String _levelFoundText(AppLocalizations l10n) {
    final settings = state.settings;
    final ranges = settings.placementRangesOf(code);
    final labels = settings.skillLabelsOf(code);
    final verified = settings.verifiedSkillsOf(code);
    if (ranges.isEmpty && labels.isEmpty && verified.isEmpty) {
      return l10n.languagesLevelFoundSub;
    }
    // Where the result starts on the path; only asked for with a result.
    PathPlaces places() =>
        PathPlaces.of(state, code, native: state.courseNative(code));
    final found = <String>[];
    final untested = <String>[];
    for (final (skill, kind) in const <(PlacementSkill, SkillKind)>[
      (PlacementSkill.read, SkillKind.read),
      (PlacementSkill.write, SkillKind.write),
      (PlacementSkill.hear, SkillKind.hear),
      (PlacementSkill.say, SkillKind.speak),
    ]) {
      if (!shape.any((key) => key.kind == kind)) continue;
      final name = findLevelSkillName(l10n, skill);
      final label = placedLabelsOf(settings, code, <PlacementSkill>[skill]);
      if (label.isEmpty) {
        untested.add(name);
      } else {
        found.add(
          l10n.findLevelSheetLabel(
            name,
            switch (ranges[skill.name]) {
                  final range? when !verified.contains(skill.name) =>
                    findLevelPlace(l10n, places(), range.start),
                  _ => null,
                } ??
                findLevelLabelName(l10n, label.values.single),
          ),
        );
      }
    }
    return <String>[
      if (found.isNotEmpty) found.join(', '),
      if (untested.isNotEmpty)
        l10n.languagesLevelNotTested(untested.join(', ')),
    ].join('\n');
  }

  /// Find my level (owner, 2026-11-05): a language whose decks are not all on
  /// the phone is downloaded first, then the run opens, asking only about
  /// what lessons practise. Where a level of that is known already, the run
  /// starts from it; else the learner is asked.
  Future<void> _findLevel() async {
    if (!await downloadForLevel(context, state, code)) return;
    if (!mounted) return;
    final standing = state.standingOf(language);
    final built = _builtLevel;
    // Read's and Write's levels say how well the letters are known, not the
    // language, so they declare nothing.
    final top = standing.practised
        .where((key) => !key.kind.isScript)
        .map(standing.level)
        .fold(0, math.max);
    await startFindLevel(
      context,
      state: state,
      code: code,
      name: view.nameIn(AppLocalizations.of(context)!),
      built: built,
      skills: LanguageSkills(<SkillKey, SkillState>{
        for (final key in standing.practised) key: SkillState.learn,
      }),
      shape: shape,
      declared: declarationForLevel(top, declarationOptionsFor(built)),
    );
    if (mounted) setState(() {});
  }

  /// The details, leaving the page when deleting there took the language off
  /// the list.
  Future<void> _details() async {
    final listed = state.listsLanguage(language);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LanguageSkillsSheet(
        view: view,
        details: true,
        names: <String, String>{for (final l in all) l.code: l.name},
      ),
    );
    if (mounted && listed && !state.listsLanguage(language)) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _learn() async {
    final l10n = AppLocalizations.of(context)!;
    Set<String>? scripts;
    // Kana and Han are written together; other scripts are a choice, unless
    // what was practised before comes back.
    if (language.scripts.length > 1 &&
        code != 'ja' &&
        state.settings.stoppedSkillsOf(code).isEmpty) {
      scripts = await askScript(context, language, view.nameIn(l10n));
      if (scripts == null || !mounted) return;
    }
    final download = needsLanguageDownload(state, view);
    if (download && !await confirmLanguageDownload(context, view)) return;
    if (!mounted) return;
    state.learnLanguage(language, scripts: scripts);
    if (state.deckDownloads != null) {
      unawaited(state.downloadLanguage(code));
    }
    state.haptics.confirm();
    showAppSnackBar(context, l10n.languagesToastAdded(view.nameIn(l10n)));
    setState(() {
      pending.addAll(
        state
            .standingOf(language)
            .practised
            .where((k) => skillNeedsCheck(state, view, k)),
      );
    });
    await offerLevelForAddedCourse(context, code);
  }

  /// Stop learning: the levels stay, and Undo puts the lessons back.
  void _stop() {
    final l10n = AppLocalizations.of(context)!;
    final name = view.nameIn(l10n);
    final undo = state.languageUndo();
    state.stopLearning(language);
    final kept = state
        .standingOf(language)
        .levels
        .values
        .any((level) => level >= SkillLevel.getBy);
    state.haptics.danger();
    showAppSnackBar(
      context,
      kept
          ? '${l10n.stoppedToast(name)} ${l10n.stoppedKept}'
          : l10n.stoppedToast(name),
      actionLabel: l10n.commonUndo,
      onAction: undo,
    );
    Navigator.of(context).pop();
  }

  /// Remove from languages I know, asking first where it explains lessons.
  Future<void> _forget() async {
    final l10n = AppLocalizations.of(context)!;
    final move = state.explainingMoveFor(code, null);
    var move_ = false;
    if (move != null) {
      final answer = await askExplainingMove(context, state, all, move);
      if (answer == null || !mounted) return;
      move_ = answer;
    }
    final undo = state.languageUndo();
    state.forgetLanguage(language);
    if (move != null && move_) state.applyExplainingMove(move);
    state.haptics.danger();
    showAppSnackBar(
      context,
      l10n.forgotToast(view.nameIn(l10n)),
      actionLabel: l10n.commonUndo,
      onAction: undo,
    );
    Navigator.of(context).pop();
  }
}

/// "Skills in X": the skill cards alone.
class SkillsSlidersSheet extends StatefulWidget {
  const SkillsSlidersSheet({super.key, required this.view, required this.all});

  final LanguageView view;
  final List<SpokenLanguage> all;

  @override
  State<SkillsSlidersSheet> createState() => _SkillsSlidersSheetState();
}

class _SkillsSlidersSheetState extends State<SkillsSlidersSheet>
    with _SkillMoves<SkillsSlidersSheet> {
  @override
  LanguageView get view => widget.view;

  @override
  List<SpokenLanguage> get all => widget.all;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: app.settings,
      builder: (context, _) => SingleChildScrollView(
        // Clear of the system navigation bar, which the sheet is drawn under.
        padding: const EdgeInsetsDirectional.fromSTEB(
          16,
          0,
          16,
          16,
        ).clearingSystemBar(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.skillsSheetTitle(
                          courseTitle(l10n, state, all, code),
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey<String>('sheet-close'),
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (isCourse(state.standingOf(language))) ...<Widget>[
              intro(l10n),
              const SizedBox(height: 12),
            ],
            sliders(l10n, state.standingOf(language)),
            if (checkButton(l10n) case final button?) ...<Widget>[
              const SizedBox(height: 12),
              button,
            ],
          ],
        ),
      ),
    );
  }
}

/// A line that says something about the language, with its mark.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
