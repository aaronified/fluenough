/// Download only what is used (ADR-0064, wiki/Plan-Language-Selection.md,
/// Downloads): a course downloads what explains it; a new choice waits for
/// its files, and only then are the unused layers deleted.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/course_explaining.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/decks/deck_index.dart';
import 'package:fluenough/core/languages/explaining.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/deck_remote.dart';
import 'support/hindi_courses.dart';

final DateTime _now = DateTime(2026, 12, 25, 19);

const String _core = 'decks/hi/hi-a.yaml';
const String _enA = 'decks/hi/en/hi-en-a.yaml';
const String _enB = 'decks/hi/hi-en-b.yaml';
const String _bnA = 'decks/hi/bn/hi-bn-a.yaml';
const String _culture = 'decks/hi/en/hi-en-culture.yaml';
const String _medicine = 'decks/hi/en/hi-en-medicine.yaml';
const String _medicineBn = 'decks/hi/bn/hi-bn-medicine.yaml';

const Map<String, String> _natives = <String, String>{
  'en': '{ code: en, iso639_3: eng, name: English }',
  'bn': '{ code: bn, iso639_3: ben, name: Bengali }',
};

/// A deck, its core with [header] and a layer in each of [natives].
Map<String, String> _layered(
  String name,
  String card,
  String header,
  List<String> natives,
) => <String, String>{
  'decks/hi/hi-$name.yaml':
      '''
schema: 1
id: hi-$name
part: core
language: { code: hi, iso639_3: hin, name: Hindi, script: devanagari }
$header
license: CC0-1.0
cards:
  - { id: $card, target: "ग", reading: "ga" }
''',
  for (final native in natives)
    'decks/hi/$native/hi-$native-$name.yaml':
        '''
schema: 1
id: hi-$native-$name
kind: layer
core: hi-$name
native: ${_natives[native]}
name: "$name"
license: CC0-1.0
cards:
  "$card": { native: "g ($native)" }
''',
};

/// Hindi from English, with its first deck in Bengali too; a culture deck
/// written only in English; and a hidden deck in both.
Map<String, String> _course() => <String, String>{
  ...hindi(bengali: const <String>{'a'}),
  ..._layered('culture', 'hi-0100', 'genre: culture', <String>['en']),
  ..._layered(
    'medicine',
    'hi-0200',
    'genre: professional\nprofessional: medicine\nhidden: true\nlevel: A1',
    <String>['en', 'bn'],
  ),
};

/// [_course] with a letters deck first on the path, marked as the alphabet's.
Map<String, String> _withLetters() => <String, String>{
  ..._course(),
  ..._layered('letters', 'hi-0300', '', <String>['en', 'bn']),
  'decks/hi/hi-path.yaml': '''
schema: 1
kind: path
id: hi-path
language: hi
alphabet:
  - hi-letters
units:
  - [hi-letters]
  - [hi-a]
  - [hi-b]
  - [hi-c]
''',
};

DeckDownloads _downloads(FakeDeckRemote remote, MemoryDownloadedDecks phone) =>
    DeckDownloads(fetcher: remote, files: phone, clock: () => _now);

/// [phone] with Hindi downloaded whole for someone who speaks [spoken].
Future<DeckDownloads> _downloaded(
  FakeDeckRemote remote,
  MemoryDownloadedDecks phone, [
  List<String> spoken = const <String>['en'],
]) async {
  final downloads = _downloads(remote, phone);
  await downloads.open();
  await downloads.downloadFirst('hi', spoken);
  await downloads.downloadRest('hi', spoken);
  return downloads;
}

/// What a course shown through [shown] wants.
CourseWants Function(String) _shown(List<String> shown) =>
    (_) => (shown: shown, next: <String>[], also: <String>{});

/// A learner of Hindi who speaks English and Bengali, with the app in
/// English.
SettingsNotifier _learns() => SettingsNotifier(
  appLocale: const Locale('en'),
  spokenLanguages: const <String>['en', 'bn'],
  learningLanguages: const <String>['hi'],
)..learningChosen = true;

Future<AppState> _app(
  FakeDeckRemote remote,
  MemoryDownloadedDecks phone, {
  SettingsNotifier? settings,
}) async {
  final state = AppState.test(
    decks: DeckSources(<DeckSource>[
      MemoryDeckSource(<String, String>{
        'decks/themes.yaml': File('decks/themes.yaml').readAsStringSync(),
      }),
      phone,
    ]),
    deckDownloads: _downloads(remote, phone),
    settings: settings ?? _learns(),
    now: _now,
  );
  addTearDown(state.dispose);
  await state.load();
  await pumpEventQueue();
  return state;
}

/// Waits, a while at most, for [done].
Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 1000 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  expect(done(), isTrue);
}

/// Lets whatever is under way end, so that "nothing more happens" can be
/// checked.
Future<void> _quiet(AppState state) async {
  await pumpEventQueue();
  await _until(() => !state.deckDownloads!.hasJob('hi'));
  await pumpEventQueue();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the files of a course', () {
    final language = DeckIndex.parse(indexFor(_course())).language('hi')!;
    Set<String> paths(
      List<List<String>> chains, {
      List<String> every = const <String>[],
    }) => <String>{
      for (final file in language.filesForCourse(chains, every: every))
        file.path,
    };

    test('take each deck from the first language that has it', () {
      final got = paths(<List<String>>[
        <String>['bn', 'en'],
      ]);
      expect(got, containsAll(<String>[_core, _bnA, _enB, _culture]));
      expect(got, isNot(contains(_enA)));
      // A hidden deck is fetched only when added.
      expect(got, isNot(contains(_medicine)));
      expect(got, isNot(contains(_medicineBn)));
    });

    test('take both while one waits for the other, or for review', () {
      expect(
        paths(<List<String>>[
          <String>['en'],
          <String>['bn', 'en'],
        ]),
        containsAll(<String>[_enA, _bnA]),
      );
      expect(
        paths(
          <List<String>>[
            <String>['bn', 'en'],
          ],
          every: <String>['en'],
        ),
        containsAll(<String>[_enA, _bnA]),
      );
    });
  });

  group('nothing is deleted', () {
    late FakeDeckRemote remote;
    late MemoryDownloadedDecks phone;

    setUp(() {
      remote = FakeDeckRemote(_course());
      phone = MemoryDownloadedDecks();
    });

    test('until the course is settled', () async {
      final downloads = await _downloaded(remote, phone, <String>['en', 'bn']);
      downloads.courseWants = _shown(const <String>[]);
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files.keys, containsAll(<String>[_enA, _bnA]));
      downloads.courseWants = _shown(const <String>['bn', 'en']);
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files, isNot(contains(_enA)));
      expect(phone.files.keys, containsAll(<String>[_core, _bnA, _enB]));
    });

    test('without the index', () async {
      await _downloaded(remote, phone, <String>['en', 'bn']);
      phone.notes.clear();
      final downloads = _downloads(remote, phone);
      await downloads.open();
      downloads.courseWants = _shown(const <String>['bn', 'en']);
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files.keys, containsAll(<String>[_enA, _bnA]));
    });

    test('while a drill or lesson is open', () async {
      final downloads = await _downloaded(remote, phone, <String>['en', 'bn']);
      var open = true;
      downloads
        ..courseWants = _shown(const <String>['bn', 'en'])
        ..lessonOpen = () => open;
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files, contains(_enA));
      open = false;
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files, isNot(contains(_enA)));
    });

    test('while a wanted file is not on the phone', () async {
      final downloads = await _downloaded(remote, phone);
      downloads.courseWants = _shown(const <String>['bn', 'en']);
      await downloads.prune('hi', const <String>['en']);
      expect(phone.files, contains(_enA));
      expect(phone.files, isNot(contains(_bnA)));
    });
  });

  test(
    'a language newly wanted is a download to finish, not an update',
    () async {
      final remote = FakeDeckRemote(_course());
      final phone = MemoryDownloadedDecks();
      final downloads = _downloads(remote, phone);
      var also = <String>{};
      downloads.courseWants = (_) =>
          (shown: <String>['en'], next: <String>[], also: also);
      await downloads.open();
      await downloads.downloadFirst('hi', const <String>['en']);
      await downloads.downloadRest('hi', const <String>['en']);
      expect(downloads.isFinished('hi'), isTrue);

      also = <String>{'bn'};
      downloads.wantsChanged(const <String>['en']);
      expect(downloads.isFinished('hi'), isFalse);
      await downloads.checkForUpdates(const <String>['en']);
      expect(downloads.updates, isEmpty);

      await downloads.resume(const <String>['hi'], const <String>['en']);
      expect(downloads.isFinished('hi'), isTrue);
      expect(phone.files.keys, containsAll(<String>[_enA, _bnA]));
    },
  );

  test('what was done under a layer since removed still counts', () async {
    final remote = FakeDeckRemote(_withLetters());
    final phone = MemoryDownloadedDecks();
    await _downloaded(remote, phone);
    final state = await _app(remote, phone);
    state.settings.placedDecks = <String>{'hi-en-letters', 'hi-en-a'};

    state.chooseNative('hi', 'bn');
    await _until(() => !phone.files.containsKey(_enA));
    await _quiet(state);

    expect(state.deckById('hi-en-a'), isNull);
    expect(state.isPlaced(state.deckById('hi-bn-a')!), isTrue);
    expect(state.isPlaced(state.deckById('hi-bn-letters')!), isTrue);
    expect(state.deckById('hi-en-letters'), isNull);
    expect(state.progress.skills.isScriptDeck('hi-en-letters'), isTrue);
    expect(state.progress.skills.isScriptDeck('hi-en-a'), isFalse);
  });

  group('in the app', () {
    late FakeDeckRemote remote;
    late MemoryDownloadedDecks phone;

    setUp(() async {
      remote = FakeDeckRemote(_course());
      phone = MemoryDownloadedDecks();
      await _downloaded(remote, phone);
    });

    test(
      'the old language stays until the new one has arrived, then goes',
      () async {
        final state = await _app(remote, phone);
        expect(state.settings.courseUse('hi'), 'en');
        expect(phone.files, isNot(contains(_bnA)));

        remote.gate = Completer<void>();
        state.chooseNative('hi', 'bn');
        await pumpEventQueue();
        expect(state.settings.courseUse('hi'), 'en');
        expect(state.settings.courseNext('hi'), 'bn');
        expect(phone.files, contains(_enA));

        remote.gate!.complete();
        await _until(() => !phone.files.containsKey(_enA));
        expect(state.settings.courseUse('hi'), 'bn');
        expect(state.settings.courseNext('hi'), isNull);
        expect(phone.files.keys, containsAll(<String>[_core, _bnA, _enB]));
      },
    );

    test('offline keeps it, and tries again', () async {
      final state = await _app(remote, phone);
      remote.failAll = FetchFailure.offline;
      state.chooseNative('hi', 'bn');
      await _until(() => state.deckDownloads!.failureOf('hi') != null);
      await _quiet(state);
      expect(state.settings.courseUse('hi'), 'en');
      expect(state.settings.courseNext('hi'), 'bn');
      expect(phone.files, contains(_enA));

      remote.failAll = null;
      await state.retryWaiting();
      await _until(() => !phone.files.containsKey(_enA));
      expect(state.settings.courseUse('hi'), 'bn');
    });

    test('Keep stays with the old language', () async {
      final state = await _app(remote, phone);
      remote.failAll = FetchFailure.offline;
      state.chooseNative('hi', 'bn');
      await _until(() => state.deckDownloads!.failureOf('hi') != null);
      state.chooseNative('hi', 'en');
      expect(state.settings.courseNext('hi'), isNull);
      remote.failAll = null;
      await state.retryWaiting();
      await _quiet(state);
      expect(state.settings.courseUse('hi'), 'en');
      expect(phone.files, contains(_enA));
      expect(phone.files, isNot(contains(_bnA)));
    });

    test(
      'going back to the usual language drops the change that waits',
      () async {
        final state = await _app(remote, phone);
        remote.failAll = FetchFailure.offline;
        state.chooseNative('hi', 'bn');
        await _until(() => state.deckDownloads!.failureOf('hi') != null);
        state.followUsualExplaining('hi');
        expect(state.settings.courseNext('hi'), isNull);
        remote.failAll = null;
        await state.retryWaiting();
        await _quiet(state);
        expect(state.settings.courseUse('hi'), 'en');
        expect(phone.files, isNot(contains(_bnA)));
      },
    );

    test('Move, on reading a language less well, takes back the wait for '
        'it', () async {
      final state = await _app(remote, phone);
      remote.failAll = FetchFailure.offline;
      state.chooseUsualExplaining('bn');
      await _until(() => state.deckDownloads!.failureOf('hi') != null);
      await _quiet(state);
      expect(state.settings.courseUse('hi'), 'en');
      expect(state.settings.courseNext('hi'), 'bn');

      final move = state.explainingMoveFor('bn', ReadLevel.little)!;
      expect(move.moved, <String, String>{'hi': 'en'});
      state.applyExplainingMove(move);
      expect(state.settings.courseNext('hi'), isNull);
      remote.failAll = null;
      await state.retryWaiting();
      await _quiet(state);
      expect(state.settings.courseUse('hi'), 'en');
      expect(phone.files, isNot(contains(_bnA)));
    });

    test('a lesson ends in the language it began in', () async {
      final state = await _app(remote, phone);
      state.beginLesson();
      state.chooseNative('hi', 'bn');
      await _until(() => phone.files.containsKey(_bnA));
      await _quiet(state);
      expect(state.settings.courseUse('hi'), 'en');
      expect(phone.files, contains(_enA));

      state.endLesson();
      await _until(() => !phone.files.containsKey(_enA));
      expect(state.settings.courseUse('hi'), 'bn');
    });

    test('a course ticked for review keeps its layers', () async {
      final state = await _app(
        remote,
        phone,
        settings: _learns()..reviewPairs = <String>{'hi/en'},
      );
      state.chooseNative('hi', 'bn');
      await _until(() => state.settings.courseUse('hi') == 'bn');
      await _quiet(state);
      expect(phone.files.keys, containsAll(<String>[_enA, _bnA]));
    });

    test('a hidden deck added from a result brings its language', () async {
      final state = await _app(remote, phone);
      expect(
        await state.deckDownloads!.fetchHidden(
          'hi',
          'hi-medicine',
          const <String>['en', 'bn'],
          native: 'bn',
        ),
        isNull,
      );
      expect(phone.files, contains(_medicineBn));
      expect(phone.files, isNot(contains(_medicine)));
    });

    test(
      'a culture deck in English only, and a hidden deck added, stay',
      () async {
        final state = await _app(remote, phone);
        final downloads = state.deckDownloads!;
        const spoken = <String>['en', 'bn'];
        expect(
          await downloads.fetchHidden('hi', 'hi-medicine', spoken),
          isNull,
        );
        expect(phone.files, contains(_medicine));
        expect(phone.files, isNot(contains(_medicineBn)));

        state.chooseNative('hi', 'bn');
        await _until(() => !phone.files.containsKey(_enA));
        await _quiet(state);
        expect(phone.files.keys, containsAll(<String>[_culture, _medicine]));
        expect(phone.files, isNot(contains(_medicineBn)));
      },
    );
  });
}
