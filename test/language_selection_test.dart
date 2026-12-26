// Add a language (the approved mockup `language-selection.html`, in git history):
// the finder's search, its filter chips and sheet, what "A language I read"
// hides, its rows and their verification flag; the list file; the
// verification row of the details dialog and the Languages page. What a
// learner sees, at 1.4x text in light and dark.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/course_path.dart' show Milestone;
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/decks/language_catalog.dart';
import 'package:fluenough/core/placement/declaration_options.dart' show builtA1;
import 'package:fluenough/features/languages/language_pick_list.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/features/languages/verification_mark.dart';
import 'package:fluenough/l10n/app_localizations.dart';

import 'support/harness.dart';
import 'support/picker.dart';

SpokenLanguage lang(
  String code,
  String name, {
  String own = '',
  bool popular = false,
  NativeVerification verification = NativeVerification.none,
  List<String> aliases = const <String>[],
  String family = 'romance',
}) => SpokenLanguage(
  code: code,
  iso639_3: 'xxx',
  name: name,
  ownName: own.isEmpty ? name : own,
  scripts: const <String>['latin'],
  family: family,
  region: 'europe',
  popular: popular,
  verification: verification,
  aliases: aliases,
);

B1Unit written(Milestone m) => B1Unit(words: 10, milestone: m, has: 10);

B1Unit planned(Milestone m) => B1Unit(planned: true, words: 10, milestone: m);

/// A course whose path is [units], taught from [native].
CatalogLanguage course(
  String code,
  String name,
  List<B1Unit> units, {
  String native = 'en',
}) => CatalogLanguage(
  code: code,
  name: name,
  natives: <CatalogNative>[
    (code: native, name: native, progress: B1Progress.of(units)),
  ],
);

/// File order, as `assets/languages.yaml` has it, which "Popular first"
/// keeps among the popular ones. Zulu has A1 to B1 written, Alpha A1 and A2,
/// Delta A1, Bravo a part of A1, Foxtrot nothing but first words; Charlie has
/// a course too. Echo, Golf and IPA have none here (Coming soon). English is
/// never listed: it only names what explains the courses.
final List<SpokenLanguage> sample = <SpokenLanguage>[
  lang('zz', 'Zulu', popular: true, verification: NativeVerification.full),
  lang('aa', 'Alpha', popular: true),
  lang('dd', 'Delta', popular: true, aliases: <String>['Dalmatian']),
  lang('bb', 'Bravo', popular: true, verification: NativeVerification.some),
  lang('ff', 'Foxtrot', popular: true),
  lang('cc', 'Charlie', verification: NativeVerification.full),
  lang('ee', 'Echo'),
  lang('gg', 'Golf', own: 'Gölf'),
  lang('ipa', 'IPA', family: 'constructed'),
  lang('en', 'English', family: 'germanic'),
];

final Map<String, CatalogLanguage> sampleCourses = <String, CatalogLanguage>{
  'zz': course('zz', 'Zulu', <B1Unit>[
    written(Milestone.a1),
    written(Milestone.a2),
    written(Milestone.b1),
  ]),
  'aa': course('aa', 'Alpha', <B1Unit>[
    written(Milestone.a1),
    written(Milestone.a2),
    planned(Milestone.b1),
  ]),
  'dd': course('dd', 'Delta', <B1Unit>[
    written(Milestone.a1),
    planned(Milestone.a2),
    planned(Milestone.b1),
  ]),
  'bb': course('bb', 'Bravo', <B1Unit>[
    // Some words written, A1 itself not yet: a beginner course.
    const B1Unit(words: 10, has: 10),
    planned(Milestone.a1),
    planned(Milestone.a2),
  ]),
  'ff': course('ff', 'Foxtrot', const <B1Unit>[]),
  'cc': course('cc', 'Charlie', const <B1Unit>[]),
};

List<LanguageView> sampleViews([List<SpokenLanguage>? list]) => <LanguageView>[
  for (final l in list ?? sample) LanguageView(l, sampleCourses[l.code]),
];

AppLocalizations l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

/// The picker list on a 360 dp phone at 1.4x text, tall enough to build the
/// whole lazy list, with [added] on the learner's list; [picked] gets the
/// codes of what a tap picked.
Future<void> pumpList(
  WidgetTester tester, {
  ThemeMode mode = ThemeMode.light,
  List<LanguageView>? views,
  Set<String> added = const <String>{},
  List<String>? picked,
  double height = 3000,
  String? initialQuery,
  bool opensAdded = false,
}) async {
  usePhone(tester, textScale: 1.4);
  tester.view.physicalSize = Size(360 * 3, height * 3);
  await pumpScreen(
    tester,
    Scaffold(
      body: LanguagePickList(
        views: views ?? sampleViews(),
        initialQuery: initialQuery,
        opensAdded: opensAdded,
        isAdded: (v) => added.contains(v.code),
        onPick: (v) => picked?.add(v.code),
      ),
    ),
    themeMode: mode,
  );
}

Finder key(String k) => find.byKey(ValueKey<String>(k));

double top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(key('languages-add-search'), text);
  await tester.pumpAndSettle();
}

Future<void> tapAt(WidgetTester tester, String k) async {
  await tester.ensureVisible(key(k));
  await tester.pumpAndSettle();
  await tester.tap(key(k));
  await tester.pumpAndSettle();
}

/// Opens the filters, sets [chips] and closes the sheet.
Future<void> filter(WidgetTester tester, List<String> chips) async {
  await tapAt(tester, 'finder-filters');
  for (final chip in chips) {
    await tapAt(tester, chip);
  }
  await tapAt(tester, 'finder-show');
}

/// Asserts that the rows of [codes] are listed, in that order.
void expectOrder(WidgetTester tester, List<String> codes) {
  final tops = <double>[for (final c in codes) top(tester, key('add-$c'))];
  expect(tops, orderedEquals(<double>[...tops]..sort()), reason: '$codes');
}

/// The popular languages with a course in [realViews].
const List<String> built = <String>[
  'es',
  'fr',
  'te',
  'hi',
  'bn',
  'mr',
  'kn',
  'ja',
];

/// Every language of the real list, the [built] ones with a course written to
/// B1 and the rest with none.
List<LanguageView> realViews() => <LanguageView>[
  for (final l in pickerSpokenList)
    LanguageView(
      l,
      built.contains(l.code)
          ? course(l.code, l.name, <B1Unit>[
              written(Milestone.a1),
              written(Milestone.a2),
              written(Milestone.b1),
            ])
          : null,
    ),
];

void main() {
  test('the level of a course nobody chose yet is that of the one a learner '
      'who speaks none of its natives falls back to', () {
    final built = course('zz', 'Zulu', <B1Unit>[written(Milestone.a1)]);
    expect(built.mostBuiltFor(const <String>['en']), builtA1);
    expect(built.mostBuiltFor(const <String>['ta']), builtA1);
    final two = CatalogLanguage(
      code: 'yy',
      name: 'Yankee',
      natives: <CatalogNative>[
        ...built.natives,
        (
          code: 'ta',
          name: 'Tamil',
          progress: B1Progress.of(<B1Unit>[planned(Milestone.a1)]),
        ),
      ],
    );
    expect(two.mostBuiltFor(const <String>['ta']), 0);
    expect(two.mostBuiltFor(const <String>['ta', 'en']), builtA1);
  });

  group('the language list file', () {
    test('verification is none, some or full and is none when absent', () {
      final list = parseSpokenLanguages('''
kind: languages
languages:
  - { code: "aa", iso639_3: "aaa", name: "A", own_name: "A" }
  - { code: "bb", iso639_3: "bbb", name: "B", own_name: "B", verification: "some" }
  - { code: "cc", iso639_3: "ccc", name: "C", own_name: "C", verification: "full" }
''');
      expect(list.map((l) => l.verification), <NativeVerification>[
        NativeVerification.none,
        NativeVerification.some,
        NativeVerification.full,
      ]);
    });

    test('an unknown verification or a popular that is not a boolean is '
        'refused, naming the entry', () {
      String entry(String extra) =>
          '''
kind: languages
languages:
  - { code: "aa", iso639_3: "aaa", name: "A", own_name: "A", $extra }
''';
      expect(
        () => parseSpokenLanguages(entry('verification: "most"')),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('languages[0]: verification'),
          ),
        ),
      );
      expect(
        () => parseSpokenLanguages(entry('popular: "yes"')),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('languages[0]: popular'),
          ),
        ),
      );
    });

    test('a region outside the list\'s is refused, and ancient is read', () {
      String entry(String extra) =>
          '''
kind: languages
languages:
  - { code: "aa", iso639_3: "aaa", name: "A", own_name: "A", $extra }
''';
      expect(
        () => parseSpokenLanguages(entry('region: "mars"')),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('languages[0]: region'),
          ),
        ),
      );
      final read = parseSpokenLanguages(
        entry('region: "europe", ancient: true'),
      ).single;
      expect(read.region, 'europe');
      expect(read.ancient, isTrue);
      expect(
        parseSpokenLanguages(entry('popular: true')).single.ancient,
        false,
      );
    });

    test('the popular languages are, in file order, '
        'the owner\'s eight, and no language is verified yet', () {
      final all = parseSpokenLanguages(
        File('assets/languages.yaml').readAsStringSync(),
      );
      final popular = all.where((l) => l.popular).map((l) => l.name).toList();
      expect(popular, <String>[
        'Spanish',
        'French',
        'Telugu',
        'Hindustani',
        'Bengali',
        'Marathi',
        'Kannada',
        'Japanese',
      ]);
      expect(
        all.every((l) => l.verification == NativeVerification.none),
        isTrue,
      );
    });
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    group('Add a language in ${mode.name}', () {
      testWidgets('opens with the search, Filters, "A language I read" on, '
          'how many there are and in what order, and the courses', (
        tester,
      ) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        expect(key('languages-add-search'), findsOneWidget);
        expect(key('finder-filters'), findsOneWidget);
        expect(
          find.text('${text.filterExplained}: ${text.filterMine}'),
          findsOneWidget,
        );
        expect(
          find.text('${text.finderCount(6)} · ${text.orderPopular}'),
          findsOneWidget,
        );
        // The popular ones first, in the file's order.
        expectOrder(tester, <String>['zz', 'aa', 'dd', 'bb', 'ff', 'cc']);
        expect(key('soon-ee'), findsNothing);
        expect(key('add-en'), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a row says how far its course is written and what '
          'explains it', (tester) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        for (final (code, status) in <(String, String)>[
          ('zz', text.readyB1),
          ('aa', text.readyA2),
          ('dd', text.readyA1),
          ('bb', text.languagesTileStatusBeginner),
          ('ff', text.readyFirstWords),
        ]) {
          for (final line in <String>[
            status,
            text.explainedInBorrowedLabel('English'),
          ]) {
            expect(
              find.descendant(of: key('add-$code'), matching: find.text(line)),
              findsOneWidget,
              reason: '$code, $line',
            );
          }
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('taking the chip off lists every language; one with no '
          'course says "Coming soon" and cannot be picked', (tester) async {
        final picked = <String>[];
        await pumpList(tester, mode: mode, picked: picked);
        final text = l10n(tester);
        await tapAt(tester, 'finder-chip-explained');
        expect(key('finder-chip-explained'), findsNothing);
        expect(
          find.text('${text.finderCount(9)} · ${text.orderPopular}'),
          findsOneWidget,
        );
        for (final code in <String>['ee', 'gg', 'ipa']) {
          expect(
            find.descendant(
              of: key('soon-$code'),
              matching: find.text(text.languagesComingSoon),
            ),
            findsOneWidget,
            reason: code,
          );
        }
        expect(
          find.descendant(of: key('soon-ee'), matching: find.byType(InkWell)),
          findsNothing,
        );
        expect(key('flag-ee'), findsNothing);
        await tester.tap(key('soon-ee'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(picked, isEmpty);
        expect(tester.takeException(), isNull);
      });

      testWidgets('what "A language I read" hides is counted, and "Show '
          'them" lists it', (tester) async {
        await pumpList(
          tester,
          mode: mode,
          views: <LanguageView>[
            ...sampleViews(),
            LanguageView(
              lang('hh', 'Hotel'),
              course('hh', 'Hotel', const <B1Unit>[], native: 'hi'),
            ),
          ],
        );
        final text = l10n(tester);
        expect(find.text(text.finderHidden(1)), findsOneWidget);
        expect(key('add-hh'), findsNothing);
        await tapAt(tester, 'finder-show-hidden');
        expect(key('add-hh'), findsOneWidget);
        expect(find.text(text.finderHidden(1)), findsNothing);
        expect(key('finder-chip-explained'), findsNothing);
      });

      testWidgets('a filter set in the sheet shows as a chip, which takes it '
          'off', (tester) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        await filter(tester, <String>['finder-ready-3']);
        expect(key('add-zz'), findsOneWidget);
        expect(key('add-aa'), findsNothing);
        expect(find.text('${text.filterReady}: B1'), findsOneWidget);
        await tapAt(tester, 'finder-chip-ready');
        expect(key('add-aa'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('filters that keep nothing say so, and Clear filters takes '
          'them back', (tester) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        await filter(tester, <String>['finder-kind-sign']);
        expect(find.text(text.finderNone), findsOneWidget);
        expect(find.text(text.finderWithout(6)), findsOneWidget);
        await tapAt(tester, 'finder-clear');
        expect(key('add-zz'), findsOneWidget);
        expect(key('finder-chip-kind'), findsNothing);
        expect(key('finder-chip-explained'), findsOneWidget);
      });

      testWidgets('the order is chosen in the filters', (tester) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        await filter(tester, <String>['finder-order-az']);
        expect(
          find.text('${text.finderCount(6)} · ${text.orderAz}'),
          findsOneWidget,
        );
        expectOrder(tester, <String>['aa', 'bb', 'cc', 'dd', 'ff', 'zz']);
      });

      testWidgets('a search ignores the filters; names, own names and '
          'aliases match', (tester) async {
        await pumpList(tester, mode: mode);
        final text = l10n(tester);
        // Golf has no course, which the filter on leaves out; its own name
        // matches without the accent.
        await search(tester, 'golf');
        expect(key('soon-gg'), findsOneWidget);
        expect(key('finder-filters'), findsNothing);
        expect(find.text(text.finderCount(1)), findsOneWidget);
        await search(tester, 'dalm');
        expect(key('add-dd'), findsOneWidget);
        expect(key('add-zz'), findsNothing);
        await search(tester, 'qqq');
        expect(find.text(text.finderNoName('qqq')), findsOneWidget);
        expect(find.text(text.finderTryOther), findsOneWidget);
        await search(tester, '');
        expect(key('finder-filters'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the search keeps focus while typing', (tester) async {
        await pumpList(tester, mode: mode);
        await tester.tap(key('languages-add-search'));
        await tester.pump();
        await tester.enterText(key('languages-add-search'), 'a');
        await tester.pump();
        await tester.enterText(key('languages-add-search'), 'al');
        await tester.pump();
        final field = tester.widget<EditableText>(find.byType(EditableText));
        expect(field.focusNode.hasFocus, isTrue);
        expect(find.text('al'), findsOneWidget);
      });

      testWidgets('a tap picks; an added one says Learning where it opens its '
          'page, and is ticked where chosen', (tester) async {
        final picked = <String>[];
        await pumpList(
          tester,
          mode: mode,
          added: <String>{'bb'},
          picked: picked,
          opensAdded: true,
        );
        final text = l10n(tester);
        Finder on(String code, Finder what) =>
            find.descendant(of: key('add-$code'), matching: what);
        expect(on('bb', find.text(text.languagesPillLearning)), findsOneWidget);
        expect(on('bb', find.byIcon(Icons.chevron_right)), findsOneWidget);
        expect(on('dd', find.byIcon(Icons.add)), findsOneWidget);
        await tapAt(tester, 'add-dd');
        expect(picked, <String>['dd']);
        await pumpList(tester, mode: mode, added: <String>{'bb'});
        expect(on('bb', find.byIcon(Icons.check)), findsOneWidget);
        expect(on('bb', find.text(text.languagesPillLearning)), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the flag says none, some and full by its shape; a tap '
          'shows the tooltip and picks nothing', (tester) async {
        final picked = <String>[];
        final handle = tester.ensureSemantics();
        await pumpList(tester, mode: mode, picked: picked);
        final text = l10n(tester);
        Finder glyph(String code, IconData icon) =>
            find.descendant(of: key('flag-$code'), matching: find.byIcon(icon));
        // None: outlined only. Full: solid only. Some: both, the solid one
        // clipped to its start half.
        expect(glyph('aa', Icons.flag_outlined), findsOneWidget);
        expect(glyph('aa', Icons.flag), findsNothing);
        expect(glyph('zz', Icons.flag), findsOneWidget);
        expect(glyph('zz', Icons.flag_outlined), findsNothing);
        expect(glyph('bb', Icons.flag_outlined), findsOneWidget);
        expect(glyph('bb', Icons.flag), findsOneWidget);
        expect(tester.getSize(key('flag-bb')), const Size.square(40));
        expect(
          find.bySemanticsLabel(
            text.languagesVerifiedLabel(
              text.languagesVerifiedSome.toLowerCase(),
            ),
          ),
          findsOneWidget,
        );
        // A tap shows a bubble, nothing else.
        final bubble =
            '${text.languagesVerifiedShort} '
            '${text.languagesVerifiedSome}';
        expect(find.text(bubble), findsNothing);
        await tester.tap(key('flag-bb'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text(bubble), findsOneWidget);
        expect(picked, isEmpty);
        // The bubble goes by itself.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text(bubble), findsNothing);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('a script has no flag and no level, and a tap picks it', (
        tester,
      ) async {
        final picked = <String>[];
        await pumpList(
          tester,
          mode: mode,
          picked: picked,
          views: <LanguageView>[
            LanguageView(
              lang('ipa', 'IPA', family: 'constructed'),
              course('ipa', 'IPA', const <B1Unit>[]),
            ),
          ],
        );
        expect(key('flag-ipa'), findsNothing);
        expect(find.text(l10n(tester).readyFirstWords), findsNothing);
        await tapAt(tester, 'add-ipa');
        expect(picked, <String>['ipa']);
      });
    });
  }

  group('at 1.4x text on a 360 dp phone', () {
    testWidgets('the rows, the whole list and the filters hold the real names '
        'without overflow', (tester) async {
      await pumpList(tester, views: realViews(), height: 800);
      expect(key('add-es'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapAt(tester, 'finder-chip-explained');
      await tester.scrollUntilVisible(
        key('finder-more'),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await tapAt(tester, 'finder-more');
      for (var i = 0; i < 40; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -1500));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 40; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, 1500));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tapAt(tester, 'finder-filters');
      await tapAt(tester, 'finder-on-phone');
      await tapAt(tester, 'finder-show');
      expect(tester.takeException(), isNull);
    });
  });

  group('the details dialog and the Languages page', () {
    AppState learner() => AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'en': true},
    );

    List<SpokenLanguage> listWith(NativeVerification v) => <SpokenLanguage>[
      for (final l in pickerSpokenList)
        if (l.code == 'es')
          SpokenLanguage(
            code: l.code,
            iso639_3: l.iso639_3,
            name: l.name,
            ownName: l.ownName,
            scripts: l.scripts,
            family: l.family,
            verification: v,
          )
        else
          l,
    ];

    Future<void> pumpLanguages(
      WidgetTester tester,
      List<SpokenLanguage> list,
    ) async {
      usePhone(tester, textScale: 1.4);
      await pumpScreen(
        tester,
        LanguagesPage(spokenList: list),
        state: learner(),
      );
    }

    for (final v in NativeVerification.values) {
      testWidgets('the i dialog says "Verified by native speakers" with the '
          'state ${v.name} and its sentence', (tester) async {
        await pumpLanguages(tester, listWith(v));
        await scrollListTo(tester, key('language-es'));
        await tester.ensureVisible(key('language-es'));
        await tester.pumpAndSettle();
        await tester.tap(key('language-es'));
        await tester.pumpAndSettle();
        await scrollListTo(tester, key('languages-details'));
        await tester.ensureVisible(key('languages-details'));
        await tester.pumpAndSettle();
        await tester.tap(key('languages-details'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('i'));
        await tester.pumpAndSettle();
        final text = l10n(tester);
        final dialog = find.byType(AlertDialog);
        final row = find.descendant(
          of: dialog,
          matching: find.byType(VerificationRow),
        );
        expect(row, findsOneWidget);
        expect(
          find.descendant(
            of: row,
            matching: find.text(text.languagesVerifiedHeading),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.text(verificationWord(text, v)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.text(verificationDetail(text, v)),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the Languages page carries no flag, and a course card keeps '
        '16 at each side', (tester) async {
      await pumpLanguages(tester, listWith(NativeVerification.full));
      await scrollListTo(tester, key('language-es'));
      expect(find.byType(VerificationFlagButton), findsNothing);
      expect(find.byType(VerificationFlag), findsNothing);
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final band = tester.getRect(key('language-es'));
      expect(band.left, 16);
      expect(band.right, width - 16);
      expect(tester.takeException(), isNull);
    });
  });
}
