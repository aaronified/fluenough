/// Folding a Latin letter's diacritics away, for comparing answers and for
/// searching names. Free of Flutter, so that `lib/core` can use it
/// anywhere.
library;

import '../review/fix_text.dart' show canonicalDecomposition;

/// [input] with each Latin letter's diacritics stripped, by the table below:
/// `niño` is `nino`, `kitnā` is `kitna`. A Greek letter loses its accents
/// and breathings too: `καλημέρα` is `καλημερα`.
String foldDiacritics(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    buffer.write(foldCharacter(String.fromCharCode(rune)));
  }
  return buffer.toString();
}

/// [char], one character, with its diacritics folded away as
/// [foldDiacritics] folds them: itself when it has none, and possibly
/// empty or two letters long.
String foldCharacter(String char) =>
    _diacriticFolding[char] ?? _greekBase(char) ?? char;

/// [char] without its accents, breathings and diaeresis when it is one
/// Greek letter that carries any (APP-CORE-011), by its canonical
/// decomposition: `ώ` is `ω`, `ἄ` is `α`. Null for any other character.
/// Only Greek: an Indic vowel sign is a mark too, and another letter.
String? _greekBase(String char) {
  final runes = char.runes;
  if (runes.length != 1) return null;
  final rune = runes.first;
  final basic = rune >= 0x0370 && rune <= 0x03FF;
  final extended = rune >= 0x1F00 && rune <= 0x1FFF;
  if (!basic && !extended) return null;
  final parts = canonicalDecomposition(rune);
  if (parts == null) return null;
  return String.fromCharCodes(
    parts.where((part) => part < 0x0300 || part > 0x036F),
  );
}

/// Diacritic folding for Latin and Cyrillic-adjacent scripts, for the
/// letters ISO 15919 adds, which the Indic readings use (ADR-0025), for
/// pinyin's caron vowels, and for the transliteration letters of Egyptian
/// (ꜣ ꜥ ḫ ẖ ṯ ḏ ḳ) and of Proto-Indo-European and Sumerian (ʰ ʷ, subscripts).
/// The raised letters of Sumerian determinatives (ᵈ ᵏⁱ) are not here:
/// [RomanisedSpelling] reads them as optional.
/// The apostrophe-like letters ʾ ʿ ʼ ʻ are not here: [RomanisedSpelling.key]
/// drops everything but letters and digits, so they cost nothing to leave off.
///
/// It is an explicit table rather than an NFD decomposition, because some
/// letters fold to something else (ß, æ, ḫ) and others must not fold at
/// all. Greek, whose accented letters all fold to their base, is folded
/// by decomposition instead ([foldCharacter]). Cyrillic folds ё only: it
/// is commonly written е, while й is a letter of its own.
final Map<String, String> _diacriticFolding = _buildFolding({
  'a': 'áàâäãåāăąǎǻꜥ',
  'c': 'çćĉċč',
  'd': 'ďđḍ',
  'e': 'éèêëēĕėęěḗẽ',
  'g': 'ĝğġģǵ',
  'h': 'ĥħḥʰ',
  'i': 'íìîïĩīĭįıǐ',
  'j': 'ĵ',
  'k': 'ķḵḱ',
  'l': 'ĺļľłŀḷḻḹ',
  'm': 'ṁṃḿ',
  'n': 'ñńņňŉṇṅṉ',
  'o': 'óòôöõōŏőøǒṓ',
  'r': 'ŕŗřṛṟṝ',
  's': 'śŝşšṣ',
  't': 'ţťŧṭ',
  'u': 'úùûüũūŭůűųǔǖǘǚǜ',
  'w': 'ŵʷ',
  'y': 'ýÿŷẏ',
  'z': 'źżž',
  // Cyrillic: ё, which Russian commonly writes as е.
  'е': 'ё',
  // Subscript digits, for the sign indices of cuneiform (du₃) and the
  // laryngeals of Proto-Indo-European (h₂): typed as plain digits. The 3
  // is also Egyptian ꜣ, as ASCII Egyptology types it.
  '0': '₀',
  '1': '₁',
  '2': '₂',
  '3': '₃ꜣ',
  '4': '₄',
  '5': '₅',
  '6': '₆',
  '7': '₇',
  '8': '₈',
  '9': '₉',
  // Egyptian letters, each kept apart from the plain one it is not: a
  // folded ꜣ ꜥ ḫ ẖ ṯ ḏ ḳ would let ḫrw (voice) pass for hrw (day) and Rꜥ
  // for Rꜣ. ꜥ is typed a, ꜣ as the 3 of ASCII Egyptology, ḫ ṯ ḏ as kh th dh,
  // ẖ as ch and ḳ as q (the course writes q). ḥ still folds to h, as it does
  // for the Indic readings.
  'kh': 'ḫ',
  'ch': 'ẖ',
  'th': 'ṯ',
  'dh': 'ḏ',
  'q': 'ḳ',
  'ae': 'æ',
  'oe': 'œ',
  'ss': 'ß',
  // The nukta, which Devanagari and Bengali writers often leave off: ज for
  // ज़. After [canonical] it is always a mark of its own, so dropping it is
  // "right, but watch the nukta", not a miss.
  '':
      '\u093C\u09BC'
      // And the combining marks a letter may carry in place of a composed
      // one: macron, dot below, candrabindu, ring below, tilde, and the
      // double macron below of k͟h.
      '\u0304\u0323\u0310\u0325\u0303\u035F'
      // Acute, grave, circumflex, dot above, diaeresis, caron and macron
      // below, as a tone mark or a letter's mark may be typed apart from it.
      '\u0300\u0301\u0302\u0307\u0308\u030C\u0311\u0331'
      // The Arabic-script vowel marks (harakat: fatha, damma, kasra, their
      // tanwin, shadda, sukun) and the dagger alif, and the tatweel, which a
      // learner leaves off as native writers do.
      '\u064B\u064C\u064D\u064E\u064F\u0650\u0651\u0652\u0670\u0640'
      // The Vedic accent marks of Devanagari (the udatta, anudatta and the
      // recitation tone signs of the Vedic Extensions and Devanagari
      // Extended blocks), which a learner typing a Vedic word leaves off.
      '\u0951\u0952\u1CD0\u1CD1\u1CD2\u1CD4\u1CD5\u1CD6\u1CD7\u1CD8'
      '\u1CD9\u1CDA\u1CDB\u1CDC\u1CDD\u1CDE\u1CDF\u1CE0\u1CE1\u1CE2'
      '\u1CE3\u1CE4\u1CE5\u1CE6\u1CE7\u1CE8\u1CED\u1CF4\u1CF8\u1CF9'
      '\uA8E0\uA8E1\uA8E2\uA8E3\uA8E4\uA8E5\uA8E6\uA8E7\uA8E8\uA8E9'
      '\uA8EA\uA8EB\uA8EC\uA8ED\uA8EE\uA8EF\uA8F0\uA8F1',
});

Map<String, String> _buildFolding(Map<String, String> groups) {
  final folding = <String, String>{};
  groups.forEach((plain, accented) {
    for (final rune in accented.runes) {
      folding[String.fromCharCode(rune)] = plain;
    }
  });
  return folding;
}
