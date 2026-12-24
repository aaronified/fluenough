/// Where a kana stands in the chart Japanese is learnt from, and its reading.
typedef KanaPlace = ({String row, int vowel, String reading});

const List<(String row, String kana, List<String> readings)> _rows =
    <(String, String, List<String>)>[
      ('', 'あいうえお', <String>['a', 'i', 'u', 'e', 'o']),
      ('k', 'かきくけこ', <String>['ka', 'ki', 'ku', 'ke', 'ko']),
      ('s', 'さしすせそ', <String>['sa', 'shi', 'su', 'se', 'so']),
      ('t', 'たちつてと', <String>['ta', 'chi', 'tsu', 'te', 'to']),
      ('n', 'なにぬねの', <String>['na', 'ni', 'nu', 'ne', 'no']),
      ('h', 'はひふへほ', <String>['ha', 'hi', 'fu', 'he', 'ho']),
      ('m', 'まみむめも', <String>['ma', 'mi', 'mu', 'me', 'mo']),
      ('y', 'や ゆ よ', <String>['ya', '', 'yu', '', 'yo']),
      ('r', 'らりるれろ', <String>['ra', 'ri', 'ru', 're', 'ro']),
      ('w', 'わゐ ゑを', <String>['wa', 'wi', '', 'we', 'o']),
      ('nn', 'ん', <String>['n']),
      ('g', 'がぎぐげご', <String>['ga', 'gi', 'gu', 'ge', 'go']),
      ('z', 'ざじずぜぞ', <String>['za', 'ji', 'zu', 'ze', 'zo']),
      ('d', 'だぢづでど', <String>['da', 'ji', 'zu', 'de', 'do']),
      ('b', 'ばびぶべぼ', <String>['ba', 'bi', 'bu', 'be', 'bo']),
      ('p', 'ぱぴぷぺぽ', <String>['pa', 'pi', 'pu', 'pe', 'po']),
    ];

final Map<String, KanaPlace> _places = <String, KanaPlace>{
  for (final (row, kana, readings) in _rows)
    for (final (vowel, sign) in kana.split('').indexed)
      if (sign != ' ') ...<String, KanaPlace>{
        sign: (row: row, vowel: vowel, reading: readings[vowel]),
        // A katakana stands 96 places after its hiragana.
        String.fromCharCode(sign.codeUnitAt(0) + 0x60): (
          row: row,
          vowel: vowel,
          reading: readings[vowel],
        ),
      },
};

/// [signs] laid out by vowel (#2477): a list of rows of five, a i u e o, each
/// holding the place of a sign in [signs], or null where the sound has none.
/// Null when they are not all plain kana, which the chart has no place for.
List<List<int?>>? kanaChart(List<String> signs) {
  if (signs.isEmpty) return null;
  final rows = <String, List<int?>>{};
  for (final (i, sign) in signs.indexed) {
    final place = _places[sign];
    if (place == null) return null;
    final row = rows.putIfAbsent(place.row, () => List<int?>.filled(5, null));
    // Two signs for one place, such as both scripts at once: no one chart.
    if (row[place.vowel] != null) return null;
    row[place.vowel] = i;
  }
  return rows.values.toList();
}

/// The reading of one plain kana, in Hepburn letters; null for anything else.
String? kanaReading(String sign) => _places[sign]?.reading;
