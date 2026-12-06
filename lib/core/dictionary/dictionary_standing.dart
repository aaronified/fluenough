import '../models/card.dart';
import '../progress/recent_answers.dart';
import '../progress/unlocks.dart';
import '../review/fix_text.dart' show nfc;
import 'dictionary_entry.dart';
import 'pack_reader.dart';

/// How a card has a word: it is the word, or holds it in a phrase or in a
/// sentence (four words or more).
enum CardFit { word, phrase, sentence }

/// Where the learner stands with the words of a language, by spelling, for
/// the dictionary's pills (docs/mockups/dictionary.md, "What the pills
/// mean"): the app's own [MasteryLevel], read through [RecentAnswers] from
/// the review log, with no threshold of its own and nothing stored.
///
/// The cards are those of every deck of the language, whatever the deck's
/// kind (owner, 2026-12-03). A word is a card's `target` or one of its
/// `target_scripts` spellings, NFC. A word in several decks takes its best
/// standing, and the forms of a word count for the word they are a form of
/// ([Unlocks.baseOf]), as the unlock gate counts them.
///
/// A word that only occurs inside a card's phrase or sentence, or is the
/// written base of a card, is in the decks but is never more than New: its
/// level comes only from a card whose whole spelling is that word.
class DictionaryStanding {
  /// The standing of the words of [cards] (one language's), from [answers].
  DictionaryStanding(Iterable<Card> cards, RecentAnswers answers) {
    final all = cards.toList();
    final byId = <String, Card>{for (final c in all) c.id: c};
    for (final card in all) {
      final level = answers.of(card.id).level;
      _credit(card, level);
      for (final base in card.bases) {
        final written = base.base;
        if (written != null) _creditInside(written, null);
      }
      final base = Unlocks.baseOf(card);
      final baseCard = base == card.id ? null : byId[base];
      if (baseCard != null) _credit(baseCard, level);
    }
  }

  final Map<String, MasteryLevel> _byWord = <String, MasteryLevel>{};
  final Map<String, List<Card>> _cardsOf = <String, List<Card>>{};

  /// The cards whose text contains a word without being that word, by word.
  final Map<String, List<({Card card, CardFit fit})>> _inside =
      <String, List<({Card card, CardFit fit})>>{};

  /// The cards (by deck and id) already listed under a word of [_inside].
  final Set<String> _insideSeen = <String>{};

  /// How a word is keyed: NFC and lower case, so a card spelled `Casa` and a
  /// headword `casa` are one word. A card keeps its own text for display.
  static String _key(String text) => nfc(text.trim().toLowerCase());

  void _credit(Card card, MasteryLevel level) {
    for (final spelling in <String>[
      card.target,
      ...card.targetScripts.values,
    ]) {
      final tokens = tokensOf(spelling);
      // A spelling of one word, with or without punctuation (Gracias.), is
      // that word; a longer one is a phrase or sentence that holds its words.
      final word = tokens.length == 1 ? tokens.single : _key(spelling);
      if (word.isEmpty) continue;
      final old = _byWord[word];
      if (old == null || level.index > old.index) _byWord[word] = level;
      final cards = _cardsOf[word] ??= <Card>[];
      if (!cards.contains(card)) cards.add(card);
      if (tokens.length > 1) _creditInside(spelling, card, tokens);
    }
  }

  /// Credits each word of [tokens] (the words [spelling] is written with) as
  /// in the decks, at New unless a card that is the word gives it a level.
  /// [card], when given, is listed under each word it holds; a base word
  /// (no card) is only credited.
  void _creditInside(String spelling, Card? card, [List<String>? words]) {
    final tokens = words ?? tokensOf(spelling);
    if (card == null) {
      final whole = _key(spelling);
      if (whole.isNotEmpty) {
        _byWord.putIfAbsent(whole, () => MasteryLevel.fresh);
      }
    }
    final fit = tokens.length < 4 ? CardFit.phrase : CardFit.sentence;
    for (final token in tokens) {
      _byWord.putIfAbsent(token, () => MasteryLevel.fresh);
      if (card == null) continue;
      if (!_insideSeen.add('$token|${card.deckId}/${card.id}')) continue;
      (_inside[token] ??= <({Card card, CardFit fit})>[]).add((
        card: card,
        fit: fit,
      ));
    }
  }

  /// The words [text] is written with, with where each starts and ends in
  /// [text]: split on white space, punctuation and symbols (apostrophes and
  /// hyphens included, in any script). None is empty. A text written without
  /// spaces is one span.
  static List<({int start, int end})> tokenSpans(String text) {
    final spans = <({int start, int end})>[];
    var at = 0;
    for (final gap in _separators.allMatches(text)) {
      if (gap.start > at) spans.add((start: at, end: gap.start));
      at = gap.end;
    }
    if (at < text.length) spans.add((start: at, end: text.length));
    return spans;
  }

  /// The words [spelling] is written with ([tokenSpans]), NFC and lower case.
  static List<String> tokensOf(String spelling) => <String>[
    for (final span in tokenSpans(spelling))
      _key(spelling.substring(span.start, span.end)),
  ];

  /// The spans of [text] that are the words of [headword], every time they
  /// occur, in order and whole, case-insensitively (a headword `a` is the word
  /// `a`, never the letter inside `agua`): empty when [text] has none.
  static List<({int start, int end})> wordSpansIn(
    String text,
    String headword,
  ) {
    final want = tokensOf(headword);
    if (want.isEmpty) return const <({int start, int end})>[];
    final spans = tokenSpans(text);
    final tokens = <String>[
      for (final s in spans) _key(text.substring(s.start, s.end)),
    ];
    final found = <({int start, int end})>[];
    var i = 0;
    while (i + want.length <= tokens.length) {
      var same = true;
      for (var j = 0; j < want.length && same; j++) {
        same = tokens[i + j] == want[j];
      }
      if (same) {
        found.addAll(spans.sublist(i, i + want.length));
        i += want.length;
      } else {
        i++;
      }
    }
    return found;
  }

  static final RegExp _separators = RegExp(r'[\s\p{P}\p{S}]+', unicode: true);

  /// The standing of [word] (as a deck spells it), or null for a word that is
  /// in no deck, which has no pill.
  MasteryLevel? ofWord(String word) => _byWord[_key(word)];

  /// The spellings of [entry] as the standing keys them.
  Set<String> _spellingsOf(DictionaryEntry entry) => <String>{
    for (final spelling in <String>{entry.headword, ...entry.otherForms})
      _key(spelling),
  };

  /// Whether some card is [entry]'s word itself (not only a phrase or a
  /// sentence that holds it): the cards that give the word a level.
  bool hasWordCard(DictionaryEntry entry) =>
      _spellingsOf(entry).any((s) => _cardsOf[s]?.isNotEmpty ?? false);

  /// Every card that has [entry]'s word, with how: the cards that are the
  /// word first, then the cards that hold it in a phrase, then in a
  /// sentence, each card once.
  List<({Card card, CardFit fit})> cardsContaining(DictionaryEntry entry) {
    final seen = <String>{};
    bool fresh(Card c) => seen.add('${c.deckId}/${c.id}');
    final spellings = _spellingsOf(entry);
    final found = <({Card card, CardFit fit})>[
      for (final s in spellings)
        for (final c in _cardsOf[s] ?? const <Card>[])
          if (fresh(c)) (card: c, fit: CardFit.word),
    ];
    final inside = <({Card card, CardFit fit})>[
      for (final s in spellings)
        for (final e in _inside[s] ?? const <({Card card, CardFit fit})>[])
          if (fresh(e.card)) e,
    ];
    for (final fit in <CardFit>[CardFit.phrase, CardFit.sentence]) {
      found.addAll(inside.where((e) => e.fit == fit));
    }
    return found;
  }

  /// The cards of [cardsContaining], without how.
  List<Card> cardsOf(DictionaryEntry entry) => <Card>[
    for (final e in cardsContaining(entry)) e.card,
  ];

  /// The standing of [entry]: the best of its spellings', or null when it is
  /// in no deck.
  MasteryLevel? ofEntry(DictionaryEntry entry) {
    MasteryLevel? best;
    for (final spelling in _spellingsOf(entry)) {
      final level = _byWord[spelling];
      if (level != null && (best == null || level.index > best.index)) {
        best = level;
      }
    }
    return best;
  }

  /// How many distinct spellings the decks hold.
  int get wordCount => _byWord.length;

  /// The entries of [reader]'s pack that are in a deck, by entry number, with
  /// the best standing of the deck words they are the headword of (or whose
  /// other-script headword they are).
  Future<Map<int, MasteryLevel>> join(DictionaryPackReader reader) async =>
      levelsOf(await wordMap(reader));

  /// Which deck spellings each entry of [reader]'s pack stands for, by entry
  /// number. It depends on the words of the decks and the pack, never on the
  /// answers: a screen keeps it and works out [levelsOf] again on each
  /// answer. One index lookup per deck word, and the entry shards are read
  /// once each, in order, to check the spelling: opening the Words tab never
  /// reads the whole pack for it.
  ///
  /// A deck word written with a capital that the pack has in lower case
  /// (Gracias, gracias) is the same word.
  Future<Map<int, List<String>>> wordMap(DictionaryPackReader reader) async {
    final candidates = <int, List<String>>{};
    var looked = 0;
    // The lookups go in key order, so that the words of one index shard are
    // looked up one after the other and the shard is unzipped once. In the
    // order of the decks each lookup could land in another shard than the
    // last, past the reader's few cached shards, and unzip it again: tens of
    // thousands of unzips on the main isolate froze the Words tab of a big
    // pack (Hindustani).
    Future<List<String>> lookUp(
      List<(String, String)> keyed,
      String Function(String word) spelled,
      void Function(int n, String word) found,
    ) async {
      final missed = <String>[];
      keyed.sort((a, b) => a.$2.compareTo(b.$2));
      for (final (word, _) in keyed) {
        // Hand the thread back now and then: a language's decks hold
        // thousands of words.
        if (++looked % 200 == 0) await Future<void>.delayed(Duration.zero);
        final numbers = await reader.headwordNumbers(spelled(word));
        if (numbers.isEmpty) missed.add(word);
        for (final n in numbers) {
          found(n, word);
        }
      }
      return missed;
    }

    void add(int n, String word) => (candidates[n] ??= <String>[]).add(word);
    final missed = await lookUp(
      <(String, String)>[
        for (final word in _byWord.keys) (word, reader.fold(word)),
      ],
      (word) => word,
      add,
    );
    // A deck word written with a capital that the pack has in lower case.
    final lowered = <(String, String)>[
      for (final word in missed)
        if (nfc(word.toLowerCase()) != word)
          (word, reader.fold(nfc(word.toLowerCase()))),
    ];
    await lookUp(lowered, (word) => nfc(word.toLowerCase()), add);
    final numbers = candidates.keys.toList()..sort();
    final mapped = <int, List<String>>{};
    var read = 0;
    for (final n in numbers) {
      // Hand the thread back now and then, so that frames are drawn.
      if (++read % 200 == 0) await Future<void>.delayed(Duration.zero);
      final entry = await reader.entry(n);
      final spellings = <String>{
        _key(entry.headword),
        for (final other in entry.otherForms) _key(other),
      };
      final words = <String>[
        for (final word in candidates[n]!)
          if (spellings.contains(word)) word,
      ];
      if (words.isNotEmpty) mapped[n] = words;
    }
    return mapped;
  }

  /// The best standing of each entry of [map] (from [wordMap]).
  Map<int, MasteryLevel> levelsOf(Map<int, List<String>> map) {
    final joined = <int, MasteryLevel>{};
    for (final MapEntry(key: n, value: words) in map.entries) {
      MasteryLevel? best;
      for (final word in words) {
        final level = _byWord[word];
        if (level != null && (best == null || level.index > best.index)) {
          best = level;
        }
      }
      if (best != null) joined[n] = best;
    }
    return joined;
  }
}
