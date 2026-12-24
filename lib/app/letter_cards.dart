import '../core/models/aksharas.dart';
import '../core/models/card.dart';
import 'app_state.dart';

/// Whether [card] teaches a sign of a script and not a word: `pos: "letter"`,
/// or, in a script deck, one Han character or one letter whose card does not
/// say what it is, as the older decks' do not. A word of one letter, which a
/// script deck has to read, means something other than its sound.
///
/// Such a card is worded as a letter and shows its sign large (#2476, #2480).
bool isLetterCard(AppState state, Card card) {
  if (card.pos == 'letter') return true;
  final han = isHanCharacter(card);
  if (card.pos != null && !han) return false;
  final entry = state.deckOf(card);
  return entry != null &&
      entry.isScript &&
      !card.isSign &&
      (han ||
          aksharasOf(card.target.trim()).length == 1 &&
              (card.reading ?? card.native).trim().toLowerCase() ==
                  card.native.trim().toLowerCase());
}

final RegExp _han = RegExp(
  r'^[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\u{20000}-\u{3ffff}]$',
  unicode: true,
);

/// Whether [card] is one Han character: a kanji or a hanzi, which is called a
/// character, not a letter, and which has a meaning of its own.
bool isHanCharacter(Card card) => _han.hasMatch(card.target.trim());
