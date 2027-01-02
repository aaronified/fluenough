import 'dart:async' show unawaited;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/language_catalog.dart' show CatalogNative;
import '../../core/languages/explaining.dart';
import '../../core/languages/language_levels.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/download_text.dart';
import '../placement/added_course_offer.dart';
import 'explaining_sheets.dart';
import 'language_page.dart';
import 'language_pick_list.dart';
import 'language_views.dart';
import 'read_ask_box.dart';
import '../../ui/widgets/fit_title.dart';

/// "Add a language" (#907): the finder over every language
/// ([LanguagePickList]). A tap on a course starts learning it and the page
/// stays; a tap on one learned opens its page. A course explained in a
/// language the learner was never asked about asks, under its row, how well
/// they read it; one explained in a language they hardly read says why.
class AddLanguagePage extends StatefulWidget {
  const AddLanguagePage({
    super.key,
    required this.spokenList,
    this.initialQuery,
  });

  final List<SpokenLanguage> spokenList;

  /// What the search holds on opening, such as a course's name (#918).
  final String? initialQuery;

  @override
  State<AddLanguagePage> createState() => _AddLanguagePageState();
}

class _AddLanguagePageState extends State<AddLanguagePage> {
  /// The language just added whose question is open, what was said of it, and
  /// what takes it back.
  ({LanguageView view, int bytes, VoidCallback undo})? _asking;

  Future<void> _pick(LanguageView view) async {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.read(context);
    final language = view.language;
    final code = view.code;
    // One learned, or with nothing left to learn, has its page.
    final standing = state.standingOf(language);
    if (state.learningCodes.contains(code) ||
        state
            .skillShape(language)
            .every((k) => standing.level(k) >= SkillLevel.well)) {
      await showLanguagePage(context, widget.spokenList, view);
      return;
    }
    Set<String>? scripts;
    // Kana and Han are written together; other scripts are a choice, unless
    // what was practised before comes back.
    if (language.scripts.length > 1 &&
        code != 'ja' &&
        state.settings.stoppedSkillsOf(code).isEmpty) {
      scripts = await askScript(context, language, view.nameIn(l10n));
      if (scripts == null || !mounted) return;
    }
    final downloads = state.deckDownloads;
    final onPhone = downloads?.hasDecks(code) ?? false;
    final size = view.course?.size ?? 0;
    final bytes = downloads == null || onPhone || size == 0
        ? 0
        : size + downloads.fontBytesToFetch(code);
    final back = state.languageUndo();
    void undo() {
      back();
      if (downloads != null && !onPhone) {
        unawaited(downloads.cancel(code).then((_) => downloads.remove(code)));
      }
      if (mounted) setState(() => _asking = null);
    }

    state.learnLanguage(language, scripts: scripts);
    if (downloads != null) unawaited(state.downloadLanguage(code));
    state.haptics.confirm();
    final added = (view: view, bytes: bytes, undo: undo);
    final ask = _unasked(state, view).isNotEmpty;
    setState(() => _asking = ask ? added : null);
    if (!ask) _added(added);
  }

  /// Says the course was added, and offers its level test.
  void _added(({LanguageView view, int bytes, VoidCallback undo}) added) {
    _toast(added);
    unawaited(offerLevelForAddedCourse(context, added.view.code));
  }

  void _toast(({LanguageView view, int bytes, VoidCallback undo}) added) {
    final l10n = AppLocalizations.of(context)!;
    final message = l10n.languagesToastAdded(added.view.nameIn(l10n));
    showAppSnackBar(
      context,
      added.bytes == 0
          ? message
          : '$message · '
                '${l10n.explainToDownload(formatSize(l10n, added.bytes))}',
      actionLabel: l10n.commonUndo,
      onAction: added.undo,
    );
  }

  /// The languages [view]'s course is made in.
  Set<String> _offered(AppState state, LanguageView view) => <String>{
    for (final native in view.course?.natives ?? const <CatalogNative>[])
      native.code,
    for (final option in state.madeIn(view.code)) option.native.code,
  }..remove(view.code);

  /// What explains [view]'s course, as its row says.
  String? _explains(AppState state, LanguageView view) =>
      state.settings.courseUse(view.code) ??
      state.explainByRule(view.code, _offered(state, view));

  /// The languages to ask about: those [view]'s course is made in, when what
  /// explains it is one the learner was never asked about.
  List<String> _unasked(AppState state, LanguageView view) {
    bool said(String code) =>
        code == state.appLanguageCode || state.readLevelOf(code) != null;
    final use = _explains(state, view);
    if (use == null || said(use)) return const <String>[];
    return <String>[
      for (final code in _offered(state, view))
        if (!said(code) && widget.spokenList.any((l) => l.code == code)) code,
    ];
  }

  /// Saves [level] as how well each of [codes] is read, then has the course
  /// follow the answer; the question stays while what explains it is one
  /// still not asked about.
  void _answer(List<String> codes, int level) {
    final state = AppScope.read(context);
    final asking = _asking;
    if (asking == null) return;
    for (final code in codes) {
      final language = widget.spokenList.where((l) => l.code == code);
      if (language.isNotEmpty) state.setReadLevel(language.first, level);
    }
    state.followUsualExplaining(asking.view.code);
    state.haptics.select();
    final more = _unasked(state, asking.view).isNotEmpty;
    setState(() {
      if (!more) _asking = null;
    });
    if (!more) _added(asking);
  }

  /// Under a row: the question about the language just added, or why a
  /// language learned is explained as it is.
  Widget? _below(AppState state, LanguageView view) {
    if (_asking?.view.code == view.code) return _ask(state, view);
    final why = _why(AppLocalizations.of(context)!, state, view);
    if (why == null) return null;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(64, 0, 16, 12),
      child: Text(
        why,
        key: ValueKey<String>('why-${view.code}'),
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  String? _why(AppLocalizations l10n, AppState state, LanguageView view) {
    final code = view.code;
    // Not while the language chosen waits for its download.
    if (!state.learningCodes.contains(code) ||
        state.settings.courseNext(code) != null) {
      return null;
    }
    final use = _explains(state, view);
    if (use == null || state.settings.courseNative(code) == use) return null;
    final why = explainWhyLine(l10n, state, widget.spokenList, code, use);
    if (why.isNotEmpty) return why;
    // The usual language, though hardly read.
    final read = state.readLevelOf(use);
    if (use == state.appLanguageCode ||
        (read != null && read >= ReadLevel.getBy)) {
      return null;
    }
    final name = explainerName(state, widget.spokenList, use);
    return switch (read) {
      null => l10n.explainNotSaid(name),
      ReadLevel.little => l10n.explainLittle(name),
      _ => l10n.explainNoEnglish(name),
    };
  }

  Widget _ask(AppState state, LanguageView view) => ReadAskBox(
    key: ValueKey<String>('ask-box-${view.code}'),
    codes: _unasked(state, view),
    name: (code) => explainerName(state, widget.spokenList, code),
    onAnswer: _answer,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: FitTitle(l10n.languagesAddTitle)),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: state.settings,
          builder: (context, _) => LanguagePickList(
            views: languageViews(state, widget.spokenList),
            initialQuery: widget.initialQuery,
            opensAdded: true,
            isAdded: (v) => state.learningCodes.contains(v.code),
            onPick: _pick,
            keep: _asking?.view.code,
            below: (v) => _below(state, v),
          ),
        ),
      ),
    );
  }
}
