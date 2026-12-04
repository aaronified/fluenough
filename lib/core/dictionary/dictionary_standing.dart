import '../models/card.dart';
import '../progress/recent_answers.dart';
import '../progress/unlocks.dart';
import '../review/fix_text.dart' show nfc;
import 'dictionary_entry.dart';
import 'pack_reader.dart';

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
class DictionaryStanding {
  /// The standing of the words of [cards] (one language's), from [answers].
  DictionaryStanding(Iterable<Card> cards, RecentAnswers answers) {
    final all = cards.toList();
    final byId = <String, Card>{for (final c in all) c.id: c};
    for (final card in all) {
      final level = answers.of(card.id).level;
      _credit(card, level);
      final base = Unlocks.baseOf(card);
      final baseCard = base == card.id ? null : byId[base];
      if (baseCard != null) _credit(baseCard, level);
    }
  }

  final Map<String, MasteryLevel> _byWord = <String, MasteryLevel>{};
  final Map<String, List<Card>> _cardsOf = <String, List<Card>>{};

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
    }
  }

  /// The standing of [word] (as a deck spells it), or null for a word that is
  /// in no deck, which has no pill.
  MasteryLevel? ofWord(String word) => _byWord[nfc(word.trim())];

  /// The cards of the decks that spell [entry]'s headword, or its other-script
  /// headword: where a deck's notes and examples for the word come from.
  List<Card> cardsOf(DictionaryEntry entry) => <Card>{
    for (final spelling in <String>{entry.headword, ...entry.otherForms})
      ...?_cardsOf[nfc(spelling)],
  }.toList();

  /// The standing of [entry]: the best of its spellings', or null when it is
  /// in no deck.
  MasteryLevel? ofEntry(DictionaryEntry entry) {
    MasteryLevel? best;
    for (final spelling in <String>{entry.headword, ...entry.otherForms}) {
      final level = _byWord[nfc(spelling)];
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
