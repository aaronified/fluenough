import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/unlocks.dart';
import '../../app/deck_catalog.dart';
import '../../app/routes.dart';
import '../../core/data/themes.dart' show DeckTheme;
import '../../core/models/card.dart' hide wordsOf;
import '../../core/models/deck.dart';
import '../../core/models/drill_mode.dart';
import '../../core/models/grammar_pattern.dart' show PatternEntry;
import '../../core/models/leech_action.dart' show LeechEffects;
import '../../core/models/reading.dart' show QuestionCard;
import '../../core/models/review_event.dart' show ProgressKey;
import '../../core/search/card_index.dart';
import '../../core/search/fuzzy.dart';
import '../../core/search/query.dart';
import '../../core/search/romanised.dart';
import '../../core/search/script_of.dart';
import '../../core/search/search_items.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import 'broken_deck_tile.dart';
import 'deck_content.dart';
import 'path_model.dart';
import 'path_parts.dart';
import 'unit_page.dart' show CardRow;
import 'word_sheet.dart';
import '../../ui/widgets/ipa_line.dart';

/// One thing a search on the Decks tab finds.
sealed class SearchHit {
  const SearchHit(this.language, {this.rank = 0, this.kind, this.tag});

  final LanguageInfo language;

  /// How well it matched, lower first: the quality of the worst word found
  /// ([MatchQuality]) twice, and one more for a match by a theme's tag.
  final int rank;

  /// What it is, for the chip on its row; null for a sentence deck.
  final SearchKind? kind;

  /// The theme tag it was found by, when not by its name.
  final String? tag;

  /// Whether it was found despite a typo.
  bool get isClose => rank ~/ 2 >= MatchQuality.close.index;
}

/// A written unit of a course.
final class UnitHit extends SearchHit {
  const UnitHit(
    super.language, {
    required this.number,
    required this.title,
    required this.decks,
    this.level,
    super.rank,
    super.kind,
    super.tag,
  });

  final int number;
  final String title;
  final List<DeckEntry> decks;
  final CefrLevel? level;
}

/// A unit a course's plan names, not written yet or not downloaded yet.
final class ComingHit extends SearchHit {
  const ComingHit(
    super.language,
    this.unit, {
    super.rank,
    this.toDownload = false,
  });

  final ComingUnit unit;

  /// Whether it is written, and only still to download.
  final bool toDownload;
}

/// A deck its course leaves out.
final class DeckHit extends SearchHit {
  const DeckHit(
    super.language,
    this.entry, {
    super.rank,
    super.kind,
    super.tag,
  });

  final DeckEntry entry;
}

/// One card a search found: its own row, never grouped by meaning (#527).
final class CardHit extends SearchHit {
  const CardHit(
    super.language,
    this.card, {
    required this.deck,
    this.moreDecks = 0,
    super.rank,
    super.kind,
  });

  final Card card;

  /// The deck that teaches it first, in path order.
  final DeckEntry deck;

  /// How many other decks teach the same card: "and 1 more deck".
  final int moreDecks;
}

/// One row of a grammar table, found as a word by its lemma, its reading
/// and its gloss (#527, mockup section 5): opens the table's unit or deck.
final class EntryHit extends SearchHit {
  const EntryHit(
    super.language,
    this.deck,
    this.entry, {
    super.rank,
    super.kind,
  });

  final DeckEntry deck;
  final PatternEntry entry;
}

/// [text] as the search compares it ([foldForSearch]).
String searchForm(String text) => foldForSearch(text);

/// The words of [query], in [searchForm].
List<String> queryWords(String query) => searchWords(query);

/// Whether every word of [query] is found, ignoring case and Latin
/// diacritics, in one of [fields], exactly. An empty query matches nothing:
/// the search shows nothing until something is typed. With [folded] the
/// fields are already in [searchForm], as a cached index holds them.
bool matchesAll(String query, Iterable<String> fields, {bool folded = false}) {
  final searchable = folded
      ? fields.toList()
      : <String>[for (final f in fields) searchForm(f)];
  return rankWords(queryWords(query), searchable, typos: false) != null;
}

/// What a deck is, for the `kind:` token and its chip, read from what decks
/// carry today, with no new deck field: reading; grammar (a pattern, a
/// grammar or rules deck, or the grammar tag); script (the script tag); a
/// deck whose cards are sentences for half or more, or phrasebook chunks,
/// has no kind (owner, 2026-10-16: "Leave out phrases as that will
/// otherwise confuse people"); every other deck is words.
SearchKind? searchKindOf(DeckEntry entry) {
  final deck = entry.deck;
  if (deck.kind == DeckKind.reading) return SearchKind.reading;
  if (deck.pattern != null ||
      deck.kind == DeckKind.grammar ||
      deck.kind == DeckKind.rules ||
      deck.tags.contains('grammar')) {
    return SearchKind.grammar;
  }
  if (entry.isScript) return SearchKind.script;
  final cards = deck.cards;
  if (cards.isEmpty) return SearchKind.words;
  final sentences = cards.where((c) => c.phrasebook || isSentence(c)).length;
  return sentences * 2 >= cards.length ? null : SearchKind.words;
}

/// The kinds the decks of [language]'s course are of: what `kind:` offers of
/// the deck kinds (#2450).
Set<SearchKind> searchKindsOf(AppState state, String language) =>
    state.derived(('searchKinds', language), () {
      final native = state.courseNative(language);
      return <SearchKind>{
        for (final entry in state.decksOf(language))
          if (entry.deck.native.code == native) ?searchKindOf(entry),
      };
    });

/// A card and its searchable text, folded once.
typedef _IndexedCard = ({
  DeckEntry entry,
  Card card,
  List<String> fields,
  List<String> readings,
});

/// A deck's searchable cards, built the first time it is searched and kept
/// as long as the deck is.
final Expando<List<_IndexedCard>> _cardIndex = Expando<List<_IndexedCard>>(
  'card search index',
);

List<_IndexedCard> _indexOf(DeckEntry entry) =>
    _cardIndex[entry] ??= <_IndexedCard>[
      // A grammar deck's cells and a rules deck's are forms of words taught
      // elsewhere, as on a unit's screen; set cards are not cards at all.
      if (entry.deck.pattern == null &&
          entry.deck.kind != DeckKind.reading &&
          entry.deck.kind != DeckKind.rules)
        for (final card in entry.cards)
          if (card is! QuestionCard && !card.practiceOnly)
            (
              entry: entry,
              card: card,
              fields: <String>[
                for (final field in cardSearchFields(card))
                  if (field.isNotEmpty) searchForm(field),
              ],
              readings: looseReadings(card.readings.map(searchForm)),
            ),
    ];

/// A grammar table's row and its searchable text, folded once.
typedef _IndexedEntry = ({
  PatternEntry entry,
  List<String> fields,
  List<String> readings,
});

final Expando<List<_IndexedEntry>> _entryIndex = Expando<List<_IndexedEntry>>(
  'grammar table search index',
);

/// A grammar table's rows by what a search can find them by: the lemma, its
/// reading and its gloss.
List<_IndexedEntry> _entriesOf(DeckEntry entry) =>
    _entryIndex[entry] ??= <_IndexedEntry>[
      for (final row in entry.deck.pattern?.entries ?? const <PatternEntry>[])
        (
          entry: row,
          fields: <String>[
            for (final field in <String?>[row.lemma, row.reading, row.gloss])
              if (field != null && field.isNotEmpty) searchForm(field),
          ],
          readings: looseReadings(<String>[
            if (row.reading case final reading?) searchForm(reading),
          ]),
        ),
    ];

/// Whether [query], folded, is a whole word or phrase of [hit]: how it is
/// written, how it sounds or what it means (#2448). False for a hit that is not
/// a word, and when nothing is typed.
bool isWordOf(SearchHit hit, String query) =>
    query.isNotEmpty &&
    switch (hit) {
      CardHit() => cardSearchFields(
        hit.card,
      ).any((f) => searchForm(f) == query),
      EntryHit() => <String?>[
        hit.entry.lemma,
        hit.entry.reading,
        hit.entry.gloss,
      ].any((f) => f != null && searchForm(f) == query),
      _ => false,
    };

/// Whether cards are looked up through the SQLite FTS5 index when the
/// platform has one (#527, ADR-0049). Tests turn it off to run the pure-Dart
/// matcher alone, the fallback.
bool searchIndexEnabled = true;

CardSearchIndex? _sharedIndex;
bool _indexProbed = false;

/// The index, or null where there is none: the web, or a SQLite without
/// FTS5 or its trigram tokenizer, which the first call finds out.
CardSearchIndex? _liveIndex() {
  if (!searchIndexEnabled) return null;
  if (!_indexProbed) {
    _indexProbed = true;
    _sharedIndex = CardSearchIndex.tryOpen();
  }
  return _sharedIndex;
}

/// The index each deck entry's cards were put in, so that a deck is added
/// once and added again only when the catalog gives a new entry for it.
final Expando<CardSearchIndex> _indexedIn = Expando<CardSearchIndex>(
  'card index of',
);

/// The ids of the cards of [entries] that could match [words], from the FTS5
/// index (a superset: the matcher still decides), or null when there is no
/// index or it cannot narrow the search. Any failure turns the index off
/// and leaves the matcher to scan everything.
Set<String>? _candidateCards(
  Iterable<DeckEntry> entries,
  List<String> words,
  bool typos,
) {
  final index = _liveIndex();
  if (index == null || words.isEmpty) return null;
  try {
    for (final entry in entries) {
      if (identical(_indexedIn[entry], index) && index.hasDeck(entry.id)) {
        continue;
      }
      index.addDeck(entry.id, <IndexedFields>[
        for (final c in _indexOf(entry)) (card: c.card.id, fields: c.fields),
      ]);
      _indexedIn[entry] = index;
    }
    return index.candidates(words, typos: typos);
  } on Object {
    _sharedIndex?.close();
    _sharedIndex = null;
    return null;
  }
}

/// A card's status as the `status:` token reads it (#527): set aside is
/// read over all the card's skills, since the drillable ones leave
/// set-aside pairs out; struggling counts lifetime lapses, as the Leeches
/// page does.
CardStatus Function(Card card) cardStatusReader(AppState state) {
  final modesOf = state.drillableModesNow();
  final effects = LeechEffects(state.progress.leechActions);
  final now = state.now();
  final lapses = <ProgressKey, int>{
    for (final leech in state.progress.index.leeches()) leech.key: leech.lapses,
  };
  return (card) {
    final setAside = DrillMode.drills.any(
      (mode) => effects.isSetAside((cardId: card.id, mode: mode)),
    );
    final skills = <SkillState>[
      for (final mode in modesOf(card))
        _skillOf(state, card, mode, now, lapses[(cardId: card.id, mode: mode)]),
    ];
    return cardStatusOf(setAside: setAside, skills: skills);
  };
}

SkillState _skillOf(
  AppState state,
  Card card,
  DrillMode mode,
  DateTime now,
  int? lapses,
) {
  final s = state.progress.stateOf(card.id, mode);
  return SkillState(
    scheduled: s != null,
    intervalDays: s?.intervalDays ?? 0,
    due: s?.isDue(now) ?? false,
    lapses: lapses ?? 0,
  );
}

/// The themes [language]'s course has a theme deck for, in
/// `decks/themes.yaml`'s order: what `theme:` offers (owner, 2026-10-16:
/// "Only this course's").
List<DeckTheme> courseThemes(AppState state, String language) {
  final used = <String>{
    for (final entry in state.decksOf(language))
      if (entry.language.code == language)
        if (state.themeOf(entry) case final theme?) theme.id,
  };
  return <DeckTheme>[
    for (final theme in state.themes)
      if (used.contains(theme.id)) theme,
  ];
}

/// Every script [language]'s course is written in: those of all its decks, as
/// a deck names only its own. Japanese's first decks are in kana alone and its
/// kanji decks name kanji beside it (#2442).
Set<String> courseScripts(AppState state, LanguageInfo language) => <String>{
  ...language.allScripts,
  for (final entry in state.decksOf(language.code))
    ...entry.language.allScripts,
};

/// The script [text] is typed in when it is not one the course reads: not
/// Latin (read as the transliteration and as English) and not one of
/// [scripts], every script of the course ([courseScripts]). Such a query is
/// not searched; the learner is offered what to do instead (mockup section 7).
String? foreignScript(String text, Iterable<String> scripts) {
  final script = scriptOf(text);
  if (script == null || script == 'latin') return null;
  return scriptBelongsTo(script, scripts) ? null : script;
}

/// What a search found, with what the screen says about it.
class SearchOutcome {
  const SearchOutcome({
    this.hits = const <SearchHit>[],
    this.broken = const <BrokenDeck>[],
    this.parsed = const ParsedSearch(),
    this.chips = const <SearchToken, String>{},
    this.closeOnly = false,
    this.correction,
    this.otherKinds = 0,
    this.foreign,
  });

  final List<SearchHit> hits;
  final List<BrokenDeck> broken;

  /// The bar's text read, with the typed tokens in [chips] as well.
  final ParsedSearch parsed;

  /// Every chip: those the bar holds and those typed.
  final Map<SearchToken, String> chips;

  /// Everything was found despite a typo: "Close matches for ...".
  final bool closeOnly;

  /// What was searched for in place of what was typed, when [closeOnly] and a
  /// word near enough was found.
  final Correction? correction;

  /// With a kind chosen and nothing of it, how many results of the other
  /// kinds there are.
  final int otherKinds;

  /// A script the course does not read, which the query is typed in.
  final String? foreign;

  /// Whether there is anything to search for: text or a chip.
  bool get active => parsed.text.isNotEmpty || chips.isNotEmpty;

  bool get isEmpty => hits.isEmpty && broken.isEmpty;
}

/// What the bar's [text] and [chips] find in [languages]' courses, in the
/// order of [languages]: units by their name, their decks' names, kinds and
/// themes (and a theme's tags, after names), their level or their language;
/// units still being written by name; decks a course leaves out; then the
/// course's cards, one row each, however many (#527). Words found as typed
/// come first; with none, or only a part of one, those whose reading is typed
/// the everyday way (#2444). Only when nothing at all is found is a typo
/// allowed for: the nearest word is searched for in place of the one typed
/// (#2443), or with none near enough, everything close is listed. `kind:`, `status:` and `theme:` narrow it, and
/// with chips and no text everything they allow is listed, in path order.
SearchOutcome runSearch(
  AppState state,
  AppLocalizations l10n, {
  required String text,
  Map<SearchToken, String> chips = const <SearchToken, String>{},
  required List<LanguageInfo> languages,
  CoursePlan Function(String language)? planOf,
}) {
  final parsed = parseSearch(
    text,
    themes: <String>[for (final t in state.themes) t.id],
  );
  // The culture chips narrow the culture part, which the screen searches.
  final all = deckChipsOf(<SearchToken, String>{...chips, ...parsed.chips});
  final words = queryWords(parsed.text);
  final q = parsed.text.trim();
  final broken = <BrokenDeck>[
    if (q.isNotEmpty)
      for (final file in state.brokenDecks)
        if (file.fileName.toLowerCase().contains(q.toLowerCase())) file,
  ];
  if (words.isEmpty && all.isEmpty) {
    return SearchOutcome(parsed: parsed, chips: all);
  }
  if (languages.isNotEmpty && words.isNotEmpty) {
    final foreign = foreignScript(
      parsed.text,
      courseScripts(state, languages.first),
    );
    if (foreign != null) {
      return SearchOutcome(parsed: parsed, chips: all, foreign: foreign);
    }
  }
  List<SearchHit> collect(
    Map<SearchToken, String> chips, {
    List<String>? instead,
    bool typos = false,
    bool loose = false,
    List<List<String>>? matched,
  }) => _collect(
    state,
    l10n,
    instead ?? words,
    chips,
    languages,
    planOf,
    typos: typos,
    loose: loose,
    corrected: instead != null,
    matched: matched,
  );

  var hits = collect(all);
  if (words.isNotEmpty &&
      !hits.any((h) => h.rank ~/ 2 <= MatchQuality.start.index)) {
    hits = collect(all, loose: true);
  }
  var closeOnly = false;
  Correction? correction;
  if (hits.isEmpty && words.isNotEmpty) {
    final matched = <List<String>>[];
    hits = collect(all, typos: true, matched: matched);
    closeOnly = hits.isNotEmpty;
    correction = correctionOf(words, matched);
    if (correction != null) {
      final nearest = collect(all, instead: correction.words);
      if (nearest.isEmpty) {
        correction = null;
      } else {
        hits = nearest;
      }
    }
  }
  var otherKinds = 0;
  if (hits.isEmpty && all.containsKey(SearchToken.kind)) {
    final without = <SearchToken, String>{...all}..remove(SearchToken.kind);
    var other = collect(without);
    if (other.isEmpty && words.isNotEmpty) {
      other = collect(without, typos: true);
    }
    otherKinds = other.length;
  }
  return SearchOutcome(
    hits: hits,
    broken: broken,
    parsed: parsed,
    chips: all,
    closeOnly: closeOnly,
    correction: correction,
    otherKinds: otherKinds,
  );
}

/// What [words] find, as [runSearch] says. [loose] also finds a reading typed
/// the everyday way; [corrected] says the words are not those typed, so that
/// what they find is close and no more; and the text of each thing found is
/// added to [matched].
List<SearchHit> _collect(
  AppState state,
  AppLocalizations l10n,
  List<String> words,
  Map<SearchToken, String> chips,
  List<LanguageInfo> languages,
  CoursePlan Function(String language)? planOf, {
  required bool typos,
  required bool loose,
  required bool corrected,
  List<List<String>>? matched,
}) {
  int? rankAll(
    List<String> fields, [
    List<String> readings = const <String>[],
  ]) {
    final rank = rankWords(
      words,
      fields,
      typos: typos,
      readings: loose ? readings : const <String>[],
    );
    if (rank == null) return null;
    matched?.add(fields);
    return corrected ? rank + MatchQuality.close.index : rank;
  }

  final kindChip = chips[SearchToken.kind] == null
      ? null
      : SearchKind.values.byName(chips[SearchToken.kind]!);
  final statusChip = switch (chips[SearchToken.status]) {
    final slug? => CardStatus.values.firstWhere((s) => s.slug == slug),
    null => null,
  };
  final themeChip = chips[SearchToken.theme];
  final themes = state.themesByDeck;
  final statusOf = statusChip == null ? null : cardStatusReader(state);
  final narrowed = chips.isNotEmpty;

  bool deckAllowed(DeckEntry e) =>
      (kindChip == null || searchKindOf(e) == kindChip) &&
      (themeChip == null || state.themeOf(e)?.id == themeChip);

  // A rank from the words, by names first and then by a theme's tags.
  (int, String?)? rankOf(List<String> names, List<String> tags) {
    if (words.isEmpty) return (0, null);
    final byName = rankAll(names);
    if (byName != null) return (byName * 2, null);
    if (tags.isEmpty) return null;
    final byTag = rankAll(<String>[...names, ...tags]);
    if (byTag == null) return null;
    final tag = tags.firstWhere(
      (t) => matchWord(words.first, <String>[t], typos: typos) != null,
      orElse: () => tags.first,
    );
    return (byTag * 2 + 1, tag);
  }

  List<String> fold(Iterable<String> texts) => <String>[
    for (final t in texts)
      if (t.isNotEmpty) searchForm(t),
  ];

  final units = <SearchHit>[];
  final cards = <SearchHit>[];
  for (final language in languages) {
    final code = language.code;
    // Found by the name shown as well as by the English one.
    final shownName = l10n.languageNameOf(code, language.name);
    final names = <String>[
      language.name,
      if (shownName != language.name) shownName,
    ];
    final plan = planOf?.call(code) ?? coursePlanOf(state, code);
    final courseUnits = state.courseUnits(code);
    final inCourse = <String>{};
    for (final (i, decks) in courseUnits.indexed) {
      inCourse.addAll(decks.map((e) => e.id));
      if (statusChip != null) continue;
      // Words are listed one row each, never by the units that teach them
      // (#2449).
      if (kindChip == SearchKind.words) continue;
      if (!decks.any(deckAllowed)) continue;
      final title = unitTitle(state, decks);
      final found = unitOfDeck(state, decks.first.id, plan: plan);
      final unitNames = fold(<String>[
        title,
        ...names,
        ?found?.level?.label,
        for (final entry in decks) ...<String>[
          entry.deck.name,
          ?themes[entry.id]?.name,
          deckKindLabel(l10n, entry),
        ],
      ]);
      final tags = fold(<String>[
        for (final entry in decks) ...?themes[entry.id]?.tags,
      ]);
      final ranked = rankOf(unitNames, tags);
      if (ranked == null) continue;
      units.add(
        UnitHit(
          language,
          number: i + 1,
          title: title,
          decks: decks,
          level: found?.level,
          rank: ranked.$1,
          kind: kindChip ?? decks.map(searchKindOf).nonNulls.firstOrNull,
          tag: ranked.$2,
        ),
      );
    }
    if (!narrowed) {
      final toDownload = unitsToDownload(
        state,
        plan,
        code,
        state.courseNative(code) ?? '',
      );
      for (final coming in plan.coming) {
        final r = rankAll(
          fold(<String>[coming.title, ...names, ?coming.level?.label]),
        );
        if (r != null) {
          units.add(
            ComingHit(
              language,
              coming,
              rank: r * 2,
              toDownload: toDownload.contains(coming),
            ),
          );
        }
      }
    }
    final native = state.courseNative(code);
    for (final entry in state.decksOf(code)) {
      if (entry.language.code != code) continue;
      if (!inCourse.contains(entry.id) &&
          statusChip == null &&
          kindChip != SearchKind.words &&
          deckAllowed(entry)) {
        final deckNames = fold(<String>[
          entry.deck.name,
          ...names,
          ?themes[entry.id]?.name,
          deckKindLabel(l10n, entry),
        ]);
        final ranked = rankOf(
          deckNames,
          fold(themes[entry.id]?.tags ?? const []),
        );
        if (ranked != null) {
          units.add(
            DeckHit(
              language,
              entry,
              rank: ranked.$1,
              kind: searchKindOf(entry),
              tag: ranked.$2,
            ),
          );
        }
      }
    }
    final courseDecks = <DeckEntry>[
      for (final entry in state.decksOf(code))
        if (entry.language.code == code &&
            entry.deck.native.code == native &&
            deckAllowed(entry))
          entry,
    ];
    // The index holds readings as they are written, not in loose forms.
    final allowed = loose ? null : _candidateCards(courseDecks, words, typos);
    // A card taught in several decks is one row, named by the deck that
    // teaches it first, with the count of the others.
    final found = <String>{};
    final others = <String, Set<String>>{};
    for (final entry in courseDecks) {
      final kind = searchKindOf(entry);
      for (final indexed in _indexOf(entry)) {
        if (allowed != null && !allowed.contains(indexed.card.id)) continue;
        var rank = 0;
        if (words.isNotEmpty) {
          final r = rankAll(indexed.fields, indexed.readings);
          if (r == null) continue;
          rank = r * 2;
        }
        if (statusOf != null && statusOf(indexed.card) != statusChip) {
          continue;
        }
        final id = indexed.card.id;
        if (!found.add(id)) {
          others.putIfAbsent(id, () => <String>{}).add(entry.id);
        } else {
          cards.add(
            CardHit(
              language,
              indexed.card,
              deck: entry,
              rank: rank,
              kind: kind,
            ),
          );
        }
      }
    }
    for (final (i, hit) in cards.indexed.toList()) {
      if (hit is CardHit) {
        final more = others[hit.card.id];
        if (more != null) {
          cards[i] = CardHit(
            hit.language,
            hit.card,
            deck: hit.deck,
            moreDecks: more.length,
            rank: hit.rank,
            kind: hit.kind,
          );
        }
      }
    }
    // A grammar table's rows are found as words too, unless the course
    // teaches the lemma as a word that was found already.
    if (statusChip == null) {
      final taught = <String>{
        for (final hit in cards)
          if (hit is CardHit && hit.language.code == code)
            searchForm(hit.card.target),
      };
      for (final entry in courseDecks) {
        if (entry.deck.pattern == null) continue;
        for (final row in _entriesOf(entry)) {
          if (words.isEmpty) continue;
          final r = rankAll(row.fields, row.readings);
          if (r == null || taught.contains(searchForm(row.entry.lemma))) {
            continue;
          }
          cards.add(
            EntryHit(
              language,
              entry,
              row.entry,
              rank: r * 2,
              kind: SearchKind.grammar,
            ),
          );
        }
      }
    }
  }
  // Stable: a word that is just what was typed comes before one that holds it,
  // and equal ranks keep the path's order.
  final query = words.join(' ');
  List<SearchHit> ordered(List<SearchHit> hits) {
    final indexed =
        <(int, int, SearchHit)>[
          for (final (i, hit) in hits.indexed)
            (hit.rank * 2 + (isWordOf(hit, query) ? 0 : 1), i, hit),
        ]..sort((a, b) {
          final byRank = a.$1.compareTo(b.$1);
          return byRank != 0 ? byRank : a.$2.compareTo(b.$2);
        });
    return <SearchHit>[for (final (_, _, hit) in indexed) hit];
  }

  return <SearchHit>[...ordered(units), ...ordered(cards)];
}

/// The hits of [query] alone, the units first and then the cards: the
/// search without the bar's chips. [chips] narrow it as the bar's do.
List<SearchHit> searchCourses(
  AppState state,
  AppLocalizations l10n,
  String query,
  List<LanguageInfo> languages, {
  CoursePlan Function(String language)? planOf,
  Map<SearchToken, String> chips = const <SearchToken, String>{},
}) => runSearch(
  state,
  l10n,
  text: query,
  chips: chips,
  languages: languages,
  planOf: planOf,
).hits;

/// One line the search suggests while typing (mockup section 1): a
/// completion of what is typed.
class SearchSuggestion {
  const SearchSuggestion(this.text, {this.token});

  /// The whole text it puts in the bar.
  final String text;

  /// The token it names, if it is a token's name.
  final SearchToken? token;
}

/// At most [max] completions of [typed], never what is typed itself: the
/// token names that start with it, then the course's deck and unit names,
/// then the words its cards know, the commonest first. After several words the
/// last is completed only as the course itself goes on with them, so that
/// "thank yo" is "thank you" and never "thank younger" (#2448). None for a typo
/// with no completion, and none for a query in another script.
List<SearchSuggestion> searchSuggestions(
  AppState state,
  AppLocalizations l10n,
  String typed,
  LanguageInfo language, {
  int max = 3,
}) {
  final text = typed.trimLeft();
  final folded = searchForm(text.trimRight());
  if (folded.isEmpty) return const <SearchSuggestion>[];
  final script = scriptOf(folded);
  if (script != null && script != 'latin') return const <SearchSuggestion>[];
  final split = text.lastIndexOf(RegExp(r'\s'));
  final before = split < 0 ? '' : text.substring(0, split + 1);
  final last = searchForm(text.substring(split + 1));
  if (last.isEmpty) return const <SearchSuggestion>[];
  final out = <SearchSuggestion>[];
  final seen = <String>{folded};
  void add(SearchSuggestion s) {
    if (out.length < max && seen.add(searchForm(s.text))) out.add(s);
  }

  if (before.isEmpty) {
    for (final token in SearchToken.values) {
      final name = '${token.key}:';
      if (name.startsWith(last) && name != last) {
        add(SearchSuggestion(name, token: token));
      }
    }
  }
  final code = language.code;
  for (final decks in state.courseUnits(code)) {
    for (final name in <String>[unitTitle(state, decks)]) {
      if (searchForm(name).startsWith(folded)) add(SearchSuggestion(name));
    }
    for (final entry in decks) {
      if (searchForm(entry.deck.name).startsWith(folded)) {
        add(SearchSuggestion(entry.deck.name));
      }
    }
  }
  if (out.length < max) {
    final native = state.courseNative(code);
    final counts = <String, int>{};
    void count(String word) => counts[word] = (counts[word] ?? 0) + 1;
    final phrase = queryWords(text).join(' ');
    for (final entry in state.decksOf(code)) {
      if (entry.language.code != code || entry.deck.native.code != native) {
        continue;
      }
      for (final indexed in _indexOf(entry)) {
        for (final field in indexed.fields) {
          if (before.trim().isNotEmpty) {
            if (_wordAfter(field, phrase) case final rest?) count('$last$rest');
            continue;
          }
          for (final word in wordsOf(field)) {
            if (word.length > last.length &&
                word.startsWith(last) &&
                isLatinText(word)) {
              count(word);
            }
          }
        }
      }
    }
    final words = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    for (final word in words) {
      add(SearchSuggestion('$before$word'));
    }
  }
  return out;
}

final RegExp _letter = RegExp(r'[\p{L}\p{M}\p{N}]', unicode: true);

/// The letters that finish the last word of [phrase] where [field] has the
/// phrase, from the start of a word; null where it has not, or the word is
/// whole there.
String? _wordAfter(String field, String phrase) {
  for (final match in phrase.allMatches(field)) {
    if (match.start > 0 && _letter.hasMatch(field[match.start - 1])) continue;
    var end = match.end;
    while (end < field.length && _letter.hasMatch(field[end])) {
      end++;
    }
    if (end > match.end) return field.substring(match.end, end);
  }
  return null;
}

/// The search's results, as slivers inside the Decks tab's own scrolling
/// (#528): a row per unit, deck or card found, built as the list scrolls (no
/// cap, owner, 2026-10-21), each with its kind as a chip that narrows the
/// search to that kind when tapped; then deck files that could not be read.
class SearchResultsSliver extends StatelessWidget {
  const SearchResultsSliver({
    super.key,
    required this.outcome,
    required this.query,
    required this.onKind,
    required this.onRemoveKind,
    this.kindChips = true,
  });

  final SearchOutcome outcome;

  /// Whether each row carries its kind as a chip that narrows the search. The
  /// typed result tabs turn it off: the tab is the kind.
  final bool kindChips;

  /// The text the learner typed, for the lines that quote it.
  final String query;

  /// A kind chip on a row was tapped.
  final ValueChanged<SearchKind> onKind;

  /// "Remove kind: ..." was tapped.
  final VoidCallback onRemoveKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final answers = state.recentAnswers;
    final hits = outcome.hits;
    final quoted = outcome.parsed.text.isEmpty
        ? query.trim()
        : outcome.parsed.text;
    if (hits.isEmpty && outcome.broken.isEmpty) {
      if (!outcome.active || outcome.foreign != null) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }
      final kind = outcome.chips[SearchToken.kind];
      final kindLabel = kind == null
          ? null
          : searchKindLabel(l10n, SearchKind.values.byName(kind));
      final noKind = kindLabel != null && outcome.otherKinds > 0;
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.gutter,
            vertical: 32,
          ),
          child: Column(
            children: <Widget>[
              Text(
                noKind
                    ? l10n.searchNoKind(kindLabel.toLowerCase(), quoted)
                    : l10n.searchNothing(quoted),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                noKind
                    ? l10n.searchOtherKinds(outcome.otherKinds)
                    : l10n.searchNothingBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (noKind) ...<Widget>[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: onRemoveKind,
                  child: Text(l10n.searchRemoveKind(kindLabel)),
                ),
              ],
            ],
          ),
        ),
      );
    }
    const outer = Radius.circular(AppRadii.card);
    const inner = Radius.circular(AppRadii.control);
    BorderRadius radius(int i) => BorderRadius.vertical(
      top: i == 0 ? outer : inner,
      bottom: i == hits.length - 1 ? outer : inner,
    );
    return SliverMainAxisGroup(
      slivers: <Widget>[
        if (outcome.closeOnly && hits.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
              child: Text(
                l10n.searchCloseMatches(quoted),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        SliverList.builder(
          itemCount: hits.length,
          itemBuilder: (context, i) {
            final hit = hits[i];
            final Widget row = hit is CardHit
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      CardRow(
                        card: hit.card,
                        language: hit.language,
                        mastery: answers.of(hit.card.id),
                        onTap: () => showWordSheet(
                          context,
                          card: hit.card,
                          language: hit.language,
                        ),
                      ),
                      if (hit.moreDecks > 0)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            0,
                            12,
                            6,
                          ),
                          child: Text(
                            l10n.searchTaughtIn(
                              hit.deck.deck.name,
                              hit.moreDecks,
                            ),
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (kindChips)
                        _KindChipLine(kind: hit.kind, onKind: onKind),
                    ],
                  )
                : _HitTile(hit: hit, state: state, onKind: onKind);
            return Padding(
              padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : 4),
              child: Material(
                color: scheme.surfaceContainerLow,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: radius(i)),
                child: row,
              ),
            );
          },
        ),
        if (outcome.broken.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: hits.isNotEmpty ? 16 : 0,
              ),
              child: GroupedList(
                outerRadius: AppRadii.card,
                gap: 4,
                children: <Widget>[
                  for (final file in outcome.broken)
                    BrokenDeckTile(broken: file),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A kind's name as the chip and the token's value show it.
String searchKindLabel(AppLocalizations l10n, SearchKind kind) =>
    switch (kind) {
      SearchKind.words => l10n.searchKindWords,
      SearchKind.grammar => l10n.searchKindGrammar,
      SearchKind.script => l10n.searchKindScript,
      SearchKind.reading => l10n.searchKindReading,
    };

/// A row's kind as a chip; a tap narrows the search to that kind.
class _KindChip extends StatelessWidget {
  const _KindChip({required this.kind, required this.onKind});

  final SearchKind kind;
  final ValueChanged<SearchKind> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final label = searchKindLabel(l10n, kind);
    return Semantics(
      button: true,
      label: l10n.searchChip(SearchToken.kind.key, label),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.control),
        onTap: () => onKind(kind),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: scheme.onSecondaryContainer),
          ),
        ),
      ),
    );
  }
}

/// The line holding a card row's kind chip.
class _KindChipLine extends StatelessWidget {
  const _KindChipLine({required this.kind, required this.onKind});

  final SearchKind? kind;
  final ValueChanged<SearchKind> onKind;

  @override
  Widget build(BuildContext context) {
    final kind = this.kind;
    if (kind == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 12, 10),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _KindChip(kind: kind, onKind: onKind),
      ),
    );
  }
}

/// One result: its name, "Telugu · A1 · 18 words · 2 rules", and a pill.
class _HitTile extends StatelessWidget {
  const _HitTile({
    required this.hit,
    required this.state,
    required this.onKind,
  });

  final SearchHit hit;
  final AppState state;
  final ValueChanged<SearchKind> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hit = this.hit;
    final language = l10n.languageNameOf(hit.language.code, hit.language.name);
    final (
      String title,
      String line,
      Widget pill,
      VoidCallback? onTap,
    ) = switch (hit) {
      UnitHit() => (
        hit.title,
        joinParts(l10n, <String>[
          language,
          ?hit.level?.label,
          unitMeta(l10n, state, UnitContent(hit.decks)),
        ]),
        _unitPill(hit),
        () => opensUnit(state, hit.decks.first.id)
            ? AppNavigator.openUnit(context, hit.decks.first.id)
            : AppNavigator.openDeck(context, hit.decks.first.id),
      ),
      ComingHit() => (
        hit.unit.title,
        joinParts(l10n, <String>[
          language,
          ?hit.unit.level?.label,
          comingUnitText(
            l10n,
            state,
            hit.unit,
            language: hit.language.code,
            toDownload: hit.toDownload,
          ),
        ]),
        hit.toDownload
            ? const SizedBox.shrink()
            : Pill(
                text: l10n.pathComing,
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
        null,
      ),
      EntryHit() => (
        hit.entry.lemma,
        joinParts(l10n, <String>[
          language,
          ?quotedReading(
            context,
            reading: hit.entry.reading,
            ipa: hit.entry.ipa,
            target: hit.entry.lemma,
          ),
          hit.entry.gloss,
        ]),
        const SizedBox.shrink(),
        () => opensUnit(state, hit.deck.id)
            ? AppNavigator.openUnit(context, hit.deck.id)
            : AppNavigator.openDeck(context, hit.deck.id),
      ),
      // Drawn as a CardRow, not as a tile.
      CardHit() => (hit.card.target, language, const SizedBox.shrink(), null),
      DeckHit() => (
        hit.entry.deck.name,
        joinParts(l10n, <String>[language, deckKindLabel(l10n, hit.entry)]),
        DeckBadge.forEntry(state, hit.entry),
        () => AppNavigator.openDeck(context, hit.entry.id),
      ),
    };
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (hit.tag case final tag?)
                    Text(
                      l10n.searchTagged(tag),
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (hit.kind case final kind?)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 6),
                      child: _KindChip(kind: kind, onKind: onKind),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            pill,
          ],
        ),
      ),
    );
    return MergeSemantics(
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }

  /// A unit's pill: reviews due, Done, Not done, or Start for a language
  /// the profile does not learn.
  Widget _unitPill(UnitHit hit) {
    final language = hit.decks.first.language.code;
    if (!state.currentProfile.learns(language)) {
      return const DeckBadge(kind: DeckBadgeKind.start);
    }
    final due = state.dueInDecks(hit.decks);
    if (due > 0) return DeckBadge(kind: DeckBadgeKind.due, count: due);
    return hit.decks.every(state.isFinished)
        ? const DeckBadge(kind: DeckBadgeKind.done)
        : const DeckBadge(kind: DeckBadgeKind.notDone);
  }
}
