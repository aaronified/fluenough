import '../models/card.dart';
import '../progress/recent_answers.dart';
import '../progress/unlocks.dart';
import '../review/fix_text.dart' show nfc;
import 'dictionary_entry.dart';
import 'pack_reader.dart';

/// How a card has a word: it is the word, or holds it in a phrase or in a
/// sentence (four words or more, or a card that is rearranged).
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

  void _credit(Card card, MasteryLevel level) {
    for (final spelling in <String>[
      card.target,
      ...card.targetScripts.values,
    ]) {
      final word = nfc(spelling.trim());
      if (word.isEmpty) continue;
      final old = _byWord[word];
      if (old == null || level.index > old.index) _byWord[word] = level;
      (_cardsOf[word] ??= <Card>[]).add(card);
      _creditInside(spelling, card);
    }
  }

  /// Credits each word [spelling] is written with (see [tokensOf]) as in the
  /// decks, at New unless a card that is the word gives it a level. [card],
  /// when given, is listed under each word it contains.
  void _creditInside(String spelling, Card? card) {
    final tokens = tokensOf(spelling);
    final whole = nfc(spelling.trim().toLowerCase());
    final fit = tokens.length < 4 && !(card?.rearranges ?? false)
        ? CardFit.phrase
        : CardFit.sentence;
    for (final token in tokens) {
      if (token == whole && card != null) continue;
      _byWord.putIfAbsent(token, () => MasteryLevel.fresh);
      if (card == null) continue;
      final list = _inside[token] ??= <({Card card, CardFit fit})>[];
      if (!list.any(
        (e) => e.card.id == card.id && e.card.deckId == card.deckId,
      )) {
        list.add((card: card, fit: fit));
      }
    }
  }

  /// The words [spelling] is written with: split on white space, punctuation
  /// and symbols (apostrophes and hyphens included, in any script), NFC and
  /// lower case, none empty. A spelling written without spaces is one token.
  static List<String> tokensOf(String spelling) => <String>[
    for (final part in nfc(spelling).split(_separators))
      if (part.isNotEmpty) nfc(part.toLowerCase()),
  ];

  static final RegExp _separators = RegExp(
    r'[\s\p{P}\p{S}]+',
    unicode: true,
  );

  /// The standing of [word] (as a deck spells it), or null for a word that is
  /// in no deck, which has no pill.
  MasteryLevel? ofWord(String word) => _byWord[nfc(word.trim())];

  /// The spellings of [entry] as the standing keys them.
  Set<String> _spellingsOf(DictionaryEntry entry) => <String>{
    for (final spelling in <String>{entry.headword, ...entry.otherForms}) ...[
      nfc(spelling),
      nfc(spelling.toLowerCase()),
    ],
  };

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
    for (final word in _byWord.keys) {
      // Hand the thread back now and then: a language's decks hold
      // thousands of words, and the lookups of cached shards never wait.
      if (++looked % 200 == 0) await Future<void>.delayed(Duration.zero);
      var numbers = await reader.headwordNumbers(word);
      if (numbers.isEmpty) {
        final lower = nfc(word.toLowerCase());
        if (lower != word) numbers = await reader.headwordNumbers(lower);
      }
      for (final n in numbers) {
        (candidates[n] ??= <String>[]).add(word);
      }
    }
    final numbers = candidates.keys.toList()..sort();
    final mapped = <int, List<String>>{};
    for (final n in numbers) {
      final entry = await reader.entry(n);
      final spellings = <String>{
        nfc(entry.headword),
        for (final other in entry.otherForms) nfc(other),
      };
      final words = <String>[
        for (final word in candidates[n]!)
          if (spellings.contains(word) ||
              spellings.contains(nfc(word.toLowerCase())))
            word,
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
