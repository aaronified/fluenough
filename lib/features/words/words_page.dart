import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_catalog.dart';
import '../../app/routes.dart';
import '../../app/unlocks.dart';
import '../../app/shell_tab.dart';
import '../../core/decks/wiktionary_link.dart';
import '../../core/dictionary/dictionary_entry.dart';
import '../../core/dictionary/dictionary_packs.dart';
import '../../core/dictionary/dictionary_standing.dart';
import '../../core/dictionary/pack_reader.dart';
import '../../core/progress/mastery.dart';
import '../../core/progress/recent_answers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/language_bar.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/target_text.dart';
import 'words_parts.dart';
import 'words_text.dart';

/// The Words tab: the dictionary of the language shown on the language bar
/// (docs/mockups/dictionary.md, wiki Plan-Dictionary).
///
/// It holds a view per language (the search typed, the pill and the letter
/// jumped to), so each language keeps its own while the bar switches. Nothing
/// is fetched until the tab is first shown.
class WordsPage extends StatefulWidget {
  const WordsPage({super.key});

  @override
  State<WordsPage> createState() => _WordsPageState();
}

/// What the learner has set on one language's dictionary.
class _View {
  String query = '';
  _Pill pill = _Pill.all;

  /// The entry the list starts from, set by "jump to a letter", and the
  /// letter it stands for.
  int from = 0;
  String? letter;
}

enum _Pill { all, decks, fresh, learning, known }

class _WordsPageState extends State<WordsPage> {
  final Map<String, _View> _views = <String, _View>{};
  ValueNotifier<ShellTab>? _tab;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tab != null) return;
    final state = AppScope.read(context);
    _tab = state.shellTab;
    state.shellTab.addListener(_maybeLoad);
    _maybeLoad();
  }

  /// Reads the dictionaries once the tab is shown, never before.
  void _maybeLoad() {
    if (_asked || !mounted) return;
    final state = AppScope.read(context);
    if (state.shellTab.value != ShellTab.words) return;
    _asked = true;
    unawaited(state.dictionaries.load());
  }

  @override
  void dispose() {
    _tab?.removeListener(_maybeLoad);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LanguageBarFrame(
          screen: LanguageBarScreen.words,
          child: ListenableBuilder(
            listenable: state.dictionaries,
            builder: (context, _) => _body(context, state),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context)!;
    final service = state.dictionaries;
    final code = state.shownLanguage;
    if (!service.available) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: l10n.wordsUnavailableTitle,
        body: l10n.wordsUnavailableBody,
      );
    }
    if (code == null) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: l10n.wordsNoLanguageTitle,
        body: l10n.wordsNoLanguageBody,
      );
    }
    final info = state.languageByCode(code);
    final name = info?.name ?? code;
    if (!service.loaded) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.wordsOpening),
      );
    }
    final installed = service.installedOf(code);
    if (installed != null) {
      return _DictionaryView(
        key: ValueKey<String>('$code/${installed.version}'),
        language: code,
        languageName: name,
        view: _views.putIfAbsent(code, _View.new),
      );
    }
    final listing = service.listingOf(code);
    if (listing == null) {
      if (service.loadingIndex && service.index == null) {
        return Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.wordsOpening),
        );
      }
      if (service.index == null && service.indexFailure != null) {
        return EmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.wordsIndexFailedTitle,
          body: dictionaryFailureText(l10n, service.indexFailure),
          action: FilledButton(
            onPressed: () => service.load(fresh: true),
            child: Text(l10n.commonRetry),
          ),
        );
      }
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: l10n.wordsNoPackTitle(name),
        body: l10n.wordsNoPackBody,
      );
    }
    return _DownloadPane(language: code, languageName: name);
  }
}

/// A language with a dictionary on offer and none on the phone: what it is,
/// what it costs, and the button; while it downloads, how far it has got.
class _DownloadPane extends StatelessWidget {
  const _DownloadPane({required this.language, required this.languageName});

  final String language;
  final String languageName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final service = AppScope.of(context).dictionaries;
    final listing = service.listingOf(language)!;
    final progress = service.progressOf(language);
    final failure = service.failureOf(language);
    final tooOld = service.stateOf(language) == DictionaryPackState.appTooOld;
    final size = sizeText(l10n, listing.bytes);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        24,
        24,
        24,
        24,
      ).clearingSystemBar(context),
      children: <Widget>[
        Icon(Icons.menu_book_outlined, size: 48, color: scheme.primary),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            l10n.wordsDownloadTitle(languageName),
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.wordsDownloadBody(wordCount(l10n, listing.words), size),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        if (sourcesLine(l10n, listing.sources) case final line?)
          Text(
            line,
            style: theme.textTheme.bodySmall!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        if (!listing.complete)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: Text(
              l10n.wordsPartial,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 24),
        if (tooOld)
          Text(l10n.wordsFailureAppTooOld, style: theme.textTheme.bodyMedium)
        else if (progress != null) ...<Widget>[
          LinearProgressIndicator(
            value: progress.totalBytes <= 0
                ? null
                : (progress.bytes / progress.totalBytes).clamp(0.0, 1.0),
            semanticsLabel: l10n.wordsDownloadingLabel(languageName),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wordsDownloadProgress(progress.done, progress.total),
            style: theme.textTheme.bodySmall,
          ),
        ] else ...<Widget>[
          if (failure != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: Text(
                dictionaryFailureText(l10n, failure),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.error,
                ),
              ),
            ),
          FilledButton(
            onPressed: () => service.download(language),
            child: Text(
              failure == null
                  ? l10n.wordsDownloadButton(size)
                  : l10n.commonRetry,
            ),
          ),
        ],
      ],
    );
  }
}

/// An installed dictionary: search, the pills, and the words.
class _DictionaryView extends StatefulWidget {
  const _DictionaryView({
    super.key,
    required this.language,
    required this.languageName,
    required this.view,
  });

  final String language;
  final String languageName;
  final _View view;

  @override
  State<_DictionaryView> createState() => _DictionaryViewState();
}

class _DictionaryViewState extends State<_DictionaryView> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.view.query,
  );
  Timer? _debounce;
  bool _started = false;
  bool _opened = false;
  DictionaryPackReader? _reader;

  /// The words in the learner's decks, by entry number: null until worked
  /// out. [_levelsKey] says what it was worked out from.
  Map<int, MasteryLevel>? _levels;
  String? _levelsKey;
  int _levelsRun = 0;
  String? _pendingKey;
  Timer? _standingTimer;
  Map<int, List<String>>? _wordMap;
  String? _wordMapKey;

  List<DictionaryHit>? _hits;
  int _searchRun = 0;

  final Map<int, Future<DictionaryEntry?>> _entries =
      <int, Future<DictionaryEntry?>>{};
  List<int>? _numbers;
  Map<int, MasteryLevel>? _numbersOf;
  _Pill? _numbersPill;

  _View get _view => widget.view;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_open());
  }

  Future<void> _open() async {
    final state = AppScope.read(context);
    // The decks of the language are read lazily: the standing needs them.
    unawaited(state.ensureLoaded(widget.language));
    DictionaryPackReader? reader;
    try {
      reader = await state.dictionaries.reader(widget.language);
    } on Object catch (e) {
      // A pack that cannot be read: the tab offers to download it again.
      state.log.warning('Dictionary ${widget.language}: cannot be read: $e');
    }
    if (!mounted) return;
    setState(() {
      _reader = reader;
      _opened = true;
    });
    if (reader != null && _view.query.trim().isNotEmpty) {
      unawaited(_search(_view.query));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _standingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Works out where each word of the pack stands, again when the answers or
  /// the decks changed, and only while the Words tab is the one shown: a
  /// review answer on Today costs this tab nothing. A change waits a moment,
  /// so that a run of answers is one pass, and a pass that a newer change
  /// has passed by is dropped.
  void _refreshStanding(AppState state, DictionaryPackReader reader) {
    if (state.shellTab.value != ShellTab.words) return;
    final key =
        '${state.progress.log.length}/'
        '${state.decksOf(widget.language).length}';
    if (key == _levelsKey || key == _pendingKey) return;
    _pendingKey = key;
    _standingTimer?.cancel();
    _standingTimer = Timer(
      _levels == null ? Duration.zero : const Duration(milliseconds: 400),
      () => unawaited(_recompute(state, reader, key)),
    );
  }

  Future<void> _recompute(
    AppState state,
    DictionaryPackReader reader,
    String key,
  ) async {
    final run = ++_levelsRun;
    try {
      final decks = state.decksOf(widget.language);
      final cards = [for (final entry in decks) ...entry.cards];
      final standing = DictionaryStanding(cards, state.recentAnswers);
      // Which entries the deck words are depends on the words and the pack,
      // not on the answers: worked out once per set of decks.
      final mapKey = '${decks.length}/${cards.length}';
      if (_wordMap == null || _wordMapKey != mapKey) {
        final map = await standing.wordMap(reader);
        if (!mounted || run != _levelsRun) return;
        _wordMap = map;
        _wordMapKey = mapKey;
      }
      final levels = standing.levelsOf(_wordMap!);
      if (!mounted || run != _levelsRun) return;
      setState(() {
        _levels = levels;
        _levelsKey = key;
        _pendingKey = null;
      });
    } on Object catch (e) {
      _pendingKey = null;
      state.log.warning('Dictionary: reading the standing failed: $e');
    }
  }

  void _onQuery(String text) {
    _view.query = text;
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      _searchRun++;
      setState(() => _hits = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 200), () {
      unawaited(_search(text));
    });
    setState(() {});
  }

  Future<void> _search(String text) async {
    final reader = _reader;
    if (reader == null) return;
    final run = ++_searchRun;
    try {
      final hits = await reader.search(text, limit: 60);
      if (!mounted || run != _searchRun) return;
      setState(() => _hits = hits);
    } on Object catch (e) {
      AppScope.read(context).log.warning('Dictionary: search failed: $e');
      if (!mounted || run != _searchRun) return;
      setState(() => _hits = const <DictionaryHit>[]);
    }
  }

  Future<DictionaryEntry?> _entry(DictionaryPackReader reader, int n) {
    if (_entries.length > 600) _entries.clear();
    return _entries.putIfAbsent(n, () async {
      try {
        return await reader.entry(n);
      } on Object catch (e) {
        AppScope.read(context).log.warning('Dictionary: entry $n: $e');
        return null;
      }
    });
  }

  bool _fits(_Pill pill, MasteryLevel? level) => switch (pill) {
    _Pill.all => true,
    _Pill.decks => level != null,
    _Pill.fresh => level == MasteryLevel.fresh,
    _Pill.learning => level == MasteryLevel.learning,
    _Pill.known => level == MasteryLevel.known,
  };

  /// The entry numbers the pill keeps, in the pack's order, or null for all.
  List<int>? _numbersFor(_Pill pill) {
    if (pill == _Pill.all) return null;
    final levels = _levels;
    if (levels == null) return const <int>[];
    if (identical(_numbersOf, levels) && _numbersPill == pill) return _numbers;
    final numbers = <int>[
      for (final e in levels.entries)
        if (_fits(pill, e.value)) e.key,
    ]..sort();
    _numbersOf = levels;
    _numbersPill = pill;
    return _numbers = numbers;
  }

  /// The words the course plans up to B1, when the course's path is known
  /// and gives a number; null otherwise, and the line is left out.
  int? _coursePlanned(AppState state) {
    final code = widget.language;
    final native = state.courseNative(code);
    final entries = <DeckEntry>[
      for (final e in state.decksOf(code))
        if (e.language.code == code && e.deck.native.code == native) e,
    ];
    if (entries.isEmpty) return null;
    final planned = state.pathOf(entries.first)?.plannedWords ?? 0;
    return planned > 0 ? planned : null;
  }

  int _count(_Pill pill, DictionaryPackReader reader) {
    final levels = _levels;
    if (pill == _Pill.all) return reader.manifest.entryCount;
    if (levels == null) return 0;
    return levels.values.where((l) => _fits(pill, l)).length;
  }

  String _pillLabel(AppLocalizations l10n, _Pill pill) => switch (pill) {
    _Pill.all => l10n.wordsPillAll,
    _Pill.decks => l10n.wordsPillInDecks,
    _Pill.fresh => l10n.unitNew,
    _Pill.learning => l10n.wordsLearning,
    _Pill.known => l10n.unitKnown,
  };

  void _openEntry(int number, {String? form}) =>
      AppNavigator.openDictionaryEntry(
        context,
        widget.language,
        number,
        typedForm: form,
      );

  Future<void> _showInfo() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(l10n.wordsInfoTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              _InfoRow(MasteryLevel.fresh, l10n.wordsInfoNew),
              _InfoRow(MasteryLevel.learning, l10n.wordsInfoLearning),
              _InfoRow(
                MasteryLevel.known,
                l10n.unitKnownMeans((kKnownRecall * 100).round()),
              ),
              const SizedBox(height: 8),
              Text(l10n.wordsInfoMatched, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(l10n.wordsInfoNoDeck, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonClose),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showJump(DictionaryPackReader reader) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final jump = reader.manifest.jump;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(l10n.wordsJumpTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final j in jump)
                    SizedBox(
                      width: 64,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          setState(() {
                            _view.from = j.entry;
                            _view.letter = j.letter;
                          });
                        },
                        child: Text(j.letter),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _view.from = 0;
                    _view.letter = null;
                  });
                },
                child: Text(l10n.wordsJumpClear),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    if (!_opened) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.wordsOpening),
      );
    }
    final reader = _reader;
    if (reader == null) return _broken(context, state);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        state.progress,
        state.shellTab,
      ]),
      builder: (context, _) {
        _refreshStanding(state, reader);
        return _content(context, state, reader);
      },
    );
  }

  Widget _broken(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context)!;
    final service = state.dictionaries;
    return EmptyState(
      icon: Icons.error_outline,
      title: l10n.wordsBrokenTitle,
      body: l10n.wordsBrokenBody,
      action: FilledButton(
        onPressed: () async {
          await service.delete(widget.language);
          await service.download(widget.language);
        },
        child: Text(l10n.wordsBrokenAction),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppState state,
    DictionaryPackReader reader,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final service = state.dictionaries;
    final searching = _view.query.trim().isNotEmpty;
    final listing = service.listingOf(widget.language);
    final updateReady =
        service.stateOf(widget.language) == DictionaryPackState.updateReady;
    final downloading = service.isDownloading(widget.language);
    final manifest = reader.manifest;

    final banners = <Widget>[
      if (updateReady && listing != null)
        _Banner(
          icon: Icons.system_update_alt,
          text: l10n.wordsUpdateBody(sizeText(l10n, listing.bytes)),
          action: downloading
              ? null
              : TextButton(
                  onPressed: () => service.download(widget.language),
                  child: Text(l10n.wordsUpdateButton),
                ),
        ),
      if (!manifest.complete)
        _Banner(icon: Icons.eco_outlined, text: l10n.wordsPartial),
      if (!manifest.reviewed)
        _Banner(icon: Icons.fact_check_outlined, text: l10n.wordsNotReviewed),
    ];

    final Widget list;
    if (searching) {
      list = _searchList(context, state, reader);
    } else {
      final numbers = _numbersFor(_view.pill);
      final count = numbers == null
          ? manifest.entryCount - _view.from
          : numbers.length;
      if (_view.pill != _Pill.all && _levels == null) {
        list = const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      } else if (count <= 0) {
        list = SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.wordsPillEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        );
      } else {
        list = SliverList.builder(
          itemCount: count,
          itemBuilder: (context, i) {
            final n = numbers == null ? _view.from + i : numbers[i];
            return _EntryRow(
              key: ValueKey<int>(n),
              entry: _entry(reader, n),
              level: _levels?[n],
              inDecksKnown: _levels != null,
              onTap: () => _openEntry(n),
            );
          },
        );
      }
    }

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: _onQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: l10n.wordsSearchLabel(widget.languageName),
                      suffixIcon: _view.query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.wordsSearchClear,
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _controller.clear();
                                _onQuery('');
                              },
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.wordsInfoTooltip,
                  icon: const Icon(Icons.info_outline),
                  onPressed: _showInfo,
                ),
              ],
            ),
          ),
        ),
        for (final banner in banners)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
              child: banner,
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                for (final pill in _Pill.values)
                  FilterChip(
                    selected: _view.pill == pill,
                    label: Text(
                      _levels == null && pill != _Pill.all
                          ? _pillLabel(l10n, pill)
                          : l10n.wordsPillWithCount(
                              _pillLabel(l10n, pill),
                              wordCount(l10n, _count(pill, reader)),
                            ),
                    ),
                    onSelected: (_) => setState(() => _view.pill = pill),
                  ),
              ],
            ),
          ),
        ),
        if (_coursePlanned(state) case final planned?)
          if (_levels != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                child: Text(
                  l10n.wordsCourseLine(
                    wordCount(l10n, planned),
                    wordCount(l10n, _count(_Pill.decks, reader)),
                  ),
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        if (!searching)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (manifest.jump.isNotEmpty && _view.pill == _Pill.all)
                      TextButton.icon(
                        onPressed: () => _showJump(reader),
                        icon: const Icon(Icons.sort_by_alpha),
                        label: Text(l10n.wordsJumpButton),
                      ),
                    if (_view.letter != null && _view.pill == _Pill.all)
                      InputChip(
                        label: Text(l10n.wordsJumpFrom(_view.letter!)),
                        onDeleted: () => setState(() {
                          _view.from = 0;
                          _view.letter = null;
                        }),
                        deleteButtonTooltipMessage: l10n.wordsJumpClear,
                      ),
                  ],
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.only(top: 8),
          sliver: list,
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
        ),
      ],
    );
  }

  Widget _searchList(
    BuildContext context,
    AppState state,
    DictionaryPackReader reader,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hits = _hits;
    if (hits == null) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_view.pill != _Pill.all && _levels == null) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final shown = <DictionaryHit>[
      for (final hit in hits)
        if (_view.pill == _Pill.all ||
            (_levels != null && _fits(_view.pill, _levels![hit.entry.number])))
          hit,
    ];
    if (shown.isEmpty) {
      final url = wiktionaryUrl(
        _view.query,
        edition: 'en',
        section: widget.languageName,
      );
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              Text(
                l10n.wordsNoResultsTitle,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.wordsNoResultsBody(_view.query.trim()),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (url != null && _view.pill == _Pill.all)
                TextButton.icon(
                  onPressed: () => state.links.open(url.toString()),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.wordsSearchWiktionary),
                ),
            ],
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final hit = shown[i];
        return _EntryRow(
          key: ValueKey<int>(hit.entry.number),
          loaded: hit.entry,
          level: _levels?[hit.entry.number],
          inDecksKnown: _levels != null,
          matchedForm: hit.match == DictionaryMatch.form
              ? hit.form?.form
              : null,
          onTap: () => _openEntry(
            hit.entry.number,
            form: hit.match == DictionaryMatch.form ? hit.form?.form : null,
          ),
        );
      },
    );
  }
}

/// A quiet line above the list: an update, a partial pack, an unreviewed one.
class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ?action,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.level, this.text);

  final MasteryLevel level;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        StatusPill(level: level),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

/// One word of the list: its headword, reading, part of speech and first
/// meaning, and where it stands in the learner's decks.
class _EntryRow extends StatelessWidget {
  const _EntryRow({
    super.key,
    this.entry,
    this.loaded,
    required this.level,
    required this.inDecksKnown,
    required this.onTap,
    this.matchedForm,
  });

  /// The entry, still to be read from its shard, or [loaded] when it is at
  /// hand (a search hit).
  final Future<DictionaryEntry?>? entry;
  final DictionaryEntry? loaded;
  final MasteryLevel? level;

  /// Whether the standing has been worked out: before it, no marker shows.
  final bool inDecksKnown;
  final VoidCallback onTap;

  /// The inflected form the learner typed, when it brought this word.
  final String? matchedForm;

  @override
  Widget build(BuildContext context) {
    final ready = loaded;
    if (ready != null) return _row(context, ready);
    return FutureBuilder<DictionaryEntry?>(
      future: entry,
      builder: (context, snapshot) {
        final e = snapshot.data;
        if (e == null) {
          return SizedBox(
            height: snapshot.connectionState == ConnectionState.done ? 0 : 72,
          );
        }
        return _row(context, e);
      },
    );
  }

  Widget _row(BuildContext context, DictionaryEntry e) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.read(context);
    final info = state.shownLanguage == null
        ? null
        : state.languageByCode(state.shownLanguage!);
    final sound = <String>[
      ?e.reading,
      if (e.ipa != null) '/${e.ipa}/',
    ].join(l10n.commonListSeparator);
    final gloss = e.senses.isEmpty ? '' : e.senses.first.gloss;
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (matchedForm != null)
                  Text(l10n.wordsMatchedForm(matchedForm!), style: muted),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: info == null
                          ? Text(e.headword, style: theme.textTheme.titleLarge)
                          : TargetText(
                              e.headword,
                              language: info,
                              fontSize: 22,
                              textAlign: TextAlign.start,
                            ),
                    ),
                    if (level != null) StatusPill(level: level!),
                  ],
                ),
                if (sound.isNotEmpty) Text(sound, style: muted),
                Text(
                  gloss.isEmpty
                      ? posLine(l10n, e.pos, e.gender)
                      : l10n.wordsRowLine(
                          posLine(l10n, e.pos, e.gender),
                          gloss,
                        ),
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (inDecksKnown)
                  Text(
                    level != null ? l10n.wordsInDeck : l10n.wordsNotInDeck,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
