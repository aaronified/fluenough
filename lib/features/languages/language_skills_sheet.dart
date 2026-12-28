import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_data_deletion.dart';
import '../../app/language_offer.dart';
import '../../app/language_skills.dart';
import '../../app/placement_recheck.dart';
import '../../app/review_tests.dart';
import '../../core/data/spoken_languages.dart' show SpokenLanguage;
import '../../core/decks/culture_options.dart';
import '../../core/decks/language_catalog.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/hint.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/download_text.dart';
import '../placement/course_line.dart';
import '../placement/language_row.dart';
import '../placement/placed_review_choice.dart';
import '../review/review_course_actions.dart' show reviewForCheckLine;
import '../review/review_test_flow.dart';
import 'delete_language_data_dialog.dart';
import 'language_views.dart';
import 'pictures_download_tile.dart';
import 'skill_checks.dart';
import 'skill_widgets.dart';
import 'verification_mark.dart';

/// A language's skills as the setup asks for them: its dialect and one pill
/// for each skill (Speak and Hear, then Read and Write for each script) that
/// cycles Leave, Know, Learn. A skill changed to Learn leaves the bottom
/// button testing the sound, or whether the script shows on the phone, first.
/// Nothing is saved: the skills are handed to [onSet] by "Add" (a [draft])
/// or "Done" (a language already chosen, with its [initial] skills), because
/// nothing reaches the settings before the last step of the first launch
/// (owner, 2026-11-01).
///
/// With [details], what the language page puts behind "Minutes a day,
/// dialect, details, delete data" (#907): the course's numbers, the placed
/// words, the minutes a day and the culture options, and deleting its data.
class LanguageSkillsSheet extends StatefulWidget {
  const LanguageSkillsSheet({
    super.key,
    required this.view,
    this.draft = false,
    this.others = const <String, LanguageSkills>{},
    this.names = const <String, String>{},
    this.initial,
    this.onSet,
    this.details = false,
  }) : assert(details || onSet != null);

  final LanguageView view;

  /// A language being added: what is not known already starts at Learn,
  /// since it was picked under "What do you want to learn?" (#2427).
  final bool draft;

  /// With [onSet] and no [draft], the skills the language has so far.
  final LanguageSkills? initial;

  /// The first launch: called with the skills when the sheet is confirmed.
  final ValueChanged<LanguageSkills>? onSet;

  /// The skills of the languages already chosen, by name, for a draft: a
  /// script known there starts as Know here.
  final Map<String, LanguageSkills> others;

  /// Language names by code.
  final Map<String, String> names;

  /// The details of a language already on the page, with no skills.
  final bool details;

  @override
  State<LanguageSkillsSheet> createState() => _LanguageSkillsSheetState();
}

class _LanguageSkillsSheetState extends State<LanguageSkillsSheet> {
  late final AppState _state;
  late LanguageSkills _skills;
  final Set<SkillKey> _pending = <SkillKey>{};
  Map<SkillKey, String> _auto = const <SkillKey, String>{};
  bool _busy = false;

  LanguageView get _view => widget.view;

  /// Whether this is the setup's pills: the answers are kept until its last
  /// step, and nothing is saved from here.
  bool get _isDraft => !widget.details;
  String get _code => _view.code;
  List<SkillKey> get _shape => _state.skillShape(_view.language);
  List<String> get _scripts => _state.skillScripts(_view.language);

  /// The language's name in the interface language, and its title.
  String _name = '';
  String _title = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context)!;
    _name = _view.nameIn(l10n);
    _title = _view.titleIn(l10n);
  }

  @override
  void initState() {
    super.initState();
    _state = AppScope.read(context);
    if (widget.draft) {
      _auto = autoKnownFrom(scripts: _scripts, others: widget.others);
      _skills = LanguageSkills(<SkillKey, SkillState>{
        for (final key in _auto.keys) key: SkillState.know,
      });
      if (_view.canLearn) _skills = _skills.learningTheRest(_shape);
      _pending.addAll(
        _skills.held.where(
          (key) =>
              _skills.stateOf(key) == SkillState.learn &&
              skillNeedsCheck(_state, _view, key),
        ),
      );
    } else if (widget.initial case final initial?) {
      _skills = initial;
    } else {
      _skills = _state.skillsOf(_view.language);
    }
  }

  /// Whether [script] (null: speaking and listening) is locked: the app's
  /// language in its own script.
  bool _locked([String? script]) => _state.isLocked(_view.language, script);

  bool _covers([String? script]) => levelCovers(
    levelFound: _state.levelFound(_code),
    taught: _view.canLearn,
    locked: _locked(script),
  );

  void _toast(String message) => showAppSnackBar(context, message);

  /// A tap on the Spoken pill: Speak and Hear together (Leave, Learn, Hear,
  /// Hear and Speak).
  void _cycleSpoken() {
    final l10n = AppLocalizations.of(context)!;
    final next = _skills.cycledSpoken(canLearn: _view.canLearn);
    _change(
      next,
      const <SkillKey>[SkillKey(SkillKind.speak), SkillKey(SkillKind.hear)],
      name: _name,
      skill: next.spokenLevel == SpokenLevel.hear
          ? l10n.languagesToastPhraseHear
          : l10n.languagesToastPhraseSpoken,
      state: _stateOf(next.spokenLevel),
      mark: spokenMarkOf(
        next.spokenLevel,
        covered: next.spokenLevel.isKnow && _covers(),
      ),
      toLearn: next.spokenLevel == SpokenLevel.learn,
    );
  }

  /// A tap on a script's pill: its Read and Write together (Leave, Learn,
  /// Read, Read and Write).
  void _cycleScript(String script) {
    final l10n = AppLocalizations.of(context)!;
    final next = _skills.cycledScript(
      script,
      canLearn: _view.canLearn,
      canWrite: _view.language.typed,
    );
    final scriptName = l10n.scriptNameOr(script, _name);
    _change(
      next,
      _skills.keysOfScript(script),
      name: _name,
      skill: next.scriptLevelOf(script) == ScriptLevel.read
          ? l10n.languagesToastPhraseRead(scriptName)
          : l10n.languagesToastPhraseScript(scriptName),
      state: _stateOf(next.scriptLevelOf(script)),
      mark: scriptMarkOf(
        next.scriptLevelOf(script),
        covered: next.scriptLevelOf(script).isKnow && _covers(script),
      ),
      toLearn: next.scriptLevelOf(script) == ScriptLevel.learn,
    );
  }

  /// A tap on the Gestures pill: Leave, Know, Learn, Leave (Learn skipped
  /// where there are no decks to learn).
  void _cycleGesture() {
    final l10n = AppLocalizations.of(context)!;
    const key = SkillKey(SkillKind.gesture);
    final next = _skills.cycled(key, canLearn: _view.canLearn);
    final level = next.stateOf(key);
    _change(
      next,
      const <SkillKey>[key],
      name: _name,
      skill: l10n.languagesToastPhraseGestures,
      state: level,
      mark: markOf(level, covered: level == SkillState.know && _covers()),
      toLearn: level == SkillState.learn,
    );
  }

  /// What a pill's level means for its toast: learning, already known, or
  /// neither (the levels Hear, Hear and Speak, Read and Read and Write are
  /// all Know).
  SkillState _stateOf(Enum level) => switch (level) {
    SpokenLevel.learn || ScriptLevel.learn => SkillState.learn,
    SpokenLevel.leave || ScriptLevel.leave => SkillState.leave,
    _ => SkillState.know,
  };

  void _change(
    LanguageSkills next,
    List<SkillKey> keys, {
    required String name,
    required String skill,
    required SkillState state,
    required SkillMark mark,
    required bool toLearn,
  }) {
    setState(() {
      _skills = next;
      for (final key in keys) {
        toLearn && skillNeedsCheck(_state, _view, key)
            ? _pending.add(key)
            : _pending.remove(key);
      }
      _auto = <SkillKey, String>{
        for (final e in _auto.entries)
          if (!keys.contains(e.key)) e.key: e.value,
      };
    });
    // The pill has landed: the feel is the mark it now draws.
    _state.haptics.pill(mark);
    _toast(
      AppLocalizations.of(context)!
          .languagesToastSkill(name, skill, state.name),
    );
  }

  // ---------------------------------------------------------------------------
  // The checks

  Future<void> _runChecks() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await runChecks(
        checksOwed(_pending.toList()),
        (check) => switch (check) {
          SoundCheck() => runSoundCheck(context, _state, _view),
          ScriptCheck(:final script) => runScriptCheck(
            context,
            _state,
            _view,
            script,
          ),
        },
        // A check that failed or was dismissed ("Later", Close) is skipped,
        // not owed: it never blocks adding or saving the language, and the
        // font check is offered again where a deck is opened.
        (check, _) => setState(() {
          _pending.removeWhere(
            (k) => switch (check) {
              SoundCheck() => !k.kind.isScript,
              ScriptCheck(:final script) => k.script == script,
            },
          );
        }),
        stop: () => !mounted,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    // The button said "and add": whatever the checks found, a second tap is
    // not asked for.
    if (mounted && widget.draft) _commit();
  }

  /// What the bottom button does, in words (#2433).
  String _buttonLabel(AppLocalizations l10n) {
    if (_pending.isNotEmpty) {
      final sound = _pending.any((key) => !key.kind.isScript);
      return widget.draft
          ? (sound ? l10n.languagesTestSoundAdd : l10n.languagesCheckScriptAdd)
          : (sound ? l10n.languagesTestSound : l10n.languagesCheckScript);
    }
    if (!widget.draft) return l10n.languagesDone;
    return _skills.isAllLeave
        ? l10n.languagesSetOne
        : l10n.languagesAddLanguage(_name);
  }

  // ---------------------------------------------------------------------------
  // The rest

  void _commit() {
    widget.onSet!(_skills);
    Navigator.of(context).pop(true);
  }

  void _minutes(int direction) {
    final l10n = AppLocalizations.of(context)!;
    final settings = _state.settings;
    final now = settings.dailyMinutesFor(_code);
    final next = stepMinutes(now, direction);
    if (next == now) return;
    settings.setDailyMinutes(_code, next);
    _toast(l10n.languagesToastMinutes(_name, next));
  }

  Future<void> _checkUpdates() async {
    final l10n = AppLocalizations.of(context)!;
    final downloads = _state.deckDownloads;
    if (downloads == null) return;
    _toast(l10n.languagesToastChecking(_name));
    await downloads.checkForUpdates(
      _state.settings.spokenLanguages,
      force: true,
    );
    if (!mounted) return;
    _toast(
      downloads.indexStatus == IndexStatus.failed
          ? l10n.languagesToastCheckFailed(_name)
          : downloads.updates.containsKey(_code)
          ? l10n.languagesToastUpdate(_name)
          : l10n.languagesToastUpToDate(_name),
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDeleteLanguageDataDialog(
      context,
      name: _name,
      today: _state.now(),
    );
    if (choice == null || !mounted) return;
    try {
      // The backup is kept first, inside: if it fails nothing has changed.
      await _state.deleteLanguageData(_code, choice.data);
    } on Object {
      _state.haptics.error();
      if (mounted) _toast(l10n.languagesDeleteFailed);
      return;
    }
    var next = _skills;
    if (choice.decks) {
      // Lessons stop practising each; one known well stays known.
      final standing = _state.standingOf(_view.language);
      for (final key in _skills.held) {
        if (_skills.stateOf(key) == SkillState.learn) {
          next = next.withState(
            key,
            standing.level(key) == SkillLevel.well
                ? SkillState.know
                : SkillState.leave,
          );
        }
      }
      // Scripts known from another language, English's Latin included, do
      // not keep a removed language on the page.
      final auto = _state.autoKnownKeysOf(_code, _shape);
      if (next.held.every(auto.contains)) next = LanguageSkills();
      // With nothing left, no level of it is kept either.
      next.isAllLeave
          ? _state.forgetLanguage(_view.language)
          : _state.applySkills(_view.language, next);
      try {
        await _state.deckDownloads?.remove(_code);
      } on Object {
        _state.haptics.error();
        rethrow;
      }
    }
    _state.haptics.danger();
    if (!mounted) return;
    _toast(l10n.languagesToastDeleted(_name));
    if (choice.decks && next.isAllLeave) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _skills = next;
        _pending.clear();
      });
    }
  }

  void _showInfo() {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => _InfoDialog(
        view: _view,
        skills: _skills,
        draft: _isDraft,
        state: _state,
        scripts: _scripts,
        title: _title,
        close: l10n.languagesInfoClose,
        closeLabel: l10n.languagesInfoCloseLabel,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Building

  @override
  Widget build(BuildContext context) {
    final downloads = _state.deckDownloads;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[_state.settings, downloads]),
      builder: (context, _) => _sheet(context),
    );
  }

  Widget _sheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final downloads = _state.deckDownloads;
    final hasDecks = downloads?.hasDecks(_code) ?? false;
    final progress = _view.course?.progressFor(
      _state.settings.spokenLanguages,
      native: _state.courseNative(_code),
    );
    final tag = stageTag(
      l10n,
      progress?.stage,
      planned: progress?.hasPlan ?? false,
    );
    final nLearn = _skills.count(SkillState.learn, _shape);
    final nKnow = _skills.count(SkillState.know, _shape);
    final meta = _isDraft
        ? l10n.languagesDraftMeta
        : <String>[
            if (nLearn > 0) l10n.languagesMetaLearning(nLearn),
            l10n.languagesMetaKnown(nKnow, _shape.length),
          ].join(' · ');
    final download = downloads?.progressOf(_code);
    final pendingDecks =
        !_isDraft &&
        hasDecks &&
        !_skills.anyLearn &&
        _state.settings.languageSkillsOf(_code) != null &&
        !_state.reviewsLanguage(_code);
    final dialect = dialectOf(l10n, _view.language);
    final checks = _pending.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: WholeWords(
                  child: Text(
                    _title,
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (!_isDraft && _view.canLearn && (hasDecks || _skills.anyLearn))
                LabelledIconButton(
                  label: l10n.languagesUpdateIcon,
                  hint: l10n.hintUpdate,
                  onPressed: _checkUpdates,
                  icon: const Icon(Icons.sync),
                ),
              LabelledIconButton(
                label: l10n.languagesInfoIcon(_name),
                hint: l10n.hintInfo,
                onPressed: _showInfo,
                icon: Text(
                  'i', // ui-literal-ok: the info glyph, not prose; its label is the Semantics label
                  style: theme.textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.commonClose,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (tag != null)
                      StageTag(tag: tag)
                    else if (!_view.canLearn)
                      _PlainBadge(text: l10n.languagesNoCourse),
                    Text(
                      meta,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                // A notation has no levels to draw (#2435).
                if (progress != null && !_view.language.isNotation) ...<Widget>[
                  const SizedBox(height: 12),
                  CourseLine(
                    levels: progress.levels,
                    culture: progress.culture,
                    hasCulture: _view.language.hasCulture,
                  ),
                ],
                if (download != null && !_isDraft) ...<Widget>[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: download.total == 0
                        ? null
                        : download.done / download.total,
                  ),
                ],
                if (_state.isWhollyLocked(_view.language) &&
                    _isDraft) ...<Widget>[
                  const SizedBox(height: 8),
                  _Note(text: l10n.languagesAppLocked(_name)),
                ] else if (!_view.canLearn) ...<Widget>[
                  const SizedBox(height: 8),
                  _Note(text: l10n.languagesNoCourseNote(_name)),
                ],
                if (pendingDecks) ...<Widget>[
                  const SizedBox(height: 4),
                  _Note(text: l10n.languagesDecksRemoved),
                ],
                if (!_isDraft &&
                    _view.canLearn &&
                    !_view.language.isNotation &&
                    _skills.anyLearn)
                  _placedRow(context),
                if (!_isDraft &&
                    !_view.language.scriptOnly &&
                    !_view.language.isSign &&
                    !_view.language.isNotation)
                  _dialectLine(context, dialect),
                if (!_isDraft && _skills.anyLearn) ...<Widget>[
                  _learningBlock(context),
                  _cultureBlock(context),
                ],
                if (!_isDraft && !_skills.anyLearn) ?_reviewTestBlock(context),
                if (_isDraft && _view.language.isSign) ...<Widget>[
                  _Heading(
                    icon: SkillKind.gesture.icon,
                    text: l10n.languagesGestures,
                  ),
                  _skillRow(
                    context,
                    tile: _Tile(icon: SkillKind.gesture.icon),
                    title: l10n.languagesGestures,
                    keys: const <SkillKey>[SkillKey(SkillKind.gesture)],
                    pill: _gesturePill(context),
                  ),
                ] else if (_isDraft && !_view.language.scriptOnly) ...<Widget>[
                  _Heading(icon: Icons.mic_none, text: l10n.languagesSpeakHear),
                  if (!_view.language.isNotation)
                    _dialectLine(context, dialect),
                  _skillRow(
                    context,
                    tile: const _Tile(icon: Icons.mic_none),
                    title: l10n.languagesSkillSpoken,
                    keys: const <SkillKey>[
                      SkillKey(SkillKind.speak),
                      SkillKey(SkillKind.hear),
                    ],
                    pill: _spokenPill(context),
                  ),
                ],
                if (_isDraft && _scripts.isNotEmpty)
                  _Heading(
                    icon: Icons.translate,
                    text: _scriptsHeading(
                      l10n,
                      _view.language,
                      _scripts.length,
                    ),
                  ),
                for (final script in _isDraft ? _scripts : const <String>[])
                  _skillRow(
                    context,
                    tile: ListenableBuilder(
                      listenable: Listenable.merge(<Listenable?>[
                        scriptFontsOf(context),
                      ]),
                      builder: (context, _) {
                        final face = scriptGlyphFace(
                          context,
                          script,
                          l10n.scriptNameOr(script, _name),
                        );
                        return _Tile(glyph: face.text, family: face.family);
                      },
                    ),
                    title: l10n.scriptNameOr(script, _name),
                    keys: _skills.keysOfScript(script),
                    pill: _scriptPill(context, script),
                  ),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          // Clear of the phone's navigation bar, which the sheet is drawn
          // under.
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
              child: Row(
                children: <Widget>[
                  if (!_isDraft && (hasDecks || _skills.anyLearn))
                    LabelledIconButton(
                      label: l10n.languagesDeleteData,
                      hint: l10n.hintDelete,
                      onPressed: _delete,
                      icon: Icon(Icons.delete_outline, color: scheme.error),
                    ),
                  Expanded(
                    child: FilledButton(
                      onPressed: !_isDraft
                          ? () => Navigator.of(context).pop()
                          : checks
                          ? _runChecks
                          : widget.draft
                          ? (_skills.isAllLeave ? null : _commit)
                          : _commit,
                      child: Text(
                        _buttonLabel(l10n),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dialectLine(BuildContext context, String dialect) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.languagesDialectLabel,
            style: theme.textTheme.labelMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(dialect, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }

  /// On a known language's sheet, while reviewing waits for a test and this
  /// language has one not taken (wiki/Plan-Onboarding.md, section 7): what
  /// will download, and the button that takes it. Null otherwise.
  Widget? _reviewTestBlock(BuildContext context) {
    if (!_state.waitsForReviewCode ||
        _state.settings.reviewTests.containsKey(_code)) {
      return null;
    }
    final course = _state.reviewTestOf(_code);
    if (course == null) return null;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final forCheck = reviewForCheckLine(l10n, _state, course);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          if (forCheck != null)
            Text(forCheck, style: theme.textTheme.bodyMedium),
          FilledButton(
            key: const ValueKey<String>('languages-review-take'),
            onPressed: () => takeReviewTest(context, _state, course),
            child: Text(
              l10n.reviewTestSheetButton,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placedRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = _state.settings;
    final choice = settings.placedReviewOf(_code);
    return _LinkRow(
      key: const ValueKey<String>('languages-placed'),
      icon: Icons.layers_outlined,
      title: l10n.placedReviewRow,
      subtitle: choice.title(l10n),
      onTap: () => showPlacedReviewSheet(
        context,
        language: _name,
        current: choice,
        onChanged: (picked) => settings.setPlacedReview(_code, picked),
      ),
    );
  }

  /// One row: its tile, its title and its one [pill] (for the stored [keys]),
  /// with what is known from elsewhere under it.
  Widget _skillRow(
    BuildContext context, {
    required Widget tile,
    required String title,
    required List<SkillKey> keys,
    required Widget pill,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subs = <String>[];
    final autoKeys = <SkillKey>[
      for (final k in keys)
        if (_auto.containsKey(k) && _skills.stateOf(k) == SkillState.know) k,
    ];
    if (autoKeys.isNotEmpty) {
      final from = _auto[autoKeys.first]!;
      final same = autoKeys.every((k) => _auto[k] == from);
      if (same && autoKeys.length == 2) {
        subs.add(l10n.languagesKnownFrom(l10n.languagesSkillReadWrite, from));
      } else {
        for (final k in autoKeys) {
          subs.add(l10n.languagesKnownFrom(k.kind.label(l10n), _auto[k]!));
        }
      }
    }
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              tile,
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              pill,
            ],
          ),
          for (final sub in subs)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48, top: 2),
              child: Text(
                sub,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The Gestures pill of a sign language: its own icon, with the tick once
  /// it is known.
  Widget _gesturePill(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const key = SkillKey(SkillKind.gesture);
    final state = _skills.stateOf(key);
    final covered = state == SkillState.know && _covers();
    final next = nextSkillState(state, canLearn: _view.canLearn);
    final name = l10n.languagesSkillGestures;
    return SkillBadge(
      key: const ValueKey<String>('skill-gesture'),
      kind: SkillKind.gesture,
      big: true,
      mark: markOf(state, covered: covered),
      name: name,
      hint: _locked() ? null : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked() ? null : _cycleGesture,
    );
  }

  /// The one pill of Speak and Hear: the Hear icon, then the tick and the
  /// Speak icon once both are known.
  Widget _spokenPill(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = _skills.spokenLevel;
    final covered = level.isKnow && _covers();
    final next = nextSpokenLevel(level, canLearn: _view.canLearn);
    final name = l10n.languagesSkillSpoken;
    return SkillBadge(
      key: const ValueKey<String>('skill-spoken'),
      kind: SkillKind.hear,
      combined: true,
      big: true,
      mark: spokenMarkOf(level, covered: covered),
      name: name,
      hint: _locked() ? null : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked() ? null : _cycleSpoken,
    );
  }

  /// The one pill of a script's Read and Write: the eye alone at Read, the eye and
  /// the keyboard at Read and Write, each with its tick.
  Widget _scriptPill(BuildContext context, String script) {
    final l10n = AppLocalizations.of(context)!;
    final level = _skills.scriptLevelOf(script);
    final covered = level.isKnow && _covers(script);
    final next = nextScriptLevel(
      level,
      canLearn: _view.canLearn,
      canWrite: _view.language.typed,
    );
    final name = scriptPillName(l10n, script, _name);
    return SkillBadge(
      key: ValueKey<String>('skill-script:$script'),
      kind: SkillKind.read,
      big: true,
      mark: scriptMarkOf(level, covered: covered),
      name: name,
      hint: _locked(script)
          ? null
          : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked(script) ? null : () => _cycleScript(script),
      combined: true,
    );
  }

  /// The Culture group (approved mockup `culture-in-decks`, screen B): one
  /// switch for culture items in this language's path, Today and reviews,
  /// which opens in place, while it is on, to the language's other culture
  /// options (counting toward progress, the creator). Each language keeps
  /// its own.
  Widget _cultureBlock(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final settings = _state.settings;
    final options = settings.cultureFor(_code);
    void choose(CultureOptions next) => settings.setCultureFor(_code, next);
    const inset = EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 10);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4, bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GroupedTile.toggle(
              key: const ValueKey<String>('culture-switch'),
              leading: const Icon(Icons.format_quote),
              title: l10n.languagesCulture,
              subtitleOn: l10n.languagesCultureOn,
              subtitleOff: l10n.languagesCultureOff,
              value: options.items,
              padding: inset,
              leadingGap: 12,
              onChanged: (on) => choose(options.copyWith(items: on)),
            ),
            if (options.items) ...<Widget>[
              Divider(height: 1, color: scheme.outlineVariant),
              GroupedTile.toggle(
                title: l10n.cultureSettingCounts,
                subtitleOn: l10n.cultureSettingCountsOn,
                subtitleOff: l10n.cultureSettingCountsOff,
                value: options.counts,
                padding: inset,
                onChanged: (on) => choose(options.copyWith(counts: on)),
              ),
              GroupedTile.toggle(
                title: l10n.cultureSettingCreators,
                subtitleOn: l10n.cultureSettingCreatorsOn,
                subtitleOff: l10n.cultureSettingCreatorsOff,
                value: options.creators,
                padding: inset,
                onChanged: (on) => choose(options.copyWith(creators: on)),
              ),
              GroupedTile.toggle(
                key: const ValueKey<String>('pictures-switch'),
                title: l10n.culturePicturesShow,
                subtitleOn: '',
                subtitleOff: '',
                value: options.pictures,
                padding: inset,
                onChanged: (on) => choose(options.copyWith(pictures: on)),
              ),
              if (options.pictures) PicturesDownloadTile(language: _code),
            ],
          ],
        ),
      ),
    );
  }

  Widget _learningBlock(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final minutes = _state.settings.dailyMinutesFor(_code);
    final cards = (minutes * 60 / 17.5).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Heading(
          icon: Icons.timer_outlined,
          text: l10n.languagesLearningHeading,
        ),
        Text(
          l10n.languagesMinutesLabel(_name),
          style: theme.textTheme.labelLarge!.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        Row(
          children: <Widget>[
            _StepButton(
              key: const ValueKey<String>('minutes-less'),
              icon: Icons.remove,
              label: l10n.languagesMinutesLess,
              disabled: minutesAtEnd(minutes, -1),
              onStep: () => _minutes(-1),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.languagesMinutesMins(minutes),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            _StepButton(
              key: const ValueKey<String>('minutes-more'),
              icon: Icons.add,
              label: l10n.languagesMinutesMore,
              disabled: minutesAtEnd(minutes, 1),
              onStep: () => _minutes(1),
            ),
          ],
        ),
        Text(
          l10n.languagesMinutesCards(cards),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12, bottom: 2),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleSmall!.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 2),
          child: Icon(
            Icons.info_outline,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlainBadge extends StatelessWidget {
  const _PlainBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// A round tile at the start of a row: an icon, or a script's glyph.
class _Tile extends StatelessWidget {
  const _Tile({this.icon, this.glyph, this.family});

  final IconData? icon;
  final String? glyph;

  /// The font [glyph] is drawn in; null is the phone's.
  final String? family;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          shape: BoxShape.circle,
        ),
        child: icon != null
            ? Icon(icon, size: 22, color: scheme.onSecondaryContainer)
            : Text(
                glyph ?? '',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 16,
                  height: 1,
                  fontFamily: family,
                  color: scheme.onSecondaryContainer,
                ),
              ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: <Widget>[
            _Tile(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// The minutes stepper's round button: a tap steps once, holding it repeats
/// every 0.3 seconds. Disabled at an end of the range, still announced.
class _StepButton extends StatefulWidget {
  const _StepButton({
    super.key,
    required this.icon,
    required this.label,
    required this.disabled,
    required this.onStep,
  });

  final IconData icon;
  final String label;
  final bool disabled;
  final VoidCallback onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _timer;

  static const Duration _tick = Duration(milliseconds: 300);

  void _down(PointerDownEvent _) {
    if (widget.disabled) return;
    widget.onStep();
    _timer?.cancel();
    _timer = Timer(_tick, () {
      _timer = Timer.periodic(_tick, (_) {
        if (!mounted || widget.disabled) return _stop();
        widget.onStep();
      });
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: !widget.disabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.disabled ? null : widget.onStep,
      child: Listener(
        onPointerDown: _down,
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Opacity(
            opacity: widget.disabled ? 0.38 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, color: scheme.onSecondaryContainer),
            ),
          ),
        ),
      ),
    );
  }
}

/// The heading over a language's script rows: what the learner can do with
/// them. A script nothing is typed in, the IPA's, is read only.
String _scriptsHeading(
  AppLocalizations l10n,
  SpokenLanguage language,
  int count,
) {
  final several = count > 1;
  if (!language.typed) {
    return several
        ? l10n.languagesScriptsReadOnly
        : l10n.languagesScriptReadOnly;
  }
  return several ? l10n.languagesScriptsRW : l10n.languagesScriptRW;
}

/// The i: the language's badge and family tag (#698), how much of B1 is written
/// and the learner's share, its A1 line, dialect, scripts, taught-from, sizes,
/// last update check, units built and words.
class _InfoDialog extends StatelessWidget {
  const _InfoDialog({
    required this.view,
    required this.skills,
    required this.draft,
    required this.state,
    required this.scripts,
    required this.title,
    required this.close,
    required this.closeLabel,
  });

  final LanguageView view;
  final LanguageSkills skills;
  final bool draft;
  final AppState state;
  final List<String> scripts;
  final String title;

  /// The cross's tooltip (one word) and its screen-reader label.
  final String close;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spoken = state.settings.spokenLanguages;
    final course = view.course;
    final progress = course?.progressFor(
      spoken,
      native: state.courseNative(view.code),
    );
    final downloads = state.deckDownloads;
    final tag = stageTag(
      l10n,
      progress?.stage,
      planned: progress?.hasPlan ?? false,
    );
    final share = skills.anyLearn ? state.learnedShare(view.code) : null;
    final onPhone = downloads == null ? 0 : downloads.sizeOnPhone(view.code);
    final checked = downloads?.checkedAt;
    final native = course?.nativeFor(spoken);
    final taught = native == null
        ? null
        : l10n.languageNameOf(native.code, native.name);
    final family = languageFamilies.contains(view.language.family)
        ? view.language.family
        : null;

    Widget kv(String label, String value) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelLarge!.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );

    return AlertDialog(
      title: Row(
        children: <Widget>[
          Expanded(child: Text(title)),
          LabelledIconButton(
            label: closeLabel,
            hint: close,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (tag != null) StageTag(tag: tag),
                if (family != null)
                  _PlainBadge(
                    key: const ValueKey<String>('language-family'),
                    text: l10n.knownFamily(family),
                  ),
                if (progress != null && progress.hasPlan)
                  Text(l10n.languagesPercentB1(progress.percent)),
                if (share != null)
                  Text(
                    l10n.languagesYouPercent(B1Progress.percentOf(share)),
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            if (progress != null && !view.language.isNotation) ...<Widget>[
              const SizedBox(height: 12),
              CourseLine(
                levels: progress.levels,
                culture: progress.culture,
                hasCulture: view.language.hasCulture,
              ),
            ],
            const SizedBox(height: 8),
            if (!view.language.isNotation)
              VerificationRow(state: view.language.verification),
            if (!view.language.scriptOnly &&
                !view.language.isSign &&
                !view.language.isNotation)
              kv(l10n.languagesInfoDialect, dialectOf(l10n, view.language)),
            for (final script in scripts)
              kv(
                _scriptsHeading(l10n, view.language, scripts.length),
                l10n.scriptNameOr(script, view.nameIn(l10n)),
              ),
            if (taught != null) kv(l10n.languagesInfoTaughtFrom, taught),
            if (course == null)
              Text(l10n.languagesInfoNoCourse(view.nameIn(l10n)))
            else ...<Widget>[
              kv(l10n.languagesInfoSize, formatSize(l10n, course.size)),
              if (!draft) ...<Widget>[
                kv(
                  l10n.languagesInfoOnPhone,
                  onPhone == 0
                      ? l10n.languagesInfoNothingYet
                      : formatSize(l10n, onPhone),
                ),
                kv(
                  l10n.languagesInfoLastCheck,
                  checked == null
                      ? l10n.languagesNeverChecked
                      : DateFormat.MMMEd(l10n.localeName)
                            .add_jm()
                            .format(checked.toLocal()),
                ),
              ],
              if (progress != null) ...<Widget>[
                kv(
                  l10n.languagesInfoUnits,
                  l10n.languagesInfoUnitsValue(
                    progress.unitsWritten,
                    progress.unitCount,
                  ),
                ),
                kv(l10n.languagesInfoWords, '${progress.courseWords}'),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
