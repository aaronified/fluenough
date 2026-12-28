import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/culture_list.dart';
import '../../app/deck_catalog.dart';
import '../../app/features.dart';
import '../../app/routes.dart';
import '../../core/data/spoken_languages.dart' show SpokenLanguage;
import '../../core/models/deck.dart';
import '../../core/search/query.dart';
import '../../core/search/search_items.dart' show ResultKind;
import '../downloads/course_download_note.dart';
import '../review/review_decks.dart' show ReviewDecksRow;
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/incoming.dart';
import '../../ui/widgets/language_bar.dart';
import '../../ui/widgets/language_glyph.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/visible_listenable_builder.dart';
import 'broken_deck_tile.dart';
import 'course_card.dart';
import 'course_hours.dart';
import 'culture_list.dart';
import 'deck_search_bar.dart';
import 'number_practice_tile.dart';
import 'path_model.dart';
import 'path_view.dart';
import 'script_offers.dart';
import 'search_item_rows.dart' show spokenFor;
import 'search_tabs.dart';
import 'skipped_script_section.dart';
import 'unit_search.dart';

/// The Decks tab: under the language bar (#528), the course of the
/// language it shows, its path (the owner's design) opening where the
/// learner is; the search above the path; and "Where I am".
///
/// Only the languages the learner learns show (owner, 2026-10-16: "No,
/// only my languages"). A unit on the path opens its screen; a deck the
/// path leaves out opens its own, from the path or from "Other decks"
/// under it.
class DecksPage extends StatefulWidget {
  const DecksPage({super.key, this.planOf, this.initialQuery, this.spokenList});

  /// Each course's plan, in place of [coursePlanOf]: the levels and units
  /// coming, which no path marks yet. For tests and the debug gallery.
  final CoursePlan Function(String language)? planOf;

  /// A search to open with, for the debug gallery and tests.
  final String? initialQuery;

  /// The catalog of languages the script offers read, in place of the
  /// asset: for tests.
  final List<SpokenLanguage>? spokenList;

  @override
  State<DecksPage> createState() => _DecksPageState();
}

/// The room the path leaves at its end, so that the floating button hides
/// no card when it is scrolled to the bottom: its margin, its height
/// and a gap (#466, #475).
const double fabClearance = kFloatingActionButtonMargin + 40 + 40;

/// A value of a token, as the menu offers it.
class _TokenValue {
  const _TokenValue(this.value, this.label, {this.line, this.incoming});

  final String value;
  final String label;
  final String? line;

  /// The feature it waits for, when nothing can be found by it yet.
  final Feature? incoming;
}

class _DecksPageState extends State<DecksPage> {
  late final TextEditingController _search = TextEditingController(
    text: widget.initialQuery ?? '',
  );
  final ScrollController _scroll = ScrollController();
  final GlobalKey _upNext = GlobalKey();

  /// The bar with its menu and offers above the results: the scrim covers
  /// what is under it, and a tap there closes the search.
  final GlobalKey _header = GlobalKey();

  /// The start hints under the menu: not part of what a tap must spare, a tap
  /// below the bar and its menu closes the search, as before the hints.
  final GlobalKey _hints = GlobalKey();
  final FocusNode _focus = FocusNode();

  /// The token chips the bar holds (#527): typed as `kind:grammar ` or
  /// picked from the menu, each with its value.
  final Map<SearchToken, String> _chips = <SearchToken, String>{};

  /// The type of result chosen under "Find by type" (#2445), a search kind of
  /// the sections file: everything of that type is listed, and what is typed
  /// looks in it alone. Never beside a token chip.
  String? _type;

  /// The chip whose value is being changed, its menu open.
  SearchToken? _editing;

  /// The text the results are computed for: the bar's text, caught up
  /// about 150 ms after typing stops, so that a keystroke does not rescan
  /// every card (#527).
  late String _applied = _search.text;
  Timer? _debounce;

  /// Whether the culture list shows in place of the deck path (the course
  /// card's Culture button), and the language it was switched on for: the
  /// path is back when the bar shows another language. Not saved.
  bool _culture = false;
  String? _cultureFor;

  /// The state whose culture-list requests this screen listens to.
  AppState? _scopeState;

  bool _cultureShown(String? code) =>
      _culture && code != null && _cultureFor == code;

  /// A cover on Today asked for the culture list with one work open.
  void _applyCultureRequest() {
    final state = _scopeState;
    final request = state?.decksCultureRequest.value;
    if (state == null || request == null) return;
    state.decksCultureRequest.value = null;
    _culture = true;
    _cultureFor = request.language;
    final open = request.openId;
    if (open != null && open.isNotEmpty) {
      // The cover's work opens on its own page, over the list.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          AppNavigator.openWork(context, request.language, open).ignore();
        }
      });
    }
    _search.clear();
    _chips.clear();
    _type = null;
    _sync();
  }

  void _onCultureRequest() {
    if (!mounted) return;
    setState(_applyCultureRequest);
  }

  /// The course card's button: the culture list in place of the path, or the
  /// path back.
  void _toggleCulture(String? code) => setState(() {
    final shown = _cultureShown(code);
    _culture = !shown;
    _cultureFor = code;
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.read(context);
    if (!identical(state, _scopeState)) {
      _scopeState?.decksCultureRequest.removeListener(_onCultureRequest);
      _scopeState = state;
      state.decksCultureRequest.addListener(_onCultureRequest);
      _applyCultureRequest();
    }
  }

  void _sync() {
    _debounce?.cancel();
    _applied = _search.text;
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  /// The course the path last opened at its unit up next, so that it opens
  /// there once, not on every rebuild.
  String? _openedAt;

  /// Whether the search was open at the last build, to scroll to the bar
  /// once as it opens.
  bool _wasOpen = false;

  /// Whether the results showed at the last build, to put the scroll back at
  /// the top once the path replaces them.
  bool _wasSearching = false;

  @override
  void dispose() {
    _scopeState?.decksCultureRequest.removeListener(_onCultureRequest);
    _debounce?.cancel();
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The languages whose courses the search looks in: the one the bar
  /// shows. Until deck search (#527) it covers this course alone, as #527
  /// decided ("Yes, this course").
  List<LanguageInfo> _languages(AppState state) => <LanguageInfo>[
    for (final language in state.languages)
      if (language.code == state.shownLanguage) language,
  ];

  /// The level holding the unit up next on the path shown, as (language,
  /// level), or null where there is none.
  (String, String)? _currentLevel;

  /// Scrolls the path to the unit up next, unfolding its level first if the
  /// learner folded it (#465).
  void _toUpNext({bool animate = true}) {
    // Never into a path that is not on screen, as the results are.
    if (!mounted || _holding) return;
    if (_currentLevel case (final language, final level)) {
      final settings = AppScope.read(context).settings;
      if (settings.isLevelCollapsed(language, level)) {
        settings.setLevelCollapsed(language, level, false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToUpNext(animate: animate);
        });
        return;
      }
    }
    _scrollToUpNext(animate: animate);
  }

  /// The path's row of the unit up next, or -1.
  int _upNextRow = -1;

  void _scrollToUpNext({required bool animate}) {
    final target = _upNext.currentContext;
    if (target == null) {
      // The unit is not built, as the path builds only the rows on screen
      // (#853): go to where it should be, and then to it.
      final row = _upNextRow;
      if (row < 0 || !_scroll.hasClients) return;
      // Not before the list has been laid out once: there is no extent to
      // estimate against.
      if (!_scroll.position.hasContentDimensions) return;
      // The same place the unit is put at once built (alignment 0.3), so a
      // course that starts at its first unit stays at the top, its card in
      // view.
      final position = _scroll.position;
      _scroll.jumpTo(
        (row * CoursePathSliver.estimatedRowHeight +
                220 -
                0.3 * position.viewportDimension)
            .clamp(0.0, position.maxScrollExtent),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _upNext.currentContext != null) {
          Scrollable.ensureVisible(
            _upNext.currentContext!,
            alignment: 0.3,
            duration: Duration.zero,
          );
        }
      });
      return;
    }
    Scrollable.ensureVisible(
      target,
      alignment: 0.3,
      duration: animate ? const Duration(milliseconds: 350) : Duration.zero,
      curve: Curves.easeInOut,
    );
  }

  /// The bar's text and chips read, with the theme ids the course offers.
  ParsedSearch _parse(AppState state) => parseSearch(
    _search.text,
    themes: <String>[for (final theme in state.themes) theme.id],
  );

  /// Whether the bar holds a chip.
  bool get _narrowed => _chips.isNotEmpty || _type != null;

  /// Whether the bar holds anything, a token without a value included.
  bool get _holding => _search.text.isNotEmpty || _narrowed;

  /// Whether there is anything to search for: text, or a chip.
  bool _isSearching(AppState state) =>
      _parse(state).text.isNotEmpty || _narrowed;

  /// Whether the search is open: focused, or holding anything to clear.
  bool get _isOpen => _focus.hasFocus || _holding;

  /// The bar's text changed: a token typed whole, with a space after it,
  /// becomes a chip.
  void _onChanged(String value) {
    final state = AppScope.read(context);
    final parsed = parseSearch(
      value,
      themes: <String>[for (final theme in state.themes) theme.id],
    );
    if (parsed.chips.isNotEmpty) {
      _chips.addAll(parsed.chips);
      _type = null;
      final pending = parsed.pending == null
          ? ''
          : '${parsed.pending!.key}:${parsed.pendingPrefix}';
      var rest = <String>[
        if (parsed.text.isNotEmpty) parsed.text,
        if (pending.isNotEmpty) pending,
      ].join(' ');
      if (pending.isEmpty && rest.isNotEmpty && value.endsWith(' ')) {
        rest = '$rest ';
      }
      _search.value = TextEditingValue(
        text: rest,
        selection: TextSelection.collapsed(offset: rest.length),
      );
    }
    _debounce?.cancel();
    if (_search.text.isEmpty) {
      _applied = '';
    } else {
      _debounce = Timer(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        // A search that has settled is one to find again from the empty bar.
        SearchSession.of(AppScope.read(context)).remember(_search.text);
        setState(() => _applied = _search.text);
      });
    }
    setState(() {});
  }

  /// Enter: the search is run as it stands. A token at the end of the text
  /// becomes its chip without a space after it (#2446), one whose value is only
  /// begun takes the one value of its menu that fits, and anything else is
  /// searched for as text, so that there is always an answer.
  void _onSubmitted(String value) {
    final state = AppScope.read(context);
    final parsed = _parse(state);
    if (parsed.pending case final token?) {
      final values = parsed.pendingPrefix.isEmpty
          ? const <_TokenValue>[]
          : _valuesFor(
              AppLocalizations.of(context)!,
              state,
              token,
              state.shownLanguage,
              parsed.pendingPrefix,
            ).where((v) => v.incoming == null).toList();
      final whole = values.any((v) => v.value == parsed.pendingPrefix);
      if (values.length == 1 && !whole) {
        _pick(token, values.single.value, parsed);
      } else {
        _search.text = '$value ';
        _onChanged(_search.text);
      }
    }
    if (_parse(state).text.isNotEmpty) {
      SearchSession.of(state).remember(_search.text);
    }
    setState(_sync);
  }

  /// A type tapped under "Find by type": its chip in the bar, and everything of
  /// that type listed. Words are the ones `kind:words` lists.
  void _findType(String kind) {
    _chips.clear();
    _editing = null;
    if (kind == ResultKind.cards) {
      _type = null;
      _chips[SearchToken.kind] = SearchKind.words.slug;
    } else {
      _type = kind;
    }
    _setText('');
  }

  void _setText(String text) {
    _search.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
    _sync();
    setState(() {});
  }

  /// A value picked for [token]: its chip, in place of what was typed.
  void _pick(SearchToken token, String value, ParsedSearch parsed) {
    _chips[token] = value;
    _type = null;
    _editing = null;
    _setText(parsed.text);
  }

  /// The end button: the first tap clears the text and the chips, and a tap
  /// on the empty bar closes the search (owner, 2026-10-16: "Clear, then
  /// close").
  void _clearOrClose(AppState state) {
    if (_holding) {
      _chips.clear();
      _type = null;
      _editing = null;
      _search.clear();
      _sync();
      setState(() {});
    } else {
      _close();
    }
  }

  void _close() {
    _chips.clear();
    _type = null;
    _editing = null;
    _search.clear();
    _focus.unfocus();
    _sync();
    setState(() {});
  }

  /// A tap at [position] on the path darkened under the open search closes
  /// it, as the ✕ does; a tap on the bar, its menu or its offers does not
  /// (mockup section 1).
  void _tapScrim(Offset position) {
    final box = _header.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    var bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    final hints = _hints.currentContext?.findRenderObject();
    if (hints is RenderBox && hints.attached) bottom -= hints.size.height;
    if (position.dy >= bottom) _close();
  }

  /// A swipe on the bar while searching runs the same search, chips and
  /// all, in the next course (to the left) or the one before (to the
  /// right; the other way round where text runs right to left).
  void _swipeCourse(AppState state, double velocity) {
    final choices = state.languageChoices;
    final shown = state.shownLanguage;
    if (choices.length < 2 || shown == null || velocity.abs() < 300) return;
    final at = choices.indexWhere((l) => l.code == shown);
    if (at < 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = (velocity < 0) != rtl;
    final next = choices[(at + (forward ? 1 : -1)) % choices.length];
    _sync();
    state.showLanguage(next.code);
  }

  /// A kind chip on a result was tapped: the search narrows to that kind.
  void _narrowTo(SearchKind kind) => setState(() {
    _chips[SearchToken.kind] = kind.slug;
    _type = null;
    _editing = null;
  });

  /// The search bar above the path (#528, #527): always there; it finds
  /// units, decks and words in the bar's course while it holds a search.
  Widget _searchBar(AppLocalizations l10n, AppState state, String? language) {
    final names = <String, String>{
      for (final theme in state.themes) theme.id: theme.name,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (_isSearching(state)) {
            _swipeCourse(state, details.primaryVelocity ?? 0);
          }
        },
        child: DeckSearchBar(
          controller: _search,
          focusNode: _focus,
          hint: language == null
              ? l10n.decksUnitSearchHint
              : l10n.decksSearchHintIn(language),
          chips: Map<SearchToken, String>.of(_chips),
          chipLabel: (token, value) => l10n.searchChip(
            token.key,
            tokenValueLabel(l10n, token, value, themeNames: names),
          ),
          editing: _editing,
          typeLabel: switch (_type) {
            final type? => searchKindName(
              l10n,
              state.catalogOf(state.shownLanguage ?? '').sections,
              spokenFor(context, state),
              type,
            ),
            null => null,
          },
          onChanged: _onChanged,
          onSubmitted: _onSubmitted,
          onChipTap: (token) =>
              setState(() => _editing = _editing == token ? null : token),
          onChipRemove: (token) => setState(() {
            _chips.remove(token);
            if (_editing == token) _editing = null;
          }),
          onTypeRemove: () => setState(() => _type = null),
          onBackspaceEmpty: () => setState(() {
            _type = null;
            final last = _chips.keys.toList()
              ..sort((a, b) => b.index.compareTo(a.index));
            if (last.isNotEmpty) _chips.remove(last.first);
          }),
          showEnd: _isOpen,
          endTooltip: _holding ? l10n.decksSearchClear : l10n.decksSearchClose,
          endLabel: _holding
              ? l10n.decksSearchClearLabel
              : l10n.decksSearchCloseLabel,
          onEnd: () => _clearOrClose(state),
        ),
      ),
    );
  }

  /// The values the menu offers for [token] in the course of [code], those that
  /// start with [prefix]. A kind the course has nothing of is left out (#2450);
  /// a book, a film or a song, which the end of the path shows as incoming, is
  /// shown as incoming here too (ADR-0008).
  List<_TokenValue> _valuesFor(
    AppLocalizations l10n,
    AppState state,
    SearchToken token,
    String? code,
    String prefix,
  ) {
    final values = switch (token) {
      SearchToken.kind => <_TokenValue>[
        for (final k in SearchKind.values)
          if (code == null || searchKindsOf(state, code).contains(k))
            _TokenValue(
              k.slug,
              searchKindLabel(l10n, k),
              line: kindLine(l10n, k),
            ),
        for (final slug in cultureKindSlugs)
          if (code != null && state.cultureKindsIn(code).contains(slug))
            _TokenValue(slug, cultureKindLabel(l10n, slug))
          else if (beyondCourseKinds.contains(slug) &&
              isIncoming(context, Feature.beyondCourse))
            _TokenValue(
              slug,
              cultureKindLabel(l10n, slug),
              incoming: Feature.beyondCourse,
            ),
      ],
      SearchToken.status => <_TokenValue>[
        for (final s in const <CardStatus>[
          CardStatus.notLearnt,
          CardStatus.learning,
          CardStatus.learnt,
          CardStatus.forgetting,
          CardStatus.struggling,
          CardStatus.setAside,
        ])
          _TokenValue(s.slug, statusLabel(l10n, s), line: statusLine(l10n, s)),
        for (final slug in cultureStatusSlugs)
          _TokenValue(slug, cultureStatusLabel(l10n, slug)),
      ],
      SearchToken.theme => <_TokenValue>[
        if (code != null)
          for (final theme in courseThemes(state, code))
            _TokenValue(theme.id, theme.name),
      ],
      SearchToken.creator || SearchToken.year => const <_TokenValue>[],
    };
    final typed = prefix.toLowerCase();
    return <_TokenValue>[
      for (final v in values)
        if (v.value.startsWith(typed) ||
            v.label.toLowerCase().startsWith(typed))
          v,
    ];
  }

  /// The menu under the bar: the tokens on an empty, focused bar, or a
  /// token's values while it is typed or its chip is tapped (#527).
  Widget? _menu(
    AppLocalizations l10n,
    AppState state,
    ParsedSearch parsed,
    String? code,
  ) {
    final token = parsed.pending ?? _editing;
    // creator: and year: take what is typed; there is no list to pick from.
    if (token != null &&
        token != SearchToken.creator &&
        token != SearchToken.year) {
      final prefix = parsed.pending == null
          ? ''
          : parsed.pendingPrefix.toLowerCase();
      return SearchMenu(
        items: <SearchMenuItem>[
          for (final v in _valuesFor(l10n, state, token, code, prefix))
            SearchMenuItem(
              title: v.label,
              line: v.line,
              incoming: v.incoming,
              onTap: () => _pick(token, v.value, parsed),
            ),
        ],
      );
    }
    if (_focus.hasFocus && !_narrowed && _search.text.trim().isEmpty) {
      return SearchMenu(
        header: l10n.searchTokensHeader,
        items: <SearchMenuItem>[
          for (final (token, line) in <(SearchToken, String)>[
            (SearchToken.kind, l10n.searchTokenKindLine),
            (SearchToken.status, l10n.searchTokenStatusLine),
            (SearchToken.theme, l10n.searchTokenThemeLine),
            (SearchToken.creator, l10n.searchTokenCreatorLine),
            (SearchToken.year, l10n.searchTokenYearLine),
          ])
            SearchMenuItem(
              title: '${token.key}:',
              line: line,
              onTap: () => _setText('${token.key}:'),
            ),
        ],
      );
    }
    return null;
  }

  /// The rows of [entries] under the path: each deck with its badge, and
  /// its number practice where it has one. Each opens its own screen.
  List<Widget> _deckRows(AppState state, List<DeckEntry> entries) => <Widget>[
    for (final entry in entries) ...<Widget>[
      DeckTile(
        entry: entry,
        borrowed: state.borrowedFrom(entry),
        badge: DeckBadge.forEntry(state, entry),
        onTap: () => AppNavigator.openDeck(context, entry.id),
      ),
      if (hasNumberPractice(state, entry)) NumberPracticeTile(deck: entry),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final languages = _languages(state);
    final code = state.shownLanguage;
    final ready = state.contentStatus == CatalogStatus.ready && code != null;
    // The buttons give way while the search is open (#527).
    final open = _isOpen;

    return PopScope(
      // Back closes an open search at once, typed or not.
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton:
            open || !ready || _cultureShown(code) || !state.hasLessons(code)
            ? null
            : _WhereIAmButton(label: l10n.decksWhereIAm, onPressed: _toUpNext),
        body: SafeArea(
          bottom: false,
          child: LanguageBarFrame(
            screen: LanguageBarScreen.decks,
            below: CourseDownloadNote(language: code),
            child: _body(context, state, languages, code),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppState state,
    List<LanguageInfo> languages,
    String? code,
  ) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.contentStatus) {
      case CatalogStatus.loading:
        return Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n.commonLoadingDecks,
          ),
        );
      case CatalogStatus.failed:
        return EmptyState(
          icon: Icons.error_outline,
          title: l10n.commonDecksFailed,
          body: l10n.commonDecksFailedBody,
          action: FilledButton(
            onPressed: state.reload,
            child: Text(l10n.commonRetry),
          ),
        );
      case CatalogStatus.ready:
        break;
    }
    final searchingNow = _isSearching(state);
    if (code == null && !searchingNow) {
      // No deck parsed: only broken files, if any. With no language to
      // learn, the page offers one (#2430).
      final none = state.learningCodes.isEmpty;
      return ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 96),
        children: <Widget>[
          _searchBar(l10n, state, null),
          const ReviewDecksRow(),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 32),
            child: Text(
              none ? l10n.todayNoLanguage : l10n.decksEmpty,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (none)
            Center(
              child: FilledButton(
                onPressed: () => AppNavigator.openAddLanguage(context),
                child: Text(l10n.languagesAdd, textAlign: TextAlign.center),
              ),
            ),
          _BrokenFiles(files: state.brokenDecks),
        ],
      );
    }
    // Not warmed up in the background: the path is the costliest build of
    // the app (2.5 to 4 s on a phone, device log 0.13.2), so it is worked
    // out when the learner opens the tab, never behind a tap elsewhere.
    return VisibleListenableBuilder(
      label: 'decks', // ui-literal-ok: diagnostic tab name in the start marks, never shown
      listenable: Listenable.merge(<Listenable>[
        state.progress,
        state.settings,
      ]),
      builder: (context, _) {
        final parsed = _parse(state);
        final applied = parseSearch(
          _applied,
          themes: <String>[for (final theme in state.themes) theme.id],
        );
        final searching = parsed.text.isNotEmpty || _narrowed;
        final open = _isOpen;
        // The path may sit scrolled to the unit up next, the bar partly under
        // the language bar: opening the search brings the bar, its end
        // button and its menu back into view, and a bar already in view
        // keeps the learner's place.
        if (open && !_wasOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !_scroll.hasClients) return;
            final target = _header.currentContext;
            final box = target?.findRenderObject();
            if (target == null || box is! RenderBox || !box.attached) return;
            final viewport = RenderAbstractViewport.maybeOf(box);
            if (viewport == null) return;
            final top = viewport.getOffsetToReveal(box, 0).offset;
            if (top < _scroll.offset) {
              Scrollable.ensureVisible(
                target,
                alignment: 0,
                duration: Duration.zero,
              );
            }
          });
        }
        _wasOpen = open;
        // The results give way to the path: the offset the learner had in a
        // long result list means nothing in the path, whose rows are built as
        // they scroll into view. Start it at its top rather than at an offset
        // laid out for other content.
        if (_wasSearching && !searching) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !_scroll.hasClients) return;
            if (_scroll.offset != 0) _scroll.jumpTo(0);
          });
        }
        _wasSearching = searching;
        final language = languages.firstOrNull;
        if (_culture && _cultureFor != code) _culture = false;
        final cultureMode = _cultureShown(code);
        // Search looks in everything (owner, 2026-11-16): the deck, unit and
        // card results, and the culture decks and works. A deck chip (a kind,
        // status or theme of cards) narrows the deck part and leaves culture
        // out; a culture chip (a film, creator:, year:, done) does the reverse.
        final allChips = <SearchToken, String>{..._chips, ...parsed.chips};
        final cultureChips = cultureChipsOf(allChips);
        final hasCultureChip = cultureChips.isNotEmpty;
        final hasDeckChip = deckChipsOf(allChips).isNotEmpty;
        final filter = CultureFilter.fromChips(cultureChips);
        final cultureSecs =
            code != null &&
                searching &&
                _type == null &&
                !hasDeckChip &&
                (applied.text.isNotEmpty || hasCultureChip)
            ? cultureSections(state, l10n, code, applied.text, filter: filter)
            : const <CultureListSection>[];
        final outcome = searching && !hasCultureChip
            ? runSearch(
                state,
                l10n,
                text: _applied,
                chips: _chips,
                languages: languages,
                planOf: widget.planOf,
              )
            : null;
        // Plain text with no chip is searched by type, in tabs (#1140), the
        // culture kinds among them.
        final typed =
            outcome != null &&
            code != null &&
            outcome.chips.isEmpty &&
            outcome.foreign == null &&
            (outcome.parsed.text.isNotEmpty || _type != null);
        final menu = _menu(l10n, state, parsed, code);
        // The path stays under the search while nothing is typed, darkened.
        final dim = open && !searching ? 0.5 : 1.0;
        final view = searching || code == null
            ? null
            : courseView(state, code, plan: widget.planOf?.call(code));
        _currentLevel = switch (view?.steps
            .whereType<LevelStep>()
            .where((l) => l.current)
            .firstOrNull) {
          final level? => (code!, level.level.label),
          null => null,
        };
        // The level up next starts unfolded: _toUpNext unfolds it.
        if (view != null && !cultureMode && _openedAt != code) {
          _openedAt = code;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _toUpNext(animate: false);
          });
        }
        final scrim = open && !searching;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: scrim
              ? (details) => _tapScrim(details.globalPosition)
              : null,
          child: CustomScrollView(
            controller: _scroll,
            slivers: <Widget>[
              // Clear of the buttons that float over the path's end (#466):
              // their margin, their height and a gap, above any system inset.
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  16,
                  4,
                  16,
                  fabClearance + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Column(
                        key: _header,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _searchBar(
                            l10n,
                            state,
                            language == null
                                ? null
                                : l10n.languageNameOf(
                                    language.code,
                                    language.name,
                                  ),
                          ),
                          ?menu,
                          if (outcome == null &&
                              _focus.hasFocus &&
                              !_narrowed &&
                              _search.text.trim().isEmpty)
                            SearchStartHints(
                              key: _hints,
                              onSearch: _setText,
                              onType: _findType,
                            ),
                          if (outcome != null) ...<Widget>[
                            if (outcome.foreign case final script?)
                              ScriptOffers(
                                script: script,
                                shown: language!,
                                spokenList: widget.spokenList,
                              ),
                            if (parsed.pending == null &&
                                _editing == null &&
                                _type == null &&
                                applied.text.isNotEmpty &&
                                outcome.foreign == null)
                              SuggestionRows(
                                typed: applied.text,
                                suggestions: language == null
                                    ? const <SearchSuggestion>[]
                                    : searchSuggestions(
                                        state,
                                        l10n,
                                        applied.text,
                                        language,
                                      ),
                                onUse: (s) => _setText(
                                  s.token == null ? s.text : '${s.token!.key}:',
                                ),
                                onEdit: (s) => _setText(
                                  s.token == null ? '${s.text} ' : s.text,
                                ),
                              ),
                          ] else if (!searching) ...<Widget>[
                            // Not over the results of a culture search, which
                            // has no [outcome] either.
                            IgnorePointer(
                              ignoring: scrim,
                              child: Opacity(
                                opacity: dim,
                                child: const ReviewDecksRow(),
                              ),
                            ),
                          ],
                          if (outcome == null && view != null) ...<Widget>[
                            IgnorePointer(
                              ignoring: scrim,
                              child: Opacity(
                                opacity: dim,
                                child: CourseCard(
                                  view: view,
                                  glyph: languageGlyph(view.language, state),
                                  hours: (
                                    spent: courseHours(state, code!).spent,
                                    left: hoursLeftToB1(state, code),
                                  ),
                                  onCulture: () => _toggleCulture(code),
                                  cultureShown: cultureMode,
                                  spokenList: widget.spokenList,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      ),
                    ),
                    if (outcome != null)
                      if (typed)
                        TypedSearchResults(
                          key: const ValueKey<String>('decks-typed-results'),
                          outcome: outcome,
                          query: _search.text,
                          language: code,
                          type: _type,
                          onSearch: _setText,
                          extraTabs: cultureTabs(l10n, cultureSecs),
                          extraContent: (context, kind) => CultureRows(
                            language: code,
                            sections: cultureSecs,
                            kind: kind,
                          ),
                        )
                      else
                        SearchResultsSliver(
                          key: const ValueKey<String>('decks-results'),
                          outcome: outcome,
                          query: _search.text,
                          onKind: _narrowTo,
                          onRemoveKind: () =>
                              setState(() => _chips.remove(SearchToken.kind)),
                        ),
                    // The culture part on its own: a culture chip hides the
                    // deck part, and a search the tabs do not carry (another
                    // script) still lists the matches after it.
                    if (searching &&
                        !typed &&
                        code != null &&
                        (outcome == null || cultureSecs.isNotEmpty) &&
                        !hasDeckChip)
                      SliverToBoxAdapter(
                        child: CultureList(
                          language: code,
                          query: applied.text,
                          filter: filter,
                        ),
                      ),
                    // A deck chip and a culture chip together match nothing.
                    if (searching && hasDeckChip && hasCultureChip)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            vertical: 32,
                          ),
                          child: Text(
                            l10n.decksEmptySearch,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ),
                    if (cultureMode && !searching && code != null)
                      SliverIgnorePointer(
                        ignoring: scrim,
                        sliver: SliverOpacity(
                          opacity: dim,
                          sliver: SliverToBoxAdapter(
                            child: CultureList(language: code, query: ''),
                          ),
                        ),
                      ),
                    // A course with nothing to learn says so rather than
                    // show a blank page (#2406).
                    if (!open && !cultureMode && view == null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            vertical: 32,
                          ),
                          child: NoLessonsText(
                            language: code!,
                            builder: (context, text) => EmptyState(
                              icon: Icons.hourglass_empty,
                              title: l10n.todayNoLessons,
                              body: text,
                            ),
                          ),
                        ),
                      ),
                    if (!searching && !cultureMode && view != null) ...<Widget>[
                      SliverIgnorePointer(
                        key: const ValueKey<String>('decks-path'),
                        ignoring: scrim,
                        sliver: SliverOpacity(
                          opacity: dim,
                          sliver: CoursePathSliver(
                            view: view,
                            state: state,
                            upNextKey: _upNext,
                            onUpNextRow: (row) => _upNextRow = row,
                            onOpen: (unit) => unit.onPath
                                ? AppNavigator.openUnit(
                                    context,
                                    unit.decks.first.id,
                                  )
                                : AppNavigator.openDeck(
                                    context,
                                    unit.decks.first.id,
                                  ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const SizedBox(height: 32),
                            const BeyondTheCourse(),
                            for (final skipped
                                in view.skippedScripts) ...<Widget>[
                              const SizedBox(height: 24),
                              SkippedScriptSection(
                                view: view,
                                skipped: skipped,
                                spokenList: widget.spokenList,
                                deckRows: _deckRows(state, skipped.decks),
                              ),
                            ],
                            if (view.otherDecks.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 24),
                              GroupedList(
                                header: l10n.pathOtherDecks,
                                children: _deckRows(state, view.otherDecks),
                              ),
                            ],
                            if (state.brokenDecks.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 24),
                              _BrokenFiles(files: state.brokenDecks),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Deck files that could not be read. A broken file has no language, so it
/// shows under every course.
class _BrokenFiles extends StatelessWidget {
  const _BrokenFiles({required this.files});

  final List<BrokenDeck> files;

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) return const SizedBox.shrink();
    return GroupedList(
      header: AppLocalizations.of(context)!.pathBrokenFiles,
      children: <Widget>[
        for (final file in files) BrokenDeckTile(broken: file),
      ],
    );
  }
}

/// "Where I am" (#475): an icon-only small floating button on the right of
/// the path, named by its tooltip and screen-reader label, its tap target
/// 48 dp. In `tertiary`, a role no card on the path uses (#466), so that it
/// reads as a control and not as one of the units under it, in light, dark
/// and pure black alike.
class _WhereIAmButton extends StatelessWidget {
  const _WhereIAmButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FloatingActionButton.small(
      heroTag: 'where-i-am',
      tooltip: label,
      backgroundColor: scheme.tertiary,
      foregroundColor: scheme.onTertiary,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onPressed: onPressed,
      child: const Icon(Icons.my_location),
    );
  }
}
