import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, RenderBox, RenderSliver;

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
import '../../core/dictionary/headword_group.dart';
import '../../core/dictionary/pack_reader.dart';
import '../../core/dictionary/rail_letters.dart';
import '../../core/progress/mastery.dart';
import '../../core/progress/recent_answers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/language_bar.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/deck_tile.dart' show DeckGlyph;
import '../../ui/widgets/language_glyph.dart';
import 'alphabet_rail.dart';
import 'word_card.dart';
import 'words_parts.dart';
import 'words_summary.dart';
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
    final english = info?.name ?? code;
    final name = l10n.languageNameOf(code, english);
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
        section: english,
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
class _DownloadPane extends StatefulWidget {
  const _DownloadPane({required this.language, required this.languageName});

  final String language;
  final String languageName;

  @override
  State<_DownloadPane> createState() => _DownloadPaneState();
}

class _DownloadPaneState extends State<_DownloadPane> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get language => widget.language;
  String get languageName => widget.languageName;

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
    final state = AppScope.of(context);
    final info = state.languageByCode(language);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        16,
        4,
        16,
        24,
      ).clearingSystemBar(context),
      children: <Widget>[
        WordsSearchPill(
          controller: _controller,
          enabled: false,
          hint: l10n.wordsSearchDisabled,
          clearTooltip: l10n.wordsSearchClear,
          onChanged: (_) {},
          onClear: () {},
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsetsDirectional.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  DeckGlyph(
                    glyph: info == null ? '' : languageGlyph(info, state),
                    language: info,
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.wordsDownloadTitle(languageName),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.wordsDownloadBody(wordCount(l10n, listing.words), size),
                style: theme.textTheme.bodyLarge,
              ),
              if (sourceLine(l10n, listing.sources) case final line?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 8),
                  child: Text(
                    line,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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
              const SizedBox(height: 16),
              if (tooOld)
                Text(
                  l10n.wordsFailureAppTooOld,
                  style: theme.textTheme.bodyMedium,
                )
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
          ),
        ),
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
    required this.section,
    required this.view,
  });

  final String language;
  final String languageName;

  /// The language's English name, which heads its section on Wiktionary.
  final String section;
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
    // Frames that take long while the tab is used show in the app log.
    state.marks?.watchFrames('words tab', window: const Duration(seconds: 60));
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
      _sections = reader == null
          ? const <RailSection>[]
          : railSections(reader.manifest, railSets[widget.language]);
      _opened = true;
    });
    if (reader != null) unawaited(_countWords(reader, widget.language));
    if (reader != null && _view.query.trim().isNotEmpty) {
      unawaited(_search(_view.query));
    }
  }

  /// How many words (cards) each letter holds, once counted; null until then
  /// (the header shows no count rather than a count of entries that the list
  /// does not draw as such), and their total.
  List<int>? _words;
  int? _totalWords;

  Future<void> _countWords(DictionaryPackReader reader, String language) async {
    final state = AppScope.read(context);
    try {
      final starts = await reader.cardStarts(
        yieldNow: () => Future<void>.delayed(Duration.zero),
      );
      if (!mounted || !identical(reader, _reader)) return;
      final words = sectionWords(_sections, starts);
      setState(() {
        _words = words;
        _totalWords = starts.fold<int>(0, (a, b) => a + b);
      });
    } on Object catch (e) {
      // The headers stay without a count; the list itself is unaffected.
      state.log.warning('Dictionary $language: cannot count words: $e');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _standingTimer?.cancel();
    _scroll.dispose();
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
        final watch = Stopwatch()..start();
        Map<int, List<String>>? map;
        try {
          map = await standing.wordMap(reader);
        } finally {
          // Visible in the app log, so that a slow pack shows next time, also
          // when the build fails.
          state.marks?.record(
            'words: index build',
            watch.elapsedMilliseconds,
            extra: <String, Object?>{
              'lang': widget.language,
              'deckWords': standing.wordCount,
              'matched': map?.length ?? 'failed',
            },
          );
        }
        if (!mounted || run != _levelsRun) return;
        _wordMap = map;
        _wordMapKey = mapKey;
      }
      final levels = standing.levelsOf(_wordMap!);
      if (!mounted || run != _levelsRun) return;
      setState(() {
        _standing = standing;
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
    if (_entries.length > 600) {
      _entries.clear();
      _groups.clear();
    }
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

  /// The pill counts, worked out once for each set of levels.
  final Map<_Pill, int> _counts = <_Pill, int>{};
  Map<int, MasteryLevel>? _countsOf;

  int _count(_Pill pill, DictionaryPackReader reader) {
    final levels = _levels;
    if (pill == _Pill.all) {
      return _totalWords ?? reader.manifest.entryCount;
    }
    if (levels == null) return 0;
    if (!identical(levels, _countsOf)) {
      _counts.clear();
      _countsOf = levels;
    }
    return _counts.putIfAbsent(
      pill,
      () => levels.values.where((l) => _fits(pill, l)).length,
    );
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
    final sources = _reader == null
        ? null
        : sourceLine(l10n, _reader!.manifest.sources);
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
              if (sources != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(sources, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      AppNavigator.openResearch(this.context);
                    },
                    child: Text(l10n.dictionariesSources),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonClose),
                  ),
                ],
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

  // --- the list, its letters and the rail ---

  /// The rail's letters, with where each starts in the pack.
  List<RailSection> _sections = const <RailSection>[];

  /// The section the list is at, an index into [_sections].
  int _active = 0;
  bool _jumping = false;
  final Map<int, GlobalKey> _headerKeys = <int, GlobalKey>{};
  final Map<int, Future<List<DictionaryEntry>?>> _groups =
      <int, Future<List<DictionaryEntry>?>>{};
  DictionaryStanding? _standing;

  late final ScrollController _scroll = ScrollController()
    ..addListener(_onScroll);

  /// The scroll offset at which each letter starts, for each header that is
  /// built now: where its group begins in the scrollable's content, the same
  /// whether the header is pinned at the top or not (the viewport's
  /// `getOffsetToReveal` is not, for a pinned header).
  Map<int, double> _builtOffsets() {
    final built = <int, double>{};
    for (final MapEntry(key: i, value: key) in _headerKeys.entries) {
      RenderObject? node = key.currentContext?.findRenderObject();
      if (node == null || !node.attached) continue;
      // The letter's group is the sliver the scrollable itself holds, and its
      // header is the group's first child: the group's start is the header's.
      RenderSliver? group;
      while (node != null && node is! RenderAbstractViewport) {
        if (node is RenderSliver) group = node;
        node = node.parent;
      }
      if (group != null && group.attached) {
        built[i] = group.constraints.precedingScrollExtent;
      }
    }
    return built;
  }

  /// Where the letters were last looked at on a scroll: a few pixels of
  /// scrolling change nothing, so a frame of a fling costs next to nothing.
  double _checkedAt = -1e9;

  void _onScroll() {
    if (_jumping || _sections.isEmpty || !_scroll.hasClients) return;
    if ((_scroll.offset - _checkedAt).abs() < 32) return;
    _checkedAt = _scroll.offset;
    final built = _builtOffsets();
    if (built.isEmpty) return;
    final y = _scroll.offset + 4;
    var best = -1;
    for (final MapEntry(key: i, value: at) in built.entries) {
      if (at <= y && i > best) best = i;
    }
    if (best < 0) {
      final first = built.keys.reduce(math.min);
      best = first == 0 ? 0 : first - 1;
    }
    final moved = _updateRange(built);
    if ((best != _active || moved) && mounted) {
      // Only a rebuild: the list is never moved from here, so a fling goes on.
      setState(() => _active = best);
    }
  }

  /// How tall a letter's words are, about, for a letter that is not drawn as
  /// rows, and the height of a row that is not read yet: the same number, so
  /// that a letter changing between the two keeps its height.
  double _rowEstimate(BuildContext context) =>
      88 * MediaQuery.textScalerOf(context).scale(16) / 16;

  /// The letters drawn as rows: the first and last whose words overlap the
  /// screen, a screen above and a screen below (see [_updateRange]). Every
  /// other letter is one blank block, so that a jump over thousands of words
  /// lays out only a few hundred rows, never all of those between.
  int _lo = 0;
  int _hi = 1;

  bool _drawn(int i) => i >= _lo && i <= _hi;

  bool _syncQueued = false;

  /// After a build that shows the letters, looks again at which of them are
  /// on the screen: the list can change under the same scroll offset with no
  /// scroll event (a pill and back, a cleared search, a rotation, another text
  /// size), and a letter that is on the screen must not be blank. It builds
  /// again only if the range changed, so it settles.
  void _queueRangeSync() {
    if (_syncQueued) return;
    _syncQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncQueued = false;
      if (!mounted || _jumping) return;
      if (_updateRange(_builtOffsets())) setState(() {});
    });
  }

  /// The height each letter's words were last seen to have, for the block
  /// that stands in for them: a letter that is no longer drawn keeps it, so
  /// that nothing above the screen changes height when it goes.
  final Map<int, double> _measured = <int, double>{};

  /// Works out which letters overlap the screen, with a screen of room each
  /// way, from the places of the letters [built]. True when that changed.
  bool _updateRange(Map<int, double> built) {
    if (!_scroll.hasClients || built.isEmpty || _sections.isEmpty) return false;
    final position = _scroll.position;
    final room = position.viewportDimension;
    final top = position.pixels - room;
    final bottom = position.pixels + position.viewportDimension + room;
    var lo = _sections.length;
    var hi = -1;
    for (var i = 0; i < _sections.length; i++) {
      final start = built[i];
      if (start == null) continue;
      final end = built[i + 1] ?? double.infinity;
      if (end >= top && start <= bottom) {
        lo = math.min(lo, i);
        hi = math.max(hi, i);
      }
    }
    if (hi < 0) return false;
    if (lo == _lo && hi == _hi) return false;
    _lo = lo;
    _hi = hi;
    return true;
  }

  /// The letter the list was last asked to take to.
  int? _wanted;
  bool _jumpBusy = false;
  int _settled = 0;
  int _steps = 0;
  int? _lastWanted;

  /// Takes the list to the first word of section [target]. Picks that come
  /// while a jump runs (a finger dragging along the rail) only change the
  /// target: one loop, a step a frame, moves the list until its header has
  /// stayed at the top for two frames (the height of rows above it changes as
  /// they are read), and it ends, whatever happens, with the flags reset.
  void _jump(int target) {
    _wanted = target;
    _settled = 0;
    _steps = 0;
    if (mounted) {
      setState(() {
        _active = target;
        _lo = target;
        _hi = math.min(target + 1, _sections.length - 1);
      });
    }
    if (_jumpBusy) return;
    _jumpBusy = true;
    _jumping = true;
    _settleStep();
  }

  void _settleStep() {
    var again = false;
    try {
      if (!mounted || !_scroll.hasClients) return;
      final want = _wanted!;
      final at = _builtOffsets()[want];
      if (at != null) {
        final position = _scroll.position;
        final to = math.max(
          position.minScrollExtent,
          math.min(at, position.maxScrollExtent),
        );
        if (want == _lastWanted && (to - position.pixels).abs() < 1) {
          _settled++;
        } else {
          _settled = 0;
          _scroll.jumpTo(to);
        }
      }
      _lastWanted = want;
      if (_updateRange(_builtOffsets())) setState(() {});
      again = _settled < 2 && ++_steps < 40;
    } finally {
      if (again) {
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => _settleStep())
          ..scheduleFrame();
      } else {
        _jumpBusy = false;
        _jumping = false;
      }
    }
  }

  /// The entries that share the headword of entry [n], when [n] is the first
  /// of them; null when an entry before it has the same headword, so that the
  /// group is drawn once, from the first.
  Future<List<DictionaryEntry>?> _group(DictionaryPackReader reader, int n) {
    if (_groups.length > 600) _groups.clear();
    return _groups.putIfAbsent(n, () {
      final group = headwordGroup(
        n,
        reader.manifest.entryCount,
        (k) => _entry(reader, k),
      );
      // Keep the answer, so that a row that comes back into view is drawn at
      // once, with its words, not as a blank block that fills in a moment
      // later (and changes height as it does).
      unawaited(
        group.then<void>((entries) {
          if (_resolved.length > 4000) _resolved.clear();
          _resolved[n] = entries;
        }, onError: (Object _) {}),
      );
      return group;
    });
  }

  /// The groups read so far, by the number of their first entry (null for an
  /// entry that an earlier group draws).
  final Map<int, List<DictionaryEntry>?> _resolved =
      <int, List<DictionaryEntry>?>{};

  /// Whether the row of entry [n] has been read, and what it holds.
  ({bool hit, List<DictionaryEntry>? entries}) _peek(int n) =>
      _resolved.containsKey(n)
      ? (hit: true, entries: _resolved[n])
      : (hit: false, entries: null);

  /// The height of a loaded row of one meaning, taken once, and the text
  /// scale (as the estimate) it was taken at. Only the placeholder of a row
  /// uses it.
  double? _learnedHeight;
  double _learnedScale = 0;

  /// A row of one meaning that has been drawn is [height] tall: that is what
  /// a row not read yet is made to be from now on, so that a row filling in
  /// changes nothing. Taken once; nothing is rebuilt for it.
  void _learnRowHeight(double height) {
    if (_learnedHeight != null || height < 40) return;
    _learnedHeight = height;
    _learnedScale = _rowHeight;
  }

  /// The height of a row that is not read yet ([_rowEstimate]).
  double _rowHeight = 88;

  Widget _row(DictionaryPackReader reader, int n) => _WordRow(
    key: ValueKey<int>(n),
    // Only a row's own placeholder takes the learned height; the blank
    // blocks of letters (and so the list's extent) keep the estimate, so
    // that nothing above the viewport changes size.
    placeholder: _learnedHeight != null && _learnedScale == _rowHeight
        ? _learnedHeight!
        : _rowHeight,
    group: () => _group(reader, n),
    peek: () => _peek(n),
    onHeight: _learnRowHeight,
    levels: _levels,
    standing: _standing,
    onTap: _openEntry,
  );

  /// The standing of the deck words, for the summary card and its bar.
  WordStanding? _standingCounts() {
    final levels = _levels;
    if (levels == null) return null;
    var known = 0;
    var learning = 0;
    var fresh = 0;
    for (final level in levels.values) {
      switch (level) {
        case MasteryLevel.known:
          known++;
        case MasteryLevel.learning:
          learning++;
        case MasteryLevel.fresh:
          fresh++;
      }
    }
    return (known: known, learning: learning, fresh: fresh);
  }

  /// The slivers of the words: by letter, each with its sticky header, when
  /// all words are shown; else one list.
  List<Widget> _listSlivers(
    BuildContext context,
    DictionaryPackReader reader, {
    required double endPad,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final manifest = reader.manifest;
    final EdgeInsetsGeometry padding = EdgeInsetsDirectional.fromSTEB(
      16,
      0,
      endPad,
      0,
    );
    if (_view.pill != _Pill.all) {
      _lo = 0;
      _hi = 1;
      final numbers = _numbersFor(_view.pill) ?? const <int>[];
      if (_levels == null) {
        return const <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ];
      }
      if (numbers.isEmpty) return <Widget>[_emptyList(l10n, theme)];
      return <Widget>[
        SliverPadding(
          padding: padding,
          sliver: SliverList.builder(
            itemCount: numbers.length,
            itemBuilder: (context, i) => _row(reader, numbers[i]),
          ),
        ),
      ];
    }
    if (_sections.isEmpty) {
      _lo = 0;
      _hi = 1;
      if (manifest.entryCount == 0) return <Widget>[_emptyList(l10n, theme)];
      return <Widget>[
        SliverPadding(
          padding: padding,
          sliver: SliverList.builder(
            itemCount: manifest.entryCount,
            itemBuilder: (context, i) => _row(reader, i),
          ),
        ),
      ];
    }
    _rowHeight = _rowEstimate(context);
    _queueRangeSync();
    final scaler = MediaQuery.textScalerOf(context);
    final headerExtent =
        (scaler.scale((theme.textTheme.titleMedium?.fontSize ?? 16) * 1.3) + 18)
            .ceilToDouble();
    final places = _builtOffsets();
    for (var i = 0; i + 1 < _sections.length; i++) {
      final start = places[i];
      final next = places[i + 1];
      if (_drawn(i) && start != null && next != null) {
        _measured[i] = math.max(0.0, next - start - headerExtent);
      }
    }
    return <Widget>[
      for (final (i, section) in _sections.indexed)
        // One group for a letter: its header pins only while its words are
        // on screen. Pinned headers of separate slivers stack instead, and
        // after a few letters they cover the whole list.
        SliverMainAxisGroup(
          slivers: <Widget>[
            SliverPersistentHeader(
              pinned: true,
              delegate: _LetterHeader(
                extent: headerExtent,
                background: scheme.surface,
                child: KeyedSubtree(
                  key: _headerKeys.putIfAbsent(i, GlobalKey.new),
                  child: _LetterHeaderText(
                    letter: section.letter,
                    words: _words == null ? '' : letterWords(l10n, _words![i]),
                  ),
                ),
                signature:
                    '${section.letter}/${section.count}/${_words?[i]}/'
                    '$headerExtent',
              ),
            ),
            if (_drawn(i))
              SliverPadding(
                padding: padding,
                sliver: SliverList.builder(
                  itemCount: section.count,
                  itemBuilder: (context, k) => _row(reader, section.start + k),
                ),
              )
            else
              SliverToBoxAdapter(
                child: SizedBox(
                  height: _measured[i] ?? section.count * _rowHeight,
                ),
              ),
          ],
        ),
    ];
  }

  Widget _emptyList(AppLocalizations l10n, ThemeData theme) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.wordsPillEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );

  Widget _chips(AppLocalizations l10n, DictionaryPackReader reader) =>
      ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          colors: <Color>[Colors.white, Colors.white, Colors.transparent],
          stops: <double>[0, 0.88, 1],
        ).createShader(rect),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: Row(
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
              const SizedBox(width: 24),
            ],
          ),
        ),
      );

  Widget _content(
    BuildContext context,
    AppState state,
    DictionaryPackReader reader,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final service = state.dictionaries;
    final searching = _view.query.trim().isNotEmpty;
    // A list that is not the lettered one has no letters to draw: start over.
    if (searching) {
      _lo = 0;
      _hi = 1;
    }
    final listing = service.listingOf(widget.language);
    final updateReady =
        service.stateOf(widget.language) == DictionaryPackState.updateReady;
    final downloading = service.isDownloading(widget.language);
    final manifest = reader.manifest;
    final info = state.languageByCode(widget.language);
    final showRail =
        !searching && _view.pill == _Pill.all && _sections.length > 1;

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
    ];
    final planned = _coursePlanned(state);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
          child: WordsSearchPill(
            controller: _controller,
            hint: l10n.wordsSearchLabel(widget.languageName),
            clearTooltip: l10n.wordsSearchClear,
            onChanged: _onQuery,
            onClear: () {
              _controller.clear();
              _onQuery('');
            },
          ),
        ),
        Expanded(
          child: Stack(
            children: <Widget>[
              CustomScrollView(
                controller: _scroll,
                slivers: <Widget>[
                  if (!searching)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16,
                        ),
                        child: WordsSummary(
                          glyph: info == null ? '' : languageGlyph(info, state),
                          language: info,
                          languageName: widget.languageName,
                          headwords: _totalWords ?? manifest.entryCount,
                          standing: _standingCounts(),
                          sources: manifest.sources,
                          onInfo: _showInfo,
                        ),
                      ),
                    ),
                  for (final banner in banners)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          0,
                          16,
                          8,
                        ),
                        child: banner,
                      ),
                    ),
                  SliverToBoxAdapter(child: _chips(l10n, reader)),
                  if (planned != null && _levels != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          8,
                          16,
                          0,
                        ),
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
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  if (searching)
                    _searchList(context, state, reader)
                  else
                    ..._listSlivers(
                      context,
                      reader,
                      endPad: showRail ? 38 : 16,
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 24 + MediaQuery.paddingOf(context).bottom,
                    ),
                  ),
                ],
              ),
              if (showRail)
                Positioned.fill(
                  child: AlphabetRail(
                    sections: _sections,
                    active: math.min(_active, _sections.length - 1),
                    scroll: _scroll,
                    onPick: _jump,
                  ),
                ),
            ],
          ),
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
    const padding = EdgeInsetsDirectional.symmetric(horizontal: 16);
    if (hits == null || (_view.pill != _Pill.all && _levels == null)) {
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
        section: widget.section,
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
    return SliverPadding(
      padding: padding,
      sliver: SliverList.builder(
        itemCount: shown.length,
        itemBuilder: (context, i) {
          final hit = shown[i];
          final level = _levels?[hit.entry.number];
          final form = hit.match == DictionaryMatch.form
              ? hit.form?.form
              : null;
          return WordCard(
            key: ValueKey<int>(hit.entry.number),
            entries: <DictionaryEntry>[hit.entry],
            level: level,
            standingKnown: _levels != null,
            onlyInside: _onlyInside(hit.entry, level),
            matchedForm: form,
            onTap: (n) => _openEntry(n, form: form),
          );
        },
      ),
    );
  }

  /// Whether the word is in the decks only inside phrases or sentences.
  bool _onlyInside(DictionaryEntry entry, MasteryLevel? level) =>
      level == MasteryLevel.fresh &&
      _standing != null &&
      !_standing!.hasWordCard(entry);
}

/// A word of the list, read from its shard: a [WordCard] of its headword
/// group, nothing for an entry the group of an earlier one already draws.
///
/// The read starts after the frame the row was built in, and only if the row
/// is still there. A jump to a far letter makes the list build every row
/// before it in one layout (a sliver list finds its place by building from its
/// first row), thousands of them, and each one is gone again in the same
/// frame: those must not each start reading entries.
class _WordRow extends StatefulWidget {
  const _WordRow({
    super.key,
    required this.placeholder,
    required this.group,
    required this.peek,
    required this.onHeight,
    required this.levels,
    required this.standing,
    required this.onTap,
  });

  /// The height of the row until its words are read.
  final double placeholder;
  final Future<List<DictionaryEntry>?> Function() group;

  /// What has been read for this row already, if anything.
  final ({bool hit, List<DictionaryEntry>? entries}) Function() peek;

  /// Tells the list how tall a row of one meaning came out.
  final void Function(double height) onHeight;
  final Map<int, MasteryLevel>? levels;
  final DictionaryStanding? standing;
  final void Function(int number, {String? form}) onTap;

  @override
  State<_WordRow> createState() => _WordRowState();
}

class _WordRowState extends State<_WordRow> {
  bool _reading = false;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    // A row that was read before needs no read: it is drawn at once.
    if (widget.peek().hit) {
      _reading = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _reading = true);
    });
  }

  Widget _card(List<DictionaryEntry>? entries) {
    if (entries == null) return const SizedBox.shrink();
    final levels = widget.levels;
    final standing = widget.standing;
    MasteryLevel? level;
    for (final e in entries) {
      final at = levels?[e.number];
      if (at != null && (level == null || at.index > level.index)) {
        level = at;
      }
    }
    if (entries.length == 1 && !_reported) {
      _reported = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final box = context.findRenderObject();
        if (box is RenderBox && box.hasSize) {
          widget.onHeight(box.size.height);
        }
      });
    }
    return WordCard(
      entries: entries,
      level: level,
      standingKnown: levels != null,
      onlyInside:
          level == MasteryLevel.fresh &&
          standing != null &&
          !entries.any(standing.hasWordCard),
      onTap: (n) => widget.onTap(n),
    );
  }

  @override
  Widget build(BuildContext context) {
    final peeked = widget.peek();
    if (peeked.hit) return _card(peeked.entries);
    if (!_reading) return SizedBox(height: widget.placeholder);
    return FutureBuilder<List<DictionaryEntry>?>(
      future: widget.group(),
      builder: (context, snapshot) {
        final entries = snapshot.data;
        if (entries == null) {
          return snapshot.connectionState == ConnectionState.done
              ? const SizedBox.shrink()
              : SizedBox(height: widget.placeholder);
        }
        return _card(entries);
      },
    );
  }
}

/// The sticky header of a letter, pinned under the search while its words
/// scroll, until the next letter pushes it off.
class _LetterHeader extends SliverPersistentHeaderDelegate {
  const _LetterHeader({
    required this.extent,
    required this.background,
    required this.child,
    required this.signature,
  });

  final double extent;
  final Color background;
  final Widget child;
  final String signature;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => SizedBox(
    height: extent,
    child: ColoredBox(color: background, child: child),
  );

  @override
  bool shouldRebuild(_LetterHeader old) =>
      old.signature != signature || old.background != background;
}

class _LetterHeaderText extends StatelessWidget {
  const _LetterHeaderText({required this.letter, required this.words});

  final String letter;
  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text(
              letter,
              style: theme.textTheme.titleMedium!.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              words,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search field of the Words tab: the Decks tab's pill, filled and fully
/// rounded, with the search icon at the start and a clear button at the end.
class WordsSearchPill extends StatelessWidget {
  const WordsSearchPill({
    super.key,
    required this.controller,
    required this.hint,
    required this.clearTooltip,
    required this.onChanged,
    required this.onClear,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hint;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: enabled ? 1 : 0.62,
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        child: SizedBox(
          height: 56,
          child: Row(
            children: <Widget>[
              const SizedBox(width: 16),
              Icon(Icons.search, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: hint,
                  ),
                ),
              ),
              if (enabled)
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => controller.text.isEmpty
                      ? const SizedBox(width: 16)
                      : IconButton(
                          tooltip: clearTooltip,
                          icon: const Icon(Icons.close),
                          onPressed: onClear,
                        ),
                ),
            ],
          ),
        ),
      ),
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
