// Finding a word as a learner types it: in kanji in a Japanese course whose
// words are taught in kana (#2442), and by a reading typed the everyday way
// (#2444), without a guess at a typo beside it (#2443).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/deck.dart' show LanguageInfo;
import 'package:fluenough/features/decks/unit_search.dart';
import 'package:fluenough/l10n/app_localizations_en.dart';

const String _kana =
    '{ code: "ja", iso639_3: "jpn", name: "Japanese", script: "kana", tts: "ja-JP" }';
const String _kanji =
    '{ code: "ja", iso639_3: "jpn", name: "Japanese", script: "han", '
    'scripts: ["han", "kana"], tts: "ja-JP" }';
const String _chinese =
    '{ code: "zh", iso639_3: "cmn", name: "Mandarin Chinese", '
    'script: "han_simplified", tts: "zh-CN" }';

typedef _Word = ({
  String id,
  String target,
  String reading,
  String native,
  String? note,
});

_Word _word(
  String id,
  String target,
  String reading,
  String native, {
  String? note,
}) => (id: id, target: target, reading: reading, native: native, note: note);

/// The core `<code>-<name>` with its English layer.
Map<String, String> _deck(
  String code,
  String name,
  String language,
  List<_Word> words,
) {
  final core = StringBuffer(
    'schema: 1\nid: "$code-$name"\npart: "core"\nkind: "vocab"\n'
    'language: $language\nlicense: "CC-BY-SA-4.0"\ncards:\n',
  );
  final layer = StringBuffer(
    'schema: 1\nid: "$code-en-$name"\nkind: "layer"\ncore: "$code-$name"\n'
    'native: { code: "en", iso639_3: "eng", name: "English" }\n'
    'name: "$name"\nlicense: "CC-BY-SA-4.0"\ncards:\n',
  );
  for (final w in words) {
    core.write(
      '  - id: "${w.id}"\n    target: "${w.target}"\n'
      '    reading: "${w.reading}"\n    pos: "noun"\n',
    );
    layer.write('  "${w.id}":\n    native: "${w.native}"\n');
    if (w.note case final note?) {
      core.write('    notes:\n      - { id: "n1", kind: "note" }\n');
      layer.write('    notes:\n      "n1": "$note"\n');
    }
  }
  return <String, String>{
    'decks/$code/$code-$name.yaml': '$core',
    'decks/$code/en/$code-en-$name.yaml': '$layer',
  };
}

final Map<String, String> _files = <String, String>{
  ..._deck('ja', 'words', _kana, <_Word>[
    _word(
      'ja-0001',
      'にほん',
      'nihon',
      'Japan',
      note: 'Its language is 日本語 (nihongo).',
    ),
    _word(
      'ja-0002',
      'さようなら',
      'sayounara',
      'goodbye',
      note: 'Said when parting for some time.',
    ),
    _word(
      'ja-0003',
      'ほうそう',
      'housou',
      'broadcast',
      note: 'It is written 放送 (housou).',
    ),
    _word(
      'ja-0004',
      'あなた',
      'anata',
      'you',
      note: 'A title is often used instead, such as 先生 (sensei).',
    ),
    _word(
      'ja-0005',
      'せんせい',
      'sensei',
      'teacher',
      note: 'It is written 先生 (sensei).',
    ),
    _word(
      'ja-0006',
      'ききだす',
      'kiki dasu',
      'to find out by asking',
      note: 'It is written 聞き出す (kikidasu).',
    ),
    _word(
      'ja-0007',
      'はなびをみます。',
      'hanabi o mimasu.',
      'I watch the fireworks.',
      note: 'Fireworks are 花火 (hanabi), from 火 (hi), fire.',
    ),
  ]),
  ..._deck('ja', 'signs', _kanji, <_Word>[_word('ja-5001', '犬', 'inu', 'dog')]),
  ..._deck('zh', 'words', _chinese, <_Word>[
    _word('zh-0001', '你好', 'nǐ hǎo', 'hello'),
    _word('zh-0002', '绿', 'lǜ', 'green'),
    _word('zh-0003', '银', 'yín', 'silver'),
  ]),
};

void main() {
  final l10n = AppLocalizationsEn();
  late AppState state;

  setUpAll(() async {
    state = AppState.test(
      decks: MemoryDeckSource(_files),
      settings: SettingsNotifier(spokenLanguages: const <String>['en']),
    );
    await state.load();
  });

  tearDown(() => searchIndexEnabled = true);

  SearchOutcome search(String code, String text) => runSearch(
    state,
    l10n,
    text: text,
    languages: <LanguageInfo>[
      for (final l in state.languages)
        if (l.code == code) l,
    ],
  );
  List<String> ids(SearchOutcome found) => <String>[
    for (final hit in found.hits)
      if (hit is CardHit) hit.card.id,
  ];

  test('a Japanese course is searched in kanji and in kana', () {
    for (final (typed, id) in <(String, String)>[
      ('犬', 'ja-5001'),
      ('いぬ', ''),
      ('にほん', 'ja-0001'),
      ('日本', 'ja-0001'),
      ('放送', 'ja-0003'),
      // Not the card whose note only mentions the word.
      ('先生', 'ja-0005'),
      ('聞き出す', 'ja-0006'),
      ('花火', 'ja-0007'),
    ]) {
      final found = search('ja', typed);
      expect(found.foreign, isNull, reason: typed);
      expect(ids(found), id.isEmpty ? isEmpty : <String>[id], reason: typed);
    }
    // A script no deck of the course is in is still another course's.
    expect(search('ja', 'पानी').foreign, 'devanagari');
  });

  for (final indexed in <bool>[true, false]) {
    test('a reading is found typed the everyday way, '
        '${indexed ? 'with the index' : 'without an index'}', () {
      searchIndexEnabled = indexed;
      for (final (code, typed, id) in <(String, String, String)>[
        ('ja', 'sayonara', 'ja-0002'),
        ('zh', 'nihao', 'zh-0001'),
        ('zh', 'ni3hao3', 'zh-0001'),
        ('zh', 'ni hao', 'zh-0001'),
        // Although "silver" holds an l and a v.
        ('zh', 'lv', 'zh-0002'),
      ]) {
        final found = search(code, typed);
        expect(ids(found).first, id, reason: typed);
        expect(found.closeOnly, isFalse, reason: typed);
        expect(found.correction, isNull, reason: typed);
      }
    });

    test('a typo finds the nearest word alone, '
        '${indexed ? 'with the index' : 'without an index'}', () {
      searchIndexEnabled = indexed;
      final found = search('zh', 'sliver');
      expect(ids(found), <String>['zh-0003']);
      expect(found.closeOnly, isTrue);
      expect(found.correction?.text, 'silver');
      expect(found.hits.every((h) => h.isClose), isTrue);
    });
  }
}
