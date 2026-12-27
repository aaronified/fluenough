// Skills are kept for the whole app but the learned lists per profile: one
// profile's edit must not delete decks another still learns, an unreadable
// entry is not Leave, and the sole spoken language sent back to the pool is
// not left reading.

import 'dart:ui' show Locale;

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/deck_remote.dart';
import 'support/picker.dart';

/// Downloads that hold decks of [held] and record each removal.
class HeldDecks extends DeckDownloads {
  HeldDecks(this.held)
    : super(
        fetcher: FakeDeckRemote(<String, String>{}),
        files: MemoryDownloadedDecks(),
        clock: DateTime.now,
      );

  final Set<String> held;
  final List<String> removed = <String>[];

  @override
  bool hasDecks(String language) => held.contains(language);

  @override
  Future<void> remove(String language) async {
    removed.add(language);
    held.remove(language);
  }
}

void main() {
  final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
  final en = pickerSpokenList.firstWhere((l) => l.code == 'en');

  AppState twoProfiles(HeldDecks downloads) {
    final state = AppState.test(
      deckDownloads: downloads,
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      ),
    );
    addTearDown(state.dispose);
    // A second profile with its own list, still learning Spanish.
    state.createProfile(name: 'B', languages: <String>{'es'});
    return state;
  }

  test('decks another profile learns are kept when one leaves the language, '
      'and that profile still reads Learn', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = twoProfiles(downloads);
    // Profile A (the default, following the setting) sets Spanish to Leave.
    state.applySkills(es, LanguageSkills());
    expect(state.learningCodes, isNot(contains('es')));

    await state.removeUnneededDecks();
    expect(downloads.removed, isEmpty);

    // Profile B reads its own list, not A's edit.
    state.selectProfile(state.profiles.last.id);
    expect(state.skillsOf(es).anyLearn, isTrue);
  });

  test('decks go when no profile learns the language any more', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = twoProfiles(downloads);
    state.applySkills(es, LanguageSkills());
    state.selectProfile(state.profiles.last.id);
    state.applySkills(es, LanguageSkills());
    await state.removeUnneededDecks();
    expect(downloads.removed, <String>['es']);
  });

  /// Spanish known in every skill: hear, say, read and write in Latin.
  final knowEs = LanguageSkills(<SkillKey, SkillState>{
    const SkillKey(SkillKind.speak): SkillState.know,
    const SkillKey(SkillKind.hear): SkillState.know,
    const SkillKey(SkillKind.read, latinScript): SkillState.know,
    const SkillKey(SkillKind.write, latinScript): SkillState.know,
  }).toStored();

  /// A learner who knows Spanish with its decks on the phone.
  AppState knowsSpanish(HeldDecks downloads, {Set<String>? ticks}) {
    final state = AppState.test(
      deckDownloads: downloads,
      settings: SettingsNotifier(spokenLanguages: const <String>['en', 'es'])
        ..scriptsRead = <String, bool>{'en': true, 'es': true}
        ..reviewPairs = ticks,
    );
    addTearDown(state.dispose);
    state.settings.setLanguageSkills('es', knowEs);
    return state;
  }

  test('a Know-only language with no course ticked, the screen never opened, '
      'has its decks removed', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = knowsSpanish(downloads);
    expect(state.reviewsLanguage('es'), isFalse);
    await state.removeUnneededDecks();
    expect(downloads.removed, <String>['es']);
  });

  test('a ticked course keeps its decks, and unticking releases them for '
      'removal', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = knowsSpanish(downloads, ticks: <String>{'es/en'});
    expect(state.reviewsLanguage('es'), isTrue);
    await state.removeUnneededDecks();
    expect(downloads.removed, isEmpty);

    state.settings.reviewPairs = <String>{};
    expect(state.reviewsLanguage('es'), isFalse);
    await state.removeUnneededDecks();
    expect(downloads.removed, <String>['es']);
  });

  test('a tick on a course whose language is not known in every skill does '
      'not count: it cannot be reviewed', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = knowsSpanish(downloads, ticks: <String>{'es/en'});
    // Hear only: no Speak, so Spanish is not known.
    state.settings.setLanguageSkills('es', <String, String>{
      'hear': 'know',
      'read:latin': 'know',
      'write:latin': 'know',
    });
    expect(state.reviewsLanguage('es'), isFalse);
    await state.removeUnneededDecks();
    expect(downloads.removed, <String>['es']);
  });

  test('English taken out of the languages known stays out at the next '
      'open', () async {
    final state = AppState.test(
      deckDownloads: HeldDecks(<String>{}),
      // With the app in English it could not be taken out: it is locked.
      settings: SettingsNotifier(
        appLocale: const Locale('gu'),
        spokenLanguages: const <String>['hi', 'en'],
      )..scriptsRead = <String, bool>{'hi': true, 'en': true},
    );
    addTearDown(state.dispose);
    state.forgetLanguage(en);
    await state.removeUnneededDecks();
    expect(state.listsLanguage(en), isFalse);
    expect(state.skillsOf(en).isAllLeave, isTrue);
  });

  test('an unreadable stored entry is not taken for Leave', () async {
    final downloads = HeldDecks(<String>{'es'});
    final state = AppState.test(
      deckDownloads: downloads,
      settings: SettingsNotifier(spokenLanguages: const <String>['en']),
    );
    addTearDown(state.dispose);
    state.settings.setLanguageSkills('es', <String, String>{'dance': 'learn'});
    await state.removeUnneededDecks();
    expect(downloads.removed, isEmpty);
    expect(state.settings.languageSkillsOf('es'), isNotNull);
  });

  test('the sole spoken language sent back to the pool stays listed but '
      'reads nothing', () {
    final state = AppState.test(
      settings: SettingsNotifier(spokenLanguages: const <String>['es'])
        ..scriptsRead = <String, bool>{es.code: true},
    );
    addTearDown(state.dispose);
    state.applySkills(es, LanguageSkills());
    expect(state.settings.languageSkillsOf('es'), isEmpty);
    expect(state.settings.spokenLanguages, <String>['es']);
    expect(state.settings.scriptsRead[es.code], isFalse);
  });

  test('a script read alone does not make a language spoken, and stays '
      'read', () {
    final state = AppState.test(
      settings: SettingsNotifier(spokenLanguages: const <String>['en']),
    );
    addTearDown(state.dispose);
    final learning = LanguageSkills()
        .withSpokenLevel(SpokenLevel.learn)
        .withScriptLevel('latin', ScriptLevel.readWrite);
    state.applySkills(es, learning);
    expect(state.settings.spokenLanguages, <String>['en']);
    expect(state.settings.scriptsRead[es.code], isTrue);
    expect(state.readsOnly('es'), isTrue);
    // The script to Leave and back changes nothing about who speaks what.
    state
      ..applySkills(es, learning.withScriptLevel('latin', ScriptLevel.leave))
      ..applySkills(es, learning);
    expect(state.settings.spokenLanguages, <String>['en']);

    state.applySkills(es, learning.withSpokenLevel(SpokenLevel.hear));
    expect(state.settings.spokenLanguages, contains('es'));
    expect(state.readsOnly('es'), isFalse);
  });

  test('a language an earlier version listed as spoken for its script alone '
      'is taken off the list, its script still read', () {
    final state = AppState.test(
      settings: SettingsNotifier(spokenLanguages: const <String>['es', 'en'])
        ..scriptsRead = <String, bool>{es.code: true, 'en': true}
        ..setLanguageSkills('es', const <String, String>{
          'speak': 'learn',
          'hear': 'learn',
          'read:latin': 'know',
        }),
    );
    addTearDown(state.dispose);
    state.dropUnspokenLanguages();
    expect(state.settings.spokenLanguages, <String>['en']);
    expect(state.settings.scriptsRead[es.code], isTrue);
  });

  test('a language read only that the learner adds to those they know stays '
      'known at the next launch', () {
    final state = AppState.test(
      settings: SettingsNotifier(spokenLanguages: const <String>['en'])
        ..scriptsRead = <String, bool>{es.code: true, 'en': true}
        ..setLanguageSkills('es', const <String, String>{'read:latin': 'know'}),
    );
    addTearDown(state.dispose);
    state
      ..addSpokenLanguage(es)
      ..dropUnspokenLanguages();
    expect(state.settings.spokenLanguages, <String>['en', 'es']);
    expect(state.skillsOf(es).spokenLevel, SpokenLevel.hearSpeak);
    expect(state.settings.scriptsRead[es.code], isTrue);
  });

  test('English left out of everything stays left out, and stays listed while '
      'it is the only language spoken', () {
    final state = AppState.test(
      settings: SettingsNotifier(
        appLocale: const Locale('gu'),
        spokenLanguages: const <String>['en'],
      ),
    );
    addTearDown(state.dispose);
    state.applySkills(en, LanguageSkills());
    expect(state.skillsOf(en).isAllLeave, isTrue);
    expect(state.settings.spokenLanguages, <String>['en']);
  });
}
