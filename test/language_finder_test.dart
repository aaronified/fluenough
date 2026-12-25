// Finding a language to add (wiki/Plan-Language-Selection.md, slice 5): what
// each filter keeps, what each order puts first, what a search finds, and
// that the list places every language of `assets/languages.yaml`.

import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_finder.dart';
import 'package:fluenough/ui/language_name.dart';

import 'support/picker.dart';

FinderEntry entry(
  String code, {
  String? name,
  String family = 'romance',
  String region = 'europe',
  List<String> scripts = const <String>['latin'],
  bool ancient = false,
  bool popular = false,
  Set<String>? explained,
  int ready = 0,
  bool onPhone = false,
}) => FinderEntry(
  language: SpokenLanguage(
    code: code,
    iso639_3: 'xxx',
    name: name ?? code,
    ownName: name ?? code,
    scripts: scripts,
    family: family,
    region: region,
    ancient: ancient,
    popular: popular,
  ),
  shownName: name ?? code,
  explainedIn: explained,
  ready: ready,
  onPhone: onPhone,
);

final List<FinderEntry> entries = <FinderEntry>[
  entry(
    'te',
    name: 'Telugu',
    family: 'dravidian',
    region: 'south_asia',
    scripts: <String>['telugu'],
    popular: true,
    explained: <String>{'en', 'hi'},
    ready: 3,
    onPhone: true,
  ),
  entry(
    'fr',
    name: 'French',
    popular: true,
    explained: <String>{'en'},
    ready: 1,
  ),
  entry(
    'kn',
    name: 'Kannada',
    family: 'dravidian',
    region: 'south_asia',
    scripts: <String>['kannada'],
    popular: true,
    explained: <String>{'hi'},
    ready: 2,
  ),
  entry('la', name: 'Latin', family: 'italic', ancient: true),
  entry('ase', name: 'Sign', family: 'sign', region: 'americas'),
  entry('eo', name: 'Esperanto', family: 'constructed', region: 'none'),
  entry(
    'ipa',
    name: 'IPA',
    family: 'constructed',
    region: 'none',
    scripts: <String>['ipa'],
    explained: <String>{'en'},
  ),
];

const FinderReader reader = FinderReader(
  reads: _readsEnglish,
  readScripts: <String>{'latin'},
  knownFamilies: <String>{'dravidian'},
  usual: 'hi',
);

bool _readsEnglish(String code) => code == 'en';

List<String> codes(FinderFilters filters, [FinderReader by = reader]) =>
    <String>[for (final e in finderResults(entries, filters, by)) e.code];

Set<String> kept(FinderFilters filters) => codes(filters).toSet();

void main() {
  group('a filter keeps', () {
    test('every language with no filter on', () {
      expect(codes(const FinderFilters()), hasLength(entries.length));
    });

    test('"A language I read": the courses explained in one', () {
      expect(kept(const FinderFilters(explained: explainedInMine)), <String>{
        'te',
        'fr',
        'ipa',
      });
    });

    test('one explaining language: the courses explained in it', () {
      expect(kept(const FinderFilters(explained: 'hi')), <String>{'te', 'kn'});
    });

    test('"Ready up to": the courses written that far', () {
      expect(kept(const FinderFilters(ready: 1)), <String>{'te', 'fr', 'kn'});
      expect(kept(const FinderFilters(ready: 2)), <String>{'te', 'kn'});
      expect(kept(const FinderFilters(ready: 3)), <String>{'te'});
    });

    test('"Script": one the learner reads, or one new to them', () {
      expect(kept(const FinderFilters(script: ScriptFilter.unread)), <String>{
        'te',
        'kn',
        'ipa',
      });
      expect(kept(const FinderFilters(script: ScriptFilter.read)), <String>{
        'fr',
        'la',
        'ase',
        'eo',
      });
    });

    test('"Where it is from": a region, or close to a family known', () {
      expect(kept(const FinderFilters(region: 'south_asia')), <String>{
        'te',
        'kn',
      });
      expect(kept(const FinderFilters(region: 'none')), <String>{'eo', 'ipa'});
      expect(kept(const FinderFilters(region: nearRegion)), <String>{
        'te',
        'kn',
      });
    });

    test('"Kind": spoken, sign, ancient, invented, or a script', () {
      Set<String> of(LanguageKind kind) => kept(FinderFilters(kind: kind));
      expect(of(LanguageKind.spoken), <String>{'te', 'fr', 'kn'});
      expect(of(LanguageKind.sign), <String>{'ase'});
      expect(of(LanguageKind.ancient), <String>{'la'});
      expect(of(LanguageKind.invented), <String>{'eo'});
      expect(of(LanguageKind.scripts), <String>{'ipa'});
    });

    test('"Already on this phone"', () {
      expect(kept(const FinderFilters(onPhone: true)), <String>{'te'});
    });
  });

  group('an order', () {
    test('"Popular first": courses, then those in the usual language, then '
        'the popular ones in the list\'s order', () {
      expect(codes(const FinderFilters()), <String>[
        'te',
        'kn',
        'fr',
        'ipa',
        'la',
        'ase',
        'eo',
      ]);
    });

    test('"Closest to mine": the known families first', () {
      expect(
        codes(const FinderFilters(order: FinderOrder.near)).take(3),
        <String>['te', 'kn', 'fr'],
      );
    });

    test('"A to Z": by the name shown', () {
      expect(codes(const FinderFilters(order: FinderOrder.az)), <String>[
        'eo',
        'fr',
        'ipa',
        'kn',
        'la',
        'ase',
        'te',
      ]);
    });
  });

  test('the list opens on "A language I read" where the learner reads one '
      'that explains a course, else with no filter', () {
    expect(initialFilters(entries, reader).explained, explainedInMine);
    const none = FinderReader(reads: _readsNothing);
    expect(initialFilters(entries, none).explained, explainedInAny);
  });

  test('a filter that is on is listed, and taken off by itself', () {
    const on = FinderFilters(
      explained: explainedInMine,
      ready: 1,
      order: FinderOrder.az,
      kind: LanguageKind.sign,
    );
    expect(on.active, <FinderFilter>[
      FinderFilter.explained,
      FinderFilter.ready,
      FinderFilter.kind,
    ]);
    final off = on.without(FinderFilter.kind);
    expect(off.kind, isNull);
    expect(off.ready, 1);
    expect(off.order, FinderOrder.az);
  });

  test('what "A language I read" hides is the courses it alone leaves out', () {
    // Kannada is explained only in Hindi; a language with no course counts
    // for nothing.
    expect(
      finderHiddenCount(
        entries,
        const FinderFilters(explained: explainedInMine),
        reader,
      ),
      1,
    );
    // One another filter leaves out too is not counted.
    expect(
      finderHiddenCount(
        entries,
        const FinderFilters(explained: explainedInMine, ready: 3),
        reader,
      ),
      0,
    );
    expect(finderHiddenCount(entries, const FinderFilters(), reader), 0);
  });

  group('a search', () {
    final all = <FinderEntry>[
      for (final language in pickerSpokenList)
        FinderEntry(
          language: language,
          shownName: language.name,
          names: languageNamesEverywhere(language.code, language.name),
        ),
    ];
    List<String> found(String query) => <String>[
      for (final e in finderSearch(all, query)) e.code,
    ];

    test('finds a language by its English, Hindi, Bengali or own-script '
        'name', () {
      final telugu = pickerSpokenList.singleWhere((l) => l.code == 'te');
      final names = languageNamesEverywhere('te', telugu.name).toSet();
      for (final query in <String>{'Telugu', telugu.ownName, ...names}) {
        expect(found(query), contains('te'), reason: query);
      }
    });

    test('finds it by another spelling', () {
      expect(found('Urdu').first, 'hi');
      expect(found('tamizh'), contains('ta'));
      expect(found('Castellano'), contains('es'));
      expect(found('Bangla'), contains('bn'));
    });

    test('finds a language with no course, whatever the filters say, names '
        'that start with it first', () {
      expect(found('lat').first, 'la');
      expect(found('qqqq'), isEmpty);
    });
  });

  test('every language of the list says where it is from, in a region the '
      'filter has', () {
    for (final language in pickerSpokenList) {
      expect(languageRegions, contains(language.region), reason: language.code);
    }
    final ancient = <String>{
      for (final language in pickerSpokenList)
        if (language.ancient) language.code,
    };
    expect(ancient, containsAll(<String>['sa', 'la', 'sux', 'grc']));
    expect(ancient, isNot(contains('te')));
  });
}

bool _readsNothing(String code) => false;
