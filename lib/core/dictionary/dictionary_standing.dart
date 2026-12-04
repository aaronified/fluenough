import '../models/card.dart';
import '../progress/recent_answers.dart';
import '../progress/unlocks.dart';
import '../review/fix_text.dart' show nfc;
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

  void _credit(Card card, MasteryLevel level) {
    for (final spelling in <String>[
      card.target,
      ...card.targetScripts.values,
    ]) {
      final word = nfc(spelling.trim());
      if (word.isEmpty) continue;
      final old = _byWord[word];
      if (old == null || level.index > old.index) _byWord[word] = level;
    }
  }

  /// The standing of [word] (as a deck spells it), or null for a word that is
  /// in no deck, which has no pill.
  MasteryLevel? ofWord(String word) => _byWord[nfc(word.trim())];

  /// How many distinct spellings the decks hold.
  int get wordCount => _byWord.length;

  /// The entries of [reader]'s pack that are in a deck, by entry number, with
  /// the best standing of the deck words they are the headword of (or whose
  /// other-script headword they are). One index lookup per deck word, and the
  /// entry shards are read once each, in order, to check the spelling:
  /// opening the Words tab never reads the whole pack for it.
  Future<Map<int, MasteryLevel>> join(DictionaryPackReader reader) async {
    final candidates = <int, List<String>>{};
    for (final word in _byWord.keys) {
      for (final n in await reader.headwordNumbers(word)) {
        (candidates[n] ??= <String>[]).add(word);
      }
    }
    final numbers = candidates.keys.toList()..sort();
    final joined = <int, MasteryLevel>{};
    for (final n in numbers) {
      final entry = await reader.entry(n);
      final spellings = <String>{
        nfc(entry.headword),
        for (final other in entry.otherForms) nfc(other),
      };
      MasteryLevel? best;
      for (final word in candidates[n]!) {
        if (!spellings.contains(word)) continue;
        final level = _byWord[word]!;
        if (best == null || level.index > best.index) best = level;
      }
      if (best != null) joined[n] = best;
    }
    return joined;
  }
}
