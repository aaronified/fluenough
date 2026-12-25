import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_data_deletion.dart';
import '../../app/language_offer.dart';
import '../../app/language_skills.dart';
import '../../app/placement_plan.dart';
import '../../app/placement_recheck.dart';
import '../../core/data/spoken_languages.dart' show SpokenLanguage;
import '../../core/decks/culture_options.dart';
import '../../core/decks/font_check.dart';
import '../../core/decks/language_catalog.dart';
import '../../core/decks/script_fonts.dart';
import '../../core/models/deck.dart' show LanguageInfo;
import '../../core/placement/declaration_options.dart';
import '../../core/placement/placement_questions.dart' show PlacementSkill;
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
import '../fonts/font_check_sheet.dart';
import '../placement/course_line.dart';
import '../placement/language_row.dart';
import '../placement/native_choice.dart';
import '../placement/placed_review_choice.dart';
import '../placement/find_level_entry.dart';
import '../placement/find_level_flow.dart';
import '../placement/find_level_labels.dart';
import '../placement/path_places.dart';
import '../placement/skill_labels_line.dart';
import 'delete_language_data_dialog.dart';
import 'language_views.dart';
import 'pictures_download_tile.dart';
import 'skill_widgets.dart';
import 'verification_mark.dart';

/// Opens [view]'s skills sheet over [context]'s screen, as the Languages
/// page does: [all] names the languages for placement, and a language whose
/// last skill goes to Leave is toasted, with Undo. The Decks path's "Add it"
/// opens it too.
Future<void> showLanguageSkills(
  BuildContext context,
  AppState state,
  List<SpokenLanguage> all,
  LanguageView view,
) {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => LanguageSkillsSheet(
      view: view,
      names: <String, String>{for (final l in all) l.code: l.name},
      onPooled: (previous) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.languagesToastPool(view.nameIn(l10n))),
              action: SnackBarAction(
                label: l10n.languagesUndo,
                onPressed: () => state.applySkills(view.language, previous),
              ),
            ),
          );
      },
    ),
  );
}

/// A language's sheet on the Languages page (#907, the mockup
/// `languages-merged`, approved 2026-10-30): its dialect, one pill for each
/// skill (Speak and Hear, then Read and Write for each script) that cycles
/// Leave, Know, Learn, the minutes a day, Find my level and Placed words.
/// A skill changed to Learn leaves the bottom button testing the sound, or
/// whether the script shows on the phone, first.
///
/// For a language already on the page every change is saved at once and
/// toasted; for [draft], a language being added, nothing is saved until
/// "Add", and what is not known already starts at Learn, since it was picked
/// under "What do you want to learn?" (#2427). Pops `true` when a draft was added.
///
/// On the first launch (owner, 2026-11-01) the same sheet is shown with
/// [onSet]: nothing is saved either way, and the skills are handed to
/// [onSet] by "Add" (a [draft]) or "Done" (a language already chosen, with
/// its [initial] skills), because nothing reaches the settings before the
/// last step of the first launch.
class LanguageSkillsSheet extends StatefulWidget {
  const LanguageSkillsSheet({
    super.key,
    required this.view,
    this.draft = false,
    this.others = const <String, LanguageSkills>{},
    this.names = const <String, String>{},
    this.onPooled,
    this.initial,
    this.onSet,
  });

  final LanguageView view;
  final bool draft;

  /// With [onSet] and no [draft], the skills the language has so far.
  final LanguageSkills? initial;

  /// The first launch: called with the skills when the sheet is confirmed,
  /// instead of saving them. Null on the Languages page.
  final ValueChanged<LanguageSkills>? onSet;

  /// The skills of the languages already on the page, by name, for a draft:
  /// a script known there starts as Know here.
  final Map<String, LanguageSkills> others;

  /// Language names by code, for placement.
  final Map<String, String> names;

  /// Called with the skills a language had when its last skill went to
  /// Leave, so that the page can offer Undo.
  final void Function(LanguageSkills previous)? onPooled;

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

  /// Whether nothing is saved from here: a language being added, or the first
  /// launch, which keeps its answers until its last step.
  bool get _isDraft => widget.draft || widget.onSet != null;
  String get _code => _view.code;
  List<SkillKey> get _shape => _state.skillShape(_view.language);
  List<String> get _scripts => _state.skillScripts(_view.language);

  /// The course's own scripts for the Find my level row, read once: finding
  /// them walks the whole course, and the row is built on every change. Read
  /// again when the decks arrive (whether the language's decks are on the
  /// phone is part of what it was read for).
  List<String>? _levelScripts;
  bool? _levelScriptsHeld;
  List<String> get _scriptsForLevel {
    final held = _state.deckDownloads?.hasDecks(_code) ?? true;
    if (_levelScripts == null || _levelScriptsHeld != held) {
      _levelScripts = findLevelScriptNames(_state, _code);
      _levelScriptsHeld = held;
    }
    return _levelScripts!;
  }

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
          (key) => _skills.stateOf(key) == SkillState.learn && _isChecked(key),
        ),
      );
    } else if (widget.initial case final initial?) {
      _skills = initial;
    } else {
      _skills = _state.skillsOf(_view.language);
    }
  }

  bool get _locked => _code == englishCode;

  bool _covers() => levelCovers(
    levelFound: _state.levelFound(_code),
    taught: _view.canLearn,
    english: _locked,
  );

  void _toast(String message) => showAppSnackBar(context, message);

  bool get _needsDownload {
    final downloads = _state.deckDownloads;
    return downloads != null &&
        !downloads.hasDecks(_code) &&
        !downloads.isDownloading(_code);
  }

  void _startDownload() {
    if (_state.deckDownloads != null) {
      unawaited(_state.downloadLanguage(_code));
    }
  }

  /// A tap on the Spoken pill: Speak and Hear together (Leave, Learn, Hear,
  /// Hear and Speak).
  Future<void> _cycleSpoken() {
    final l10n = AppLocalizations.of(context)!;
    final next = _skills.cycledSpoken(canLearn: _view.canLearn);
    return _change(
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
  Future<void> _cycleScript(String script) {
    final l10n = AppLocalizations.of(context)!;
    final next = _skills.cycledScript(
      script,
      canLearn: _view.canLearn,
      canWrite: _view.language.typed,
    );
    final scriptName = l10n.scriptNameOr(script, _name);
    return _change(
      next,
      _skills.keysOfScript(script),
      name: _name,
      skill: next.scriptLevelOf(script) == ScriptLevel.read
          ? l10n.languagesToastPhraseRead(scriptName)
          : l10n.languagesToastPhraseScript(scriptName),
      state: _stateOf(next.scriptLevelOf(script)),
      mark: scriptMarkOf(
        next.scriptLevelOf(script),
        covered: next.scriptLevelOf(script).isKnow && _covers(),
      ),
      toLearn: next.scriptLevelOf(script) == ScriptLevel.learn,
    );
  }

  /// A tap on the Gestures pill: Leave, Know, Learn, Leave (Learn skipped
  /// where there are no decks to learn).
  Future<void> _cycleGesture() {
    final l10n = AppLocalizations.of(context)!;
    const key = SkillKey(SkillKind.gesture);
    final next = _skills.cycled(key, canLearn: _view.canLearn);
    final level = next.stateOf(key);
    return _change(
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

  Future<void> _change(
    LanguageSkills next,
    List<SkillKey> keys, {
    required String name,
    required String skill,
    required SkillState state,
    required SkillMark mark,
    required bool toLearn,
  }) async {
    final before = _skills;
    if (!_isDraft &&
        toLearn &&
        !before.anyLearn &&
        _needsDownload &&
        !await _confirmDownload()) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _skills = next;
      for (final key in keys) {
        toLearn && _isChecked(key) ? _pending.add(key) : _pending.remove(key);
      }
      _auto = <SkillKey, String>{
        for (final e in _auto.entries)
          if (!keys.contains(e.key)) e.key: e.value,
      };
    });
    // The pill has landed: the feel is the mark it now draws. A download
    // cancelled above returns before this, and gives nothing.
    _state.haptics.pill(mark);
    _toast(
      AppLocalizations.of(context)!
          .languagesToastSkill(name, skill, state.name),
    );
    if (_isDraft) return;
    _state.applySkills(_view.language, next);
    if (!before.anyLearn && next.anyLearn) _startDownload();
    if (next.isAllLeave) {
      widget.onPooled?.call(before);
      Navigator.of(context).pop();
    }
  }

  /// Whether learning [key] tests the sound or the script's font first. A
  /// gesture skill has nothing to check, and neither has a notation (the IPA
  /// and braille have no voice and no font to try) or a script every phone
  /// draws, such as Latin.
  bool _isChecked(SkillKey key) =>
      !key.kind.isGesture &&
      !_view.language.isNotation &&
      (key.kind.isScript
          ? scriptSamples.containsKey(fontScriptFor(_code, key.script!))
          : _soundCheckApplies);

  /// Whether the sound test means anything for this language: not for a
  /// constructed language whose decks, on the phone, declare no voice (no
  /// `tts` tag), as Toki Pona's, since no voice exists to test or install.
  bool get _soundCheckApplies =>
      _view.language.family != 'constructed' || _state.hasDeclaredVoice(_code);

  Future<bool> _confirmDownload() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.languagesDownloadTitle(_name)),
        content: Text(
          l10n.languagesDownloadBody(formatSize(l10n, _view.course?.size ?? 0)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.languagesDownloadGo),
          ),
        ],
      ),
    );
    return ok ?? false;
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
          SoundCheck() => _soundCheck(),
          ScriptCheck(:final script) => _scriptCheck(script),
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
    if (mounted && widget.draft) await _commit();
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

  Future<bool> _soundCheck() async {
    final l10n = AppLocalizations.of(context)!;
    final voice = _state.voiceBlocksOf(_code).firstOrNull;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SoundCheckDialog(
        state: _state,
        name: _name,
        sample: _view.language.ownName,
        voice: voice,
      ),
    );
    if (!mounted) return false;
    _toast(
      ok == true
          ? l10n.languagesToastSoundOk(_name)
          : l10n.languagesToastSoundBad(_name),
    );
    return ok == true;
  }

  Future<bool> _scriptCheck(String script) async {
    final l10n = AppLocalizations.of(context)!;
    final fonts = _state.fontCheck;
    // The font this language draws the script in: Persian's Naskh, say.
    final fontScript = fontScriptFor(_code, script);
    if (scriptSamples.containsKey(fontScript) &&
        fonts.stateOf(fontScript) == FontCheckState.notChecked) {
      await showFontCheckSheet(context, fontScript);
    }
    if (!mounted) return false;
    final name = l10n.scriptNameOr(script, _name);
    final ok =
        !scriptSamples.containsKey(fontScript) ||
        switch (fonts.stateOf(fontScript)) {
          FontCheckState.phoneFont || FontCheckState.downloaded => true,
          _ => false,
        };
    _toast(
      ok
          ? l10n.languagesToastScriptOk(_name, name)
          : l10n.languagesToastScriptBad(_name, name),
    );
    return ok;
  }

  // ---------------------------------------------------------------------------
  // The rest

  Future<void> _commit() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.onSet case final onSet?) {
      onSet(_skills);
      Navigator.of(context).pop(true);
      return;
    }
    if (_skills.anyLearn && _needsDownload && !await _confirmDownload()) return;
    if (!mounted) return;
    _state.applySkills(_view.language, _skills);
    if (_skills.anyLearn) _startDownload();
    _toast(l10n.languagesToastAdded(_name));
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

  /// Find my level (owner, 2026-11-05): a language whose decks are not all on
  /// the phone is downloaded first (placement asks about the whole course),
  /// then the declaration and the run open (wiki, Plan-Placement-V2, steps 3
  /// and 4). Tapping it never changes a skill's status (owner, 2026-11-05).
  Future<void> _findLevel() async {
    if (!await downloadForLevel(context, _state, _code)) return;
    if (!mounted) return;
    await startFindLevel(
      context,
      state: _state,
      code: _code,
      name: _name,
      built: _builtLevel,
      skills: _skills,
      shape: _shape,
    );
    if (mounted) setState(() {});
  }

  /// How many levels of the course are written to their end, from the same
  /// course the sheet's level bars are drawn from.
  int get _builtLevel =>
      _view.course
          ?.progressFor(
            _state.settings.spokenLanguages,
            native: _state.courseNative(_code),
          )
          ?.builtLevel ??
      0;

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
      for (final key in _skills.held) {
        if (_skills.stateOf(key) == SkillState.learn) {
          next = next.withState(key, SkillState.leave);
        }
      }
      // Scripts known from another language, English's Latin included, do
      // not keep a removed language on the page.
      final auto = _state.autoKnownKeysOf(_code, _shape);
      if (next.held.every(auto.contains)) next = LanguageSkills();
      _state.applySkills(_view.language, next);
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
      widget.onPooled?.call(_skills);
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
                if (_locked) ...<Widget>[
                  const SizedBox(height: 8),
                  _Note(text: l10n.languagesEnglishLocked),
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
                    !_locked &&
                    !_view.language.isNotation) ...<Widget>[
                  // Below A1 no placement is offered (owner, 2026-11-05).
                  if (_builtLevel >= builtA1) _levelRow(context),
                  _placedRow(context),
                  ?_nativeRow(context),
                  ..._waiting(context),
                ],
                if (_view.language.isSign) ...<Widget>[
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
                ] else if (!_view.language.scriptOnly) ...<Widget>[
                  _Heading(icon: Icons.mic_none, text: l10n.languagesSpeakHear),
                  if (!_view.language.isNotation)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.languagesDialectLabel,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(dialect, style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  _skillRow(
                    context,
                    tile: const _Tile(icon: Icons.mic_none),
                    title: l10n.languagesSkillSpoken,
                    keys: const <SkillKey>[
                      SkillKey(SkillKind.speak),
                      SkillKey(SkillKind.hear),
                    ],
                    pill: _spokenPill(context),
                    placed: const <PlacementSkill>[
                      PlacementSkill.hear,
                      PlacementSkill.say,
                    ],
                  ),
                ],
                if (_scripts.isNotEmpty)
                  _Heading(
                    icon: Icons.translate,
                    text: _scriptsHeading(
                      l10n,
                      _view.language,
                      _scripts.length,
                    ),
                  ),
                for (final (index, script) in _scripts.indexed)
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
                    // The words (Read, Write) sit with the first script row;
                    // Script and Second script follow the run's own order
                    // (the course's non-Latin scripts in deck order), so a
                    // label sits under the script it was found for.
                    placed: <PlacementSkill>[
                      if (index == 0) ...<PlacementSkill>[
                        PlacementSkill.read,
                        PlacementSkill.write,
                      ],
                      ?_scriptSkillOf(script),
                    ],
                  ),
                if (!_isDraft && _skills.anyLearn) ...<Widget>[
                  _learningBlock(context),
                  _cultureBlock(context),
                ],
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
                      onPressed: checks
                          ? _runChecks
                          : widget.draft
                          ? (_skills.isAllLeave ? null : _commit)
                          : widget.onSet != null
                          ? _commit
                          : () => Navigator.of(context).pop(),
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

  Widget _levelRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final found = _state.levelFound(_code);
    // Known skills are verified first; Fit my level follows for the rest.
    final verifying = findLevelSkillsOf(
      _state,
      _code,
      skills: _skills,
      shape: _shape,
      scripts: _scriptsForLevel,
    ).verifying;
    // A level an earlier version found, which the learner has not confirmed
    // (wiki, Plan-Placement-V2, point 17.5).
    final again = _state.unconfirmedMomentsOf(_code).isNotEmpty;
    return _LinkRow(
      key: const ValueKey<String>('languages-level'),
      icon: Icons.flag_outlined,
      title: again
          ? l10n.languagesCheckAgain
          : verifying
          ? l10n.languagesVerifyKnown
          : found
          ? l10n.languagesFitMyLevel
          : l10n.languagesFindLevel,
      subtitle: again
          ? l10n.languagesCheckAgainSub
          : verifying
          ? l10n.languagesVerifyKnownSub
          : found
          ? _levelFoundText(l10n)
          : l10n.languagesLevelNotFoundSub,
      onTap: _findLevel,
    );
  }

  /// What the last level check found, a word skill at a time, and the word
  /// skills it did not test. The older check, which kept no result, credited
  /// all four.
  String _levelFoundText(AppLocalizations l10n) {
    final settings = _state.settings;
    final ranges = settings.placementRangesOf(_code);
    final labels = settings.skillLabelsOf(_code);
    final verified = settings.verifiedSkillsOf(_code);
    if (ranges.isEmpty && labels.isEmpty && verified.isEmpty) {
      return l10n.languagesLevelFoundSub;
    }
    final found = <String>[];
    final untested = <String>[];
    for (final (skill, kind) in const <(PlacementSkill, SkillKind)>[
      (PlacementSkill.read, SkillKind.read),
      (PlacementSkill.write, SkillKind.write),
      (PlacementSkill.hear, SkillKind.hear),
      (PlacementSkill.say, SkillKind.speak),
    ]) {
      if (!_shape.any((key) => key.kind == kind)) continue;
      final name = findLevelSkillName(l10n, skill);
      final label = placedLabelsOf(settings, _code, <PlacementSkill>[skill]);
      if (label.isEmpty) {
        untested.add(name);
      } else {
        found.add(
          l10n.findLevelSheetLabel(
            name,
            switch (ranges[skill.name]) {
                  final range? when !verified.contains(skill.name) =>
                    findLevelPlace(l10n, _places, range.start),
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

  /// Where the last check's result starts on the path. Read again whenever
  /// the sheet is, as decks can arrive while it is open; only asked for once
  /// there is a result to show.
  PathPlaces get _places =>
      PathPlaces.of(_state, _code, native: _state.courseNative(_code));

  /// "Learn Telugu from", for a course more than one of the languages the
  /// learner speaks teaches (ADR-0036): the choice is the course's own, so
  /// it sits in the language's sheet. It opens a page, hence the link icon
  /// (docs/mockups/menu-and-report.html, owner, 2026-11-16). Null where
  /// there is no choice to make.
  Widget? _nativeRow(BuildContext context) {
    if (!_state.currentProfile.learns(_code) ||
        !_state.offersNativeChoice(_code)) {
      return null;
    }
    final language = _state.languages
        .where((language) => language.code == _code)
        .firstOrNull;
    if (language == null) return null;
    final l10n = AppLocalizations.of(context)!;
    final native = _state.courseNative(_code);
    final taughtFrom = _state
        .nativeOptions(_code)
        .where((option) => option.native.code == native)
        .firstOrNull
        ?.native;
    final name = taughtFrom == null
        ? null
        : l10n.languageNameOf(taughtFrom.code, taughtFrom.name);
    return _LinkRow(
      key: const ValueKey<String>('languages-native'),
      icon: Icons.translate,
      title: l10n.nativeChoiceTitle(
        l10n.languageNameOf(language.code, language.name),
      ),
      subtitle: name ?? '',
      opensScreen: true,
      onTap: () => NativeChoicePage.open(context, language),
    );
  }

  /// While the course waits for the language chosen to download
  /// (ADR-0064): what it changes to and how much is left, why the last try
  /// failed, Try again, and Keep for the language it is in.
  List<Widget> _waiting(BuildContext context) {
    final next = _state.settings.courseNext(_code);
    final use = _state.settings.courseUse(_code);
    final downloads = _state.deckDownloads;
    if (next == null || use == null || downloads == null) {
      return const <Widget>[];
    }
    final l10n = AppLocalizations.of(context)!;
    final made = _state.madeIn(_code);
    String name(String code) => l10n.languageNameOf(
      code,
      made.where((o) => o.native.code == code).firstOrNull?.native.name ?? code,
    );
    final bytes = downloads
        .missingIn(_code, _state.courseChain(_code, next))
        .fold(0, (sum, file) => sum + file.size);
    final failure = downloads.failureOf(_code);
    return <Widget>[
      const SizedBox(height: 8),
      _Note(text: l10n.explainWaiting(name(next), formatSize(l10n, bytes))),
      if (failure != null) ...<Widget>[
        const SizedBox(height: 4),
        _Note(text: downloadFailureText(l10n, failure)),
      ],
      Wrap(
        spacing: 8,
        children: <Widget>[
          if (!downloads.hasJob(_code))
            TextButton(
              onPressed: () => unawaited(_fetchWaiting(downloads)),
              child: Text(l10n.commonRetry),
            ),
          TextButton(
            onPressed: () => _state.chooseNative(_code, use),
            child: Text(l10n.explainKeep(name(use))),
          ),
        ],
      ),
    ];
  }

  /// "Try again" for the language the course waits for.
  Future<void> _fetchWaiting(DeckDownloads downloads) async {
    await downloads.downloadRest(_code, _state.settings.spokenLanguages);
    await _state.settleDownloads();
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
  /// with what is known from elsewhere or still to fit under it.
  /// The skill of a run's script check that [script] is: the first script
  /// of the course's [placementScripts] is Script and the second Second
  /// script, as the run lists them (Latin is skipped there); null for any
  /// other row, such as Latin.
  PlacementSkill? _scriptSkillOf(String script) {
    // Nothing to place under a row before a run has been done.
    if (_state.settings.skillLabelsOf(_code).isEmpty &&
        _state.settings.verifiedSkillsOf(_code).isEmpty) {
      return null;
    }
    final order = <String>[
      for (final s in _state.placementScripts(_code)) s.script,
    ];
    return switch (order.indexOf(script)) {
      0 => PlacementSkill.script,
      1 => PlacementSkill.secondScript,
      _ => null,
    };
  }

  Widget _skillRow(
    BuildContext context, {
    required Widget tile,
    required String title,
    required List<SkillKey> keys,
    required Widget pill,
    List<PlacementSkill> placed = const <PlacementSkill>[],
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final placedLabels = placedLabelsOf(_state.settings, _code, placed);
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
    if (needsLevelFit(
      // A notation has no level to find.
      reviewOn: _state.settings.reviewDecks && !_view.language.isNotation,
      skills: _skills,
      rows: keys,
      covered: (_) => _covers(),
    )) {
      subs.add(l10n.languagesFitLevel);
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
          if (placedLabels.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48, top: 2),
              child: SkillLabelsLine(
                labels: placedLabels,
                ranges: _state.settings.placementRangesOf(_code),
                places: _places,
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
      hint: _locked ? null : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked ? null : _cycleGesture,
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
      hint: _locked ? null : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked ? null : _cycleSpoken,
    );
  }

  /// The one pill of a script's Read and Write: the eye alone at Read, the eye and
  /// the keyboard at Read and Write, each with its tick.
  Widget _scriptPill(BuildContext context, String script) {
    final l10n = AppLocalizations.of(context)!;
    final level = _skills.scriptLevelOf(script);
    final covered = level.isKnow && _covers();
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
      hint: _locked ? null : l10n.languagesTapToChange(next.label(l10n)),
      onTap: _locked ? null : () => _cycleScript(script),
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
    this.opensScreen = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Whether the row opens another screen: the link icon, not a chevron.
  final bool opensScreen;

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
              opensScreen ? Icons.open_in_new : Icons.chevron_right,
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

/// The sound test: plays a sample in the language's voice, then says whether
/// it played. Pops true when it did, false on Close.
class _SoundCheckDialog extends StatefulWidget {
  const _SoundCheckDialog({
    required this.state,
    required this.name,
    required this.sample,
    required this.voice,
  });

  final AppState state;
  final String name;
  final String sample;
  final LanguageInfo? voice;

  @override
  State<_SoundCheckDialog> createState() => _SoundCheckDialogState();
}

class _SoundCheckDialogState extends State<_SoundCheckDialog> {
  bool _running = true;
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    setState(() => _running = true);
    final voice = widget.voice;
    var ok = true;
    // Decks not on the phone yet: there is no voice to ask, so nothing to
    // fail; the Voices page says what is missing once they are.
    if (voice != null) {
      final error = await widget.state.speak(widget.sample, voice);
      ok = error == null && widget.state.hasVoice(voice);
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _ok = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final title = _running
        ? l10n.languagesCheckSoundTitle
        : _ok
        ? l10n.languagesCheckSoundOk
        : l10n.languagesCheckSoundBad;
    final body = _running
        ? l10n.languagesCheckSoundBody(widget.name)
        : _ok
        ? l10n.languagesCheckSoundOkBody(widget.name)
        : l10n.languagesCheckSoundBadBody(widget.name);
    return AlertDialog(
      icon: Icon(
        _running
            ? Icons.hearing
            : _ok
            ? Icons.check_circle_outline
            : Icons.close,
        color: _running || _ok ? scheme.primary : scheme.error,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(body),
      actions: <Widget>[
        if (_running)
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          )
        else if (_ok)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDone),
          )
        else ...<Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonClose),
          ),
          TextButton(onPressed: _run, child: Text(l10n.languagesTestAgain)),
        ],
      ],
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
