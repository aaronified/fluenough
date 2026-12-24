/// Finding a word by its reading typed the everyday way (#2444): `sayonara`
/// for sayounara, `neellu` for nīḷḷu, `ni3hao3` or `nihao` for nǐ hǎo and `lv`
/// for lǜ. Free of Flutter.
///
/// Both sides are put in loose forms and compared: long vowels made short
/// however they are written, tone numbers left off, the v that stands for ü on
/// a keyboard, and the words run together. It is looser than the search's own
/// comparison, so it is asked only when that finds no word, and counts as a
/// weaker match.
library;

import 'fuzzy.dart';

final RegExp _digits = RegExp('[0-9]+');
final RegExp _umlautV = RegExp('([ln])v');
final RegExp _gaps = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// The loose forms of [text], a reading or a word of a query already folded
/// for the search; none for text in another script. Two where it has a double
/// e or o, which is a long i or u to one language and a long e or o to
/// another.
Set<String> looseForms(String text) {
  if (!isLatinText(text)) return const <String>{};
  final short = text
      .replaceAll(_digits, '')
      .replaceAllMapped(_umlautV, (m) => '${m[1]}u')
      .replaceAll('ou', 'o')
      .replaceAll(RegExp('a{2,}'), 'a')
      .replaceAll(RegExp('i{2,}'), 'i')
      .replaceAll(RegExp('u{2,}'), 'u')
      .trim();
  if (short.isEmpty) return const <String>{};
  return <String>{
    short.replaceAll(RegExp('e{2,}'), 'e').replaceAll(RegExp('o{2,}'), 'o'),
    short.replaceAll(RegExp('e{2,}'), 'i').replaceAll(RegExp('o{2,}'), 'u'),
  };
}

/// What [readings], already folded, are found by in a loose search: their
/// loose forms, and each with its words run together.
List<String> looseReadings(Iterable<String> readings) => <String>{
  for (final reading in readings)
    for (final form in looseForms(reading)) ...<String>[
      form,
      form.replaceAll(_gaps, ''),
    ],
}.toList();

/// How well [word] is found in [readings], as [looseReadings] gives them, or
/// null. Never [MatchQuality.whole], which is for a word found as typed; a
/// word of one or two letters is found only as a whole word.
MatchQuality? matchLoose(String word, List<String> readings) {
  MatchQuality? best;
  for (final form in looseForms(word)) {
    for (final reading in readings) {
      for (final known in wordsOf(reading)) {
        if (known == form) return MatchQuality.start;
        if (form.length >= 3 && known.startsWith(form)) {
          best = MatchQuality.inside;
        }
      }
    }
  }
  return best;
}
