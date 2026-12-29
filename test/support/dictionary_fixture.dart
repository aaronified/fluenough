// The dictionary screens' tests: a DictionaryService over the tiny packs of
// test/fixtures/dictionary, served as the decks repository would be.

import 'dart:io';

import 'package:fluenough/app/dictionary_service.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/core/dictionary/dictionary_packs.dart';
import 'package:fluenough/core/dictionary/dictionary_store.dart';

const String dictionaryFixtures = 'test/fixtures/dictionary';

/// Serves `dictionaries/...` from the fixtures folder.
class FixtureFetcher implements DeckFetcher {
  const FixtureFetcher();

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    final file = File(
      '$dictionaryFixtures/${path.substring('dictionaries/'.length)}',
    );
    if (!file.existsSync()) return const Fetched.failed(FetchFailure.notFound);
    return Fetched(file.readAsBytesSync());
  }
}

/// A service over the fixtures with the packs of [installed] already on the
/// phone, and everything read.
Future<DictionaryService> fixtureService({
  List<String> installed = const <String>[],
}) async {
  final packs = DictionaryPacks(
    fetcher: const FixtureFetcher(),
    store: MemoryDictionaryStore(),
    appVersion: '0.14.0',
  );
  final service = DictionaryService(packs: packs);
  await service.load();
  for (final language in installed) {
    await service.download(language);
  }
  return service;
}
