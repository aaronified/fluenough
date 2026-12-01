// The start leaves the UI isolate alone (device log, 0.13.1): the voices of
// languages the learner does not learn are asked after the quiet time, not
// in the launch window; Today's numbers are worked out once per change, not
// once per rebuild; hidden tabs are warmed after the launch window.
import 'dart:async';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/features/today/today_numbers.dart';
import 'package:fluenough/ui/widgets/visible_listenable_builder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

String _deck(String code, String name, String iso) =>
    '''
schema: 1
id: $code-en-words
name: "$code words"
language: { code: $code, iso639_3: $iso, name: $name, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: $code-1, target: "w", native: "n" }
''';

Map<String, String> _files() => <String, String>{
  'decks/es/es-en-words.yaml': _deck('es', 'Spanish', 'spa'),
  'decks/fr/fr-en-words.yaml': _deck('fr', 'French', 'fra'),
  'decks/hi/hi-en-words.yaml': _deck('hi', 'Hindustani', 'hin'),
};

class _AskedTts extends FixedTtsEngine {
  _AskedTts(super.voices);

  final List<String> asked = <String>[];

  @override
  Future<bool> isLanguageAvailable(String bcp47) {
    asked.add(bcp47);
    return super.isLanguageAvailable(bcp47);
  }
}

void main() {
  test('voices of languages not learned wait for the quiet time', () async {
    final tts = _AskedTts(const <String>{'en', 'es', 'fr', 'hi'});
    final state = AppState.test(
      decks: MemoryDeckSource(_files()),
      tts: tts,
      launchQuiet: const Duration(milliseconds: 300),
    );
    addTearDown(state.dispose);
    state.settings
      ..learningLanguages = const <String>['es']
      ..languageChoice = 'es';
    await state.load();
    await pumpEventQueue();
    final es = state.languageByCode('es')!;
    final fr = state.languageByCode('fr')!;
    expect(tts.asked, contains(es.ttsTag));
    expect(tts.asked, isNot(contains(fr.ttsTag)));
    expect(state.voiceStatus(es), VoiceStatus.available);
    expect(state.voiceStatus(fr), VoiceStatus.checking);

    await Future<void>.delayed(const Duration(milliseconds: 500));
    await pumpEventQueue();
    expect(state.voiceStatus(fr), VoiceStatus.available);
  });

  test('Today\'s numbers are worked out once until something changes', () async {
    final state = AppState.test(decks: MemoryDeckSource(_files()))
      ..lazyOff = true;
    addTearDown(state.dispose);
    state.settings.learningLanguages = const <String>['es'];
    await state.load();
    final first = TodayNumbers.of(state);
    expect(identical(TodayNumbers.of(state), first), isTrue);
    state.settings.learningLanguages = const <String>['es', 'fr'];
    expect(identical(TodayNumbers.of(state), first), isFalse);
  });

  testWidgets('a hidden tab is warmed only after the warm-up delay', (
    tester,
  ) async {
    VisibleListenableBuilder.resetWarmUp();
    VisibleListenableBuilder.warmUpDelay = const Duration(seconds: 5);
    addTearDown(VisibleListenableBuilder.resetWarmUp);
    var builds = 0;
    final notifier = ValueNotifier<int>(0);
    addTearDown(notifier.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: TickerMode(
          enabled: false,
          child: VisibleListenableBuilder(
            warmUp: true,
            listenable: notifier,
            builder: (context, _) {
              builds++;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(builds, 0);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.pump();
    expect(builds, 1);
  });
}
