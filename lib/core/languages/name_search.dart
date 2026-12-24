import '../grading/diacritics.dart';
import '../review/fix_text.dart' show canonicalDecomposition;

/// Where a search was found in a name: where it starts and ends.
typedef NameMatch = ({int start, int end});

/// Finding a language by a name typed the everyday way (#2452). Both sides
/// are folded, so none of these has to be typed as the name is listed: capital
/// letters, accents, the joiners no ordinary keyboard types and, in the
/// Indian scripts, the nukta (फ़्रेंच, फ्रेंच), a nasal written as a letter or
/// a dot (हिन्दी, हिंदी), a short or long vowel sign, and the open vowel
/// signs of borrowed words (સ્પૅનિશ, સ્પેનિશ).
abstract final class NameSearch {
  /// Whether [query] is in one of [names]. An empty query is in none.
  static bool matches(String query, Iterable<String?> names) {
    final q = _fold(query.trim()).text;
    return q.isNotEmpty &&
        names.any((name) => name != null && _fold(name).text.contains(q));
  }

  /// Where [query] is found in [name], in [name]'s own positions, to mark
  /// it; null when it is not, or the query is empty.
  static NameMatch? find(String name, String query) {
    final q = _fold(query.trim()).text;
    if (q.isEmpty) return null;
    final folded = _fold(name);
    final at = folded.text.indexOf(q);
    if (at < 0) return null;
    return (start: folded.from[at], end: folded.to[at + q.length - 1]);
  }

  /// [text] as it is compared, for a search of something else than names (the
  /// Decks tab's).
  static String fold(String text) => _fold(text).text;

  /// [text] folded, and for each of its code units, where in [text] the
  /// characters it came from start and end.
  static ({String text, List<int> from, List<int> to}) _fold(String text) {
    final out = StringBuffer();
    final from = <int>[];
    final to = <int>[];
    void add(String folded, int start, int end) {
      for (var k = 0; k < folded.length; k++) {
        from.add(start);
        to.add(end);
      }
      out.write(folded);
    }

    final runes = <int>[];
    final starts = <int>[];
    var at = 0;
    for (final rune in text.runes) {
      final length = rune > 0xFFFF ? 2 : 1;
      if (!_isDropped(rune)) {
        runes.add(rune);
        starts.add(at);
      }
      at += length;
    }
    for (var i = 0; i < runes.length; i++) {
      final rune = runes[i];
      final start = starts[i];
      final end = start + (rune > 0xFFFF ? 2 : 1);
      if (!_isIndic(rune)) {
        add(foldCharacter(String.fromCharCode(rune).toLowerCase()), start, end);
      } else if (_isNasalBeforeConsonant(runes, i)) {
        add(String.fromCharCode(_block(rune) + _dot), start, starts[i + 1] + 1);
        i++;
      } else {
        for (final part in canonicalDecomposition(rune) ?? <int>[rune]) {
          final sign = part == _tippi
              ? _block(part) + _dot
              : _block(part) + (_sameSign[part % 0x80] ?? part % 0x80);
          if (sign % 0x80 == _nukta || sign % 0x80 == _lengthMark) continue;
          add(String.fromCharCode(sign), start, end);
        }
      }
    }
    return (text: out.toString(), from: from, to: to);
  }

  /// A joiner or another character of no width, or an accent typed on its own.
  static bool _isDropped(int rune) =>
      (rune >= 0x200B && rune <= 0x200D) ||
      rune == 0x2060 ||
      rune == 0xFEFF ||
      (rune >= 0x0300 && rune <= 0x036F);

  // The Indian scripts, Devanagari to Malayalam, are laid out alike: a sign is
  // at the same place in each one's block of 128.
  static bool _isIndic(int rune) => rune >= 0x0900 && rune < 0x0D80;
  static int _block(int rune) => rune - rune % 0x80;

  static const int _dot = 0x02;
  static const int _nukta = 0x3C;
  static const int _virama = 0x4D;

  /// Gurmukhi's own dot; the same place in other blocks is another letter.
  static const int _tippi = 0x0A70;

  /// What makes a Kannada vowel sign long, once taken apart.
  static const int _lengthMark = 0x55;

  static const Set<int> _nasals = <int>{0x19, 0x1E, 0x23, 0x28, 0x2E};

  /// Whether the letter at [i] is a nasal joined to the consonant after it (or
  /// to one still to be typed), which may as well be written as a dot. Not in
  /// Tamil, which has no such dot.
  static bool _isNasalBeforeConsonant(List<int> runes, int i) {
    final rune = runes[i];
    final block = _block(rune);
    if (block == 0x0B80 ||
        !_nasals.contains(rune % 0x80) ||
        i + 1 >= runes.length ||
        runes[i + 1] != block + _virama) {
      return false;
    }
    if (i + 2 >= runes.length) return true;
    final next = runes[i + 2];
    return _block(next) == block &&
        ((next % 0x80 >= 0x15 && next % 0x80 <= 0x39) ||
            (next % 0x80 >= 0x58 && next % 0x80 <= 0x5F));
  }

  /// Signs and vowels read as another: by their places in a block.
  static const Map<int, int> _sameSign = <int, int>{
    0x01: _dot, // candrabindu
    0x40: 0x3F, // ī, i
    0x42: 0x41, // ū, u
    0x45: 0x47, 0x46: 0x47, // the open and short e
    0x49: 0x4B, 0x4A: 0x4B, // the open and short o
    0x08: 0x07,
    0x0A: 0x09,
    0x0D: 0x0F, 0x0E: 0x0F,
    0x11: 0x13, 0x12: 0x13,
  };
}
