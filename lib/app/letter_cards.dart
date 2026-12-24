import '../core/grading/diacritics.dart';
import '../core/models/aksharas.dart';
import '../core/models/card.dart';
import 'app_state.dart';

/// Whether [card] teaches a sign of a script and not a word: `pos: "letter"`,
/// or, in a script deck, one Han character or one letter whose card does not
/// say what it is, as the older decks' do not. Such a letter's meaning is its
/// sound, alone or with a description after a comma ("ga, between the 'g' of
/// 'go'..."). A word of one letter, which a script deck has to read, means
/// something other than its sound.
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
          aksharasOf(card.target.trim()).length == 1 && _meansItsSound(card));
}

/// Whether [card]'s meaning is its reading, or starts with it and a comma.
/// Accents are folded: a reading of `te` is the sound of "té, the acute".
bool _meansItsSound(Card card) {
  String plain(String text) => foldDiacritics(text.trim().toLowerCase());
  final sound = plain(card.reading ?? card.native);
  final meaning = plain(card.native);
  return meaning == sound || meaning.startsWith('$sound,');
}

final RegExp _han = RegExp(
  r'^[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\u{20000}-\u{3ffff}]$',
  unicode: true,
);

/// Whether [card] is one Han character: a kanji or a hanzi, which is called a
/// character, not a letter, and which has a meaning of its own.
bool isHanCharacter(Card card) => _han.hasMatch(card.target.trim());
