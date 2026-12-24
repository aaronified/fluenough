/// The words of a meaning, for comparing two: in small letters, without
/// punctuation, and with English contractions written out.
List<String> _words(String meaning) {
  var text = meaning.toLowerCase().replaceAll('\u2019', "'");
  for (final (short, long) in const <(String, String)>[
    ("can't", 'can not'),
    ('cannot', 'can not'),
    ("won't", 'will not'),
    ("let's", 'let us'),
    ("n't", ' not'),
    ("'m", ' am'),
    ("'re", ' are'),
    ("'ve", ' have'),
    ("'ll", ' will'),
    ("'d", ' would'),
    ("'s", ' is'),
  ]) {
    text = text.replaceAll(short, long);
  }
  return text
      .split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true))
      .where((word) => word.isNotEmpty)
      .toList();
}

bool _contains(List<String> whole, List<String> part) {
  for (var at = 0; at + part.length <= whole.length; at++) {
    var same = true;
    for (var i = 0; same && i < part.length; i++) {
      same = whole[at + i] == part[i];
    }
    if (same) return true;
  }
  return false;
}

/// The [others] that say something [native], the meaning on the card, does
/// not (#2481). The alternatives also hold what is accepted when typing, such
/// as "I do not understand" for "I don't understand": one already in the
/// meaning, or in an earlier alternative, is left out, whatever its case, its
/// punctuation and its contractions. The full stop or question mark that ends
/// one is dropped, as they are listed inside a sentence.
List<String> otherMeanings(String native, Iterable<String> others) {
  final said = <List<String>>[_words(native)];
  final out = <String>[];
  for (final other in others) {
    final words = _words(other);
    if (words.isEmpty || said.any((whole) => _contains(whole, words))) {
      continue;
    }
    said.add(words);
    out.add(
      other.trim().replaceFirst(RegExp(r'[.!?\u2026\u0964\u3002]+$'), ''),
    );
  }
  return out;
}
