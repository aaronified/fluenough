// A course only part of which is downloaded (#2441): Today, Decks and the
// badges say so with a way to fetch the rest, a deck still to come is never
// called unwritten or learnt, and nothing is said once all of it is here.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/course_download.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/decks/deck_index.dart';
import 'package:fluenough/features/achievements/achievements_page.dart';
import 'package:fluenough/features/decks/decks_page.dart';
import 'package:fluenough/features/decks/path_model.dart';
import 'package:fluenough/features/today/situations_card.dart';
import 'package:fluenough/features/today/today_page.dart';

import 'support/deck_remote.dart';
import 'support/harness.dart';

const String _course = 'test/fixtures/b1/appendix-a';

/// The unit that has not arrived: its core and its English layer.
const List<String> _late = <String>[
  'decks/zz/zz-grammar-case-endings.yaml',
  'decks/zz/en/zz-en-grammar-case-endings.yaml',
];

/// Two sheets: one of a card that is here, one of cards no deck here has.
const String _situations = '''
schema: 1
id: "zz-situations"
name: "Testlang situations"
kind: situations
language: { code: zz, iso639_3: zzz, name: Testlang, script: telugu, tts: te-IN }
license: "CC-BY-SA-4.0"
situations:
  - id: "home"
    icon: "rail"
    title: { en: "At home" }
    words: ["zz-9001"]
  - id: "taxi"
    icon: "taxi"
    title: { en: "Taxi" }
    words: ["zz-9999"]
''';

Map<String, String> _files() => <String, String>{
  for (final file in Directory(_course).listSync(recursive: true))
    if (file is File && file.path.endsWith('.yaml'))
      'decks/${file.path.substring(_course.length + 1)}': file
          .readAsStringSync(),
  'decks/zz/zz-situations.yaml': _situations,
};

/// A Testlang learner whose device has every file but [_late], and a
/// [remote] that offers them all.
AppState _partial(
  FakeDeckRemote remote, {
  String code = 'zz',
  List<String> late = _late,
}) {
  final index = indexFor(remote.files);
  final here = MemoryDownloadedDecks(<IndexFile, String>{
    for (final file in DeckIndex.parse(index).language(code)!.files)
      if (!late.contains(file.path)) file: remote.files[file.path]!,
  })..notes['index.json'] = index;
  final now = DateTime(2026, 9, 28, 19);
  final settings = SettingsNotifier(
    spokenLanguages: const <String>['en'],
    learningLanguages: <String>[code],
  )..learningChosen = true;
  return AppState.test(
    decks: here,
    deckDownloads: DeckDownloads(
      fetcher: remote,
      files: here,
      clock: () => now,
    ),
    settings: settings,
    now: now,
  );
}

FakeDeckRemote _refusing() => FakeDeckRemote(_files())
  ..failures.addAll(<String, FetchFailure>{
    for (final path in _late) path: FetchFailure.rateLimited,
  });

/// [state] once its launch has tried, and failed, to fetch what is missing.
Future<AppState> _tried(AppState state, {String code = 'zz'}) async {
  await state.load();
  await state.deckDownloads!.downloadRest(code, const <String>['en']);
  return state;
}

/// The Decks tab's own scrolling, not the search field's in it.
final Finder _page = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

List<String> _toDownload(AppState state) => <String>[
  for (final unit in unitsToDownload(
    state,
    coursePlanOf(state, 'zz'),
    'zz',
    'en',
  ))
    unit.title,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a written unit whose deck did not arrive is to download, a planned '
      'one is coming', () async {
    final remote = _refusing();
    final state = _partial(remote);
    addTearDown(state.dispose);
    await state.load();
    final downloads = state.deckDownloads!;
    await downloads.downloadRest('zz', const <String>['en']);

    expect(state.courseDownloadOf('zz'), CourseDownload.failed);
    final plan = coursePlanOf(state, 'zz');
    expect(plan.coming, hasLength(2));
    final waiting = _toDownload(state);
    expect(waiting, hasLength(1));
    expect(waiting, isNot(contains('Health')));

    remote.failures.clear();
    expect(await downloads.downloadRest('zz', const <String>['en']), isNull);
    expect(state.courseDownloadOf('zz'), isNull);
    expect(state.decksToDownload('zz', 'en'), isEmpty);
  });

  test('while its files come, the course is downloading', () async {
    final remote = FakeDeckRemote(_files());
    final gate = remote.gate = Completer<void>();
    final state = _partial(remote);
    addTearDown(state.dispose);
    await state.load();
    final rest = state.deckDownloads!.downloadRest('zz', const <String>['en']);
    await pumpEventQueue();
    expect(state.courseDownloadOf('zz'), CourseDownload.downloading);
    expect(
      state.decksToDownload('zz', 'en'),
      contains('zz-grammar-case-endings'),
    );
    gate.complete();
    await rest;
    expect(state.courseDownloadOf('zz'), isNull);
  });

  testWidgets('Decks says the download failed and why, does not call the '
      'missing unit coming, and Try again fetches it', (tester) async {
    usePhone(tester);
    final remote = _refusing();
    final state = await pumpScreen(
      tester,
      const DecksPage(),
      state: await _tried(_partial(remote)),
    );
    final l10n = l10nOf(tester);
    expect(find.textContaining(l10n.courseDownloadFailed), findsOneWidget);
    expect(find.textContaining(l10n.downloadsRateLimited), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining(l10n.pathLevelToDownload(1)),
      200,
      scrollable: _page,
    );
    expect(find.textContaining(l10n.pathLevelToDownload(1)), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.pathNotDownloaded),
      200,
      scrollable: _page,
    );
    expect(find.text(l10n.pathNotDownloaded), findsOneWidget);

    remote.failures.clear();
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.courseDownloadFailed), findsNothing);
    expect(find.text(l10n.pathNotDownloaded), findsNothing);
    expect(state.courseDownloadOf('zz'), isNull);
  });

  testWidgets('Today says so too, and a situation whose cards are not here '
      'is neither learnt nor offline', (tester) async {
    usePhone(tester);
    final semantics = tester.ensureSemantics();
    final state = await pumpScreen(
      tester,
      const TodayPage(),
      state: await _tried(_partial(_refusing())),
    );
    final l10n = l10nOf(tester);
    expect(find.textContaining(l10n.courseDownloadFailed), findsOneWidget);
    expect(find.text(l10n.commonRetry), findsOneWidget);

    await pumpScreen(
      tester,
      const Scaffold(body: SingleChildScrollView(child: SituationsCard())),
      state: state,
    );
    expect(find.text(l10n.situationsOffline), findsNothing);
    expect(
      find.bySemanticsLabel(l10n.pathMetaJoin('Taxi', l10n.pathNotDownloaded)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.situationButtonLabel('Taxi', 0)),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel(l10n.situationButtonLabel('At home', 1)),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a learner who reads no script, with only the letters here, is '
      'told the lessons are still to download, not that there are none', (
    tester,
  ) async {
    usePhone(tester);
    String deck(String id, String target, {String tags = ''}) =>
        '''
schema: 1
id: hi-en-$id
name: "$id"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
${tags}cards:
  - { id: hi-en-$id-0001, target: "$target", native: "$id one", reading: "ka" }
''';
    const words = 'decks/hi/hi-en-words.yaml';
    final remote = FakeDeckRemote(<String, String>{
      'decks/hi/hi-en-letters.yaml': deck(
        'letters',
        'क',
        tags: 'tags: [script]\n',
      ),
      words: deck('words', 'घर'),
      'decks/hi/hi-path.yaml': '''
schema: 1
kind: path
id: hi-path
language: hi
alphabet:
  - hi-letters
units:
  - [hi-letters]
  - [hi-words]
''',
    })..failures[words] = FetchFailure.rateLimited;
    final state = await _tried(
      _partial(remote, code: 'hi', late: const <String>[words]),
      code: 'hi',
    );
    state.settings.setLearnsAlphabet('hi', false);
    expect(state.hasLessons('hi'), isFalse);
    for (final page in const <Widget>[TodayPage(), DecksPage()]) {
      await pumpScreen(tester, page, state: state);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.todayNoLessons), findsOneWidget);
      expect(find.text(l10n.pathNotDownloaded), findsOneWidget);
      expect(find.text(l10n.todayNoLessonsBody), findsNothing);
    }
  });

  testWidgets('the badges say it above them', (tester) async {
    usePhone(tester);
    await pumpScreen(
      tester,
      const AchievementsPage(language: 'zz'),
      state: await _tried(_partial(_refusing())),
      // The badges themselves are worked out off the main thread, and the
      // note does not wait for them.
      settle: false,
    );
    await tester.pump();
    final l10n = l10nOf(tester);
    expect(find.textContaining(l10n.courseDownloadFailed), findsOneWidget);
    expect(find.text(l10n.commonRetry), findsOneWidget);
  });

  testWidgets('a course that is all here says nothing', (tester) async {
    usePhone(tester);
    final remote = FakeDeckRemote(_files());
    final state = _partial(remote);
    await pumpScreen(tester, const DecksPage(), state: state);
    unawaited(state.deckDownloads!.downloadRest('zz', const <String>['en']));
    await tester.pumpAndSettle();
    final l10n = l10nOf(tester);
    expect(state.courseDownloadOf('zz'), isNull);
    expect(find.textContaining(l10n.courseDownloadFailed), findsNothing);
    expect(find.text(l10n.courseDownloadPartial), findsNothing);
    expect(find.text(l10n.deckDownloadsGetRest), findsNothing);
  });

  testWidgets('new decks of a course that was finished are an update, not a '
      'course only partly downloaded', (tester) async {
    usePhone(tester);
    final all = _files();
    final remote = FakeDeckRemote(<String, String>{
      for (final MapEntry(:key, :value) in all.entries)
        if (!_late.contains(key)) key: value,
    });
    final state = await _tried(_partial(remote));
    final downloads = state.deckDownloads!;
    expect(downloads.isFinished('zz'), isTrue);

    remote.files.addAll(all);
    expect(await downloads.refreshIndex(), isTrue);
    // The new unit is still told as not downloaded, not as coming.
    expect(state.courseDownloadOf('zz'), CourseDownload.partial);
    expect(_toDownload(state), hasLength(1));

    await pumpScreen(tester, const DecksPage(), state: state);
    final l10n = l10nOf(tester);
    expect(find.text(l10n.courseDownloadPartial), findsNothing);
    expect(find.text(l10n.deckDownloadsGetRest), findsNothing);
  });
}
