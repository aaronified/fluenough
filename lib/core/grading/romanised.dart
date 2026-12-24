import '../models/romanisation.dart';
import '../review/fix_text.dart' show canonicalDecomposition;
import 'answer_grader.dart';
import 'diacritics.dart' show foldCharacter;

/// What a right answer in Latin letters left out (#2393): the length of a
/// vowel, or the tone.
enum MarksOff { length, tone }

/// Romanised answers (#47): what a learner types in Latin letters, compared
/// with a card's reading in its language's scheme.
///
/// Both sides are first spelled one way, by [key]: lowercase, accents
/// stripped, letters and digits only, and each spelling the romanisation file
/// lists for a sound written as the decks write it. So `kitnaa`, `Kitnā` and
/// `kitna` are one answer, as `kem chho` and `kemchho` are.
///
/// A macron and a doubled vowel are one spelling of a long vowel (#2394), and
/// a tone may be typed as its number after the syllable. [grade] forgives a
/// length or a tone left out; [marksOff] says that one was.
class RomanisedSpelling {
  RomanisedSpelling(Romanisation? romanisation, {String? language})
    : _language = language ?? romanisation?.language,
      _canonical = <String, String>{
        for (final group in romanisation?.equivalents ?? const <List<String>>[])
          for (final spelling in group) spelling: group.first,
      },
      _typed = <(String, String)>[...?romanisation?.typed]
        ..sort((a, b) => b.$1.length.compareTo(a.$1.length)) {
    _spellings = _canonical.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
  }

  final String? _language;

  /// Whether the marks over the vowels are tones: pinyin, and Thai's.
  bool get _tonal => _language == 'zh' || _language == 'th';

  /// How a reading's letters are typed, longest first (ADR-0025).
  final List<(String, String)> _typed;

  /// Each spelling a learner may type, and the decks' own for its sound.
  final Map<String, String> _canonical;

  /// [_canonical]'s spellings, longest first, so that `chh` is read before
  /// `ch`.
  late final List<String> _spellings;

  /// [text] spelled one way, to compare.
  ///
  /// Spellings are read from the left, the longest first, and each is
  /// written once: what it is written as is never read again.
  String key(String text) {
    final letters = foldDiacritics(text.toLowerCase())
        .replaceAll(RegExp('[^a-z0-9]'), '');
    final out = StringBuffer();
    var i = 0;
    outer:
    while (i < letters.length) {
      for (final spelling in _spellings) {
        if (letters.startsWith(spelling, i)) {
          out.write(_canonical[spelling]);
          i += spelling.length;
          continue outer;
        }
      }
      out.write(letters[i]);
      i++;
    }
    return out.toString();
  }

  /// [reading], in its standard's letters, as it is typed: `cāy` as
  /// `chāy`. Read from the left, the longest letters first, each once.
  String typedForm(String reading) {
    if (_typed.isEmpty) return reading;
    final out = StringBuffer();
    var i = 0;
    outer:
    while (i < reading.length) {
      for (final (letters, typed) in _typed) {
        if (reading.startsWith(letters, i)) {
          out.write(typed);
          i += letters.length;
          continue outer;
        }
      }
      out.write(reading[i]);
      i++;
    }
    return out.toString();
  }

  /// [reading] as a learner would type it, without the standard's marks:
  /// `cāy` as `chay`. For a hint, never for grading.
  String asTyped(String reading) => foldDiacritics(typedForm(reading));

  /// [given] against [readings], the canonical one first. Exact, a near
  /// miss to judge, or wrong, as [AnswerGrader] says of their [key]s;
  /// `matched` is the reading itself.
  GradedAnswer grade(String given, List<String> readings) {
    if (readings.isEmpty) {
      return const GradedAnswer(AnswerOutcome.wrong, matched: null);
    }
    // As the reading is written, its marks and all, in whichever way they
    // are typed: before the looser comparison below, which may name another
    // of the readings.
    for (final reading in readings) {
      if (_sameMarked(given, reading)) {
        return GradedAnswer(AnswerOutcome.exact, matched: reading);
      }
    }
    // A determinative (ᵈ, ᵏⁱ) is unspoken, so a reading is right with or
    // without it: its key leaves the raised letters out, and a second key
    // keeps them as plain letters, for an answer typed `dnanna` or
    // `{d}nanna`.
    final keys = <String>[];
    final owners = <int>[];
    for (final (i, reading) in readings.indexed) {
      final typed = typedForm(reading);
      keys.add(key(typed));
      owners.add(i);
      // An anusvara is heard as m at the end of a word, so it is typed so as
      // well as the way the file says: kālaṁ as kalam.
      if (reading.contains('ṁ')) {
        keys.add(key(typedForm(reading.replaceAll('ṁ', 'm'))));
        owners.add(i);
      }
      if (_raised.hasMatch(typed)) {
        keys.add(key(typed.replaceAllMapped(_raised, (m) => _plain[m[0]]!)));
        owners.add(i);
      }
    }
    final graded = const AnswerGrader().grade(
      key(_language == 'zh' ? given.replaceAll(_toneNumber, '') : given),
      keys.first,
      alternates: keys.sublist(1),
    );
    final matched = graded.matched;
    return matched == null
        ? graded
        : GradedAnswer(
            graded.outcome,
            matched: readings[owners[keys.indexOf(matched)]],
          );
  }

  /// What [given], a right answer by [grade], leaves out of [readings]: the
  /// tone, or a vowel's length. Null when it has the marks of one of them, or
  /// differs in some other way that is forgiven.
  MarksOff? marksOff(String given, List<String> readings) {
    if (readings.any((reading) => _sameMarked(given, reading))) return null;
    final bare = _bare(_marked(given));
    for (final reading in readings) {
      if (_bare(_readingMarked(reading)).intersection(bare).isNotEmpty) {
        return _tonal ? MarksOff.tone : MarksOff.length;
      }
    }
    return null;
  }

  /// Whether [other], another word's reading, would be taken for one of
  /// [readings] or is a single letter away from one, so that it must not be
  /// shown as an example of how to type (#2396).
  bool isNear(String other, List<String> readings) {
    final typed = key(typedForm(other));
    return grade(asTyped(other), readings).outcome != AnswerOutcome.wrong ||
        readings.any((r) => levenshtein(typed, key(typedForm(r))) <= 1);
  }

  /// [reading] with its marks, and in brackets how a keyboard without them
  /// types it: `mǎ (ma3)`, `pālu (paalu)`. The brackets are left out where it
  /// has no marks, or a word of several syllables carries its tones.
  String markedExample(String reading) {
    final shown = typedForm(reading);
    final String plain;
    if (_tonal) {
      final syllables = <String>[];
      for (final word in shown.split(' ')) {
        final (:letters, :tones) = _tonesOf(word);
        if (_language != 'zh' || _vowelRun.allMatches(letters).length != 1) {
          return shown;
        }
        syllables.add('$letters${tones.join()}');
      }
      plain = syllables.join(' ');
    } else {
      final out = StringBuffer();
      for (final rune in shown.runes) {
        final parts = canonicalDecomposition(rune)?.toList();
        final letter = foldCharacter(String.fromCharCode(rune));
        out.write(letter);
        if (parts != null && parts.contains(_macron)) out.write(letter);
      }
      plain = out.toString();
    }
    return plain == shown ? shown : '$shown ($plain)';
  }

  bool _sameMarked(String given, String reading) {
    final typed = <String>{
      ..._marked(given),
      // Typed in the standard's own letters, as the reading is: `śādī`.
      if (given.contains(_marks)) ..._marked(typedForm(given.toLowerCase())),
    };
    return typed.isNotEmpty &&
        typed.intersection(_readingMarked(reading)).isNotEmpty;
  }

  Set<String> _bare(Set<String> marked) => <String>{
    for (final text in marked)
      _tonal ? text.split('|').first : text.replaceAll(_long, ''),
  };

  Set<String> _readingMarked(String reading) => <String>{
    ..._marked(typedForm(reading), written: true),
    if (reading.contains('ṁ'))
      ..._marked(typedForm(reading.replaceAll('ṁ', 'm')), written: true),
  };

  /// [text]'s letters and, in the order they come, its tones.
  ({String letters, List<int> tones}) _tonesOf(String text) {
    final letters = StringBuffer();
    final tones = <int>[];
    for (final rune in text.toLowerCase().runes) {
      final parts = canonicalDecomposition(rune) ?? <int>[rune];
      for (final part in parts) {
        final tone = _tones[part];
        if (tone != null) {
          tones.add(tone);
          continue;
        }
        letters.write(foldCharacter(String.fromCharCode(part)));
      }
    }
    return (letters: letters.toString(), tones: tones);
  }

  /// [text] spelled one way with its marks kept: every way it can be read,
  /// since `ee` is a long i in one course and a long e in another. For a
  /// [written] reading a doubled vowel is only that vowel, long. Empty for a
  /// text with no letters.
  Set<String> _marked(String text, {bool written = false}) {
    if (_tonal) {
      final (:letters, :tones) = _tonesOf(text);
      var bare = letters.replaceAll(_notLetters, '');
      final all = <int>[...tones];
      if (_language == 'zh' && !written) {
        // Numbers in place of the marks; 5 and 0 are the neutral tone.
        for (final digit in RegExp('[0-5]').allMatches(bare)) {
          final tone = int.parse(digit[0]!);
          if (tone >= 1 && tone <= 4) all.add(tone);
        }
        bare = bare.replaceAll(RegExp('[0-5]'), '');
      }
      return bare.isEmpty ? <String>{} : <String>{'$bare|${all.join()}'};
    }
    final spelled = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      final parts = canonicalDecomposition(rune)?.toList();
      if (rune == _macron) {
        spelled.write(_long);
        continue;
      }
      spelled.write(
        foldCharacter(String.fromCharCode(rune)).replaceAll(_notLetters, ''),
      );
      if (parts != null &&
          parts.contains(_macron) &&
          _vowels.contains(String.fromCharCode(parts.first))) {
        spelled.write(_long);
      }
    }
    final letters = spelled.toString();
    if (letters.isEmpty) return <String>{};
    var ways = <String>{''};
    void add(Set<String> next) {
      ways = <String>{
        for (final way in ways)
          for (final one in next) '$way$one',
      };
      // Never more readings of one answer than this: a long sentence full of
      // doubled vowels is compared the looser way instead.
      if (ways.length > 256) ways = ways.take(256).toSet();
    }

    var i = 0;
    while (i < letters.length) {
      final one = letters[i];
      final next = i + 1 < letters.length ? letters[i + 1] : '';
      if (_vowels.contains(one)) {
        if (next == one) {
          final other = written ? null : _canonical['$one$one'];
          add(<String>{'$one$_long', if (other != null) '$other$_long'});
          i += 2;
          continue;
        }
        // Japanese writes its long o and e as ou and ei.
        if (_language == 'ja' &&
            (one == 'o' && next == 'u' || one == 'e' && next == 'i')) {
          add(<String>{'$one$next', '$one$_long'});
          i += 2;
          continue;
        }
      }
      final spelling = _spellings
          .where((s) => letters.startsWith(s, i))
          .firstOrNull;
      if (spelling == null) {
        add(<String>{one});
        i++;
        continue;
      }
      final canonical = _canonical[spelling]!;
      add(<String>{
        canonical,
        // Another spelling of a vowel, such as `ae` for e, may be the long.
        if (!written && _vowels.contains(canonical) && spelling != canonical)
          '$canonical$_long',
      });
      i += spelling.length;
    }
    return ways;
  }

  static final RegExp _marks = RegExp('[^\\x00-\\x7F]');
  static final RegExp _vowelRun = RegExp('[aeiou]+');
  static final RegExp _notLetters = RegExp('[^a-z0-9]');
}

/// A pinyin tone typed as its number, after its syllable.
final RegExp _toneNumber = RegExp('(?<=[A-Za-züÜ])[0-5]');

/// The marks a vowel's length or tone is written with, as combining marks.
const int _macron = 0x0304;
const Map<int, int> _tones = <int, int>{
  _macron: 1,
  0x0301: 2, // acute
  0x030C: 3, // caron
  0x0300: 4, // grave
  0x0302: 5, // circumflex, Thai's falling tone
};

const String _vowels = 'aeiou';

/// Stands for "the vowel before is long" while spellings are compared.
const String _long = ':';

/// The raised letters of Sumerian determinatives, and the plain letters they
/// are typed as.
const Map<String, String> _plain = <String, String>{
  'ᵈ': 'd',
  'ᵏ': 'k',
  'ˢ': 's',
  'ⁱ': 'i',
  'ᵍ': 'g',
  'ᵐ': 'm',
  'ᵘ': 'u',
  'ʳ': 'r',
  'ᵗ': 't',
  'ᵉ': 'e',
  'ⁿ': 'n',
};

final RegExp _raised = RegExp('[${_plain.keys.join()}]');
