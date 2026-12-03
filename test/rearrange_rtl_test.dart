// The word tiles of the word-order drill lay out in the direction the
// language is written in. A language whose first script runs right to left
// is right to left although its deck does not set `rtl` (Persian, Pashto,
// Yiddish on decks-live), so the layout asks `rightToLeft`, never the raw
// flag (APP-UI-001).
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/core/scheduling/ask.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/features/drill/drill_page.dart';
import 'package:fluenough/features/drill/drill_preset.dart';
import 'package:fluenough/features/drill/rearrange_drill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

const String _sentence = 'خانه من بزرگ است.';

const String _core =
    '''
schema: 1
id: "fa-rtl"
part: "core"
kind: "vocab"
language: { code: "fa", iso639_3: "pes", name: "Persian", script: "perso_arabic", tts: "fa-IR" }
license: "CC-BY-SA-4.0"
cards:
  - id: "fa-9001"
    target: "$_sentence"
''';

const String _layer = '''
schema: 1
id: "fa-en-rtl"
kind: "layer"
core: "fa-rtl"
native: { code: "en", iso639_3: "eng", name: "English" }
name: "Persian (right to left fixture)"
license: "CC-BY-SA-4.0"
cards:
  "fa-9001":
    native: "my house is big"
''';

void main() {
  testWidgets('a language whose first script runs right to left, with no '
      'rtl flag on its deck, lays its tiles out from the right', (
    tester,
  ) async {
    usePhone(tester);
    final state = AppState.test(
      decks: MemoryDeckSource(const <String, String>{
        'decks/fa/fa-rtl.yaml': _core,
        'decks/fa/en/fa-en-rtl.yaml': _layer,
      }),
      tts: FixedTtsEngine(<String>{'fa'}),
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningChosen: true,
        enabledSkills: Skill.values.toSet(),
      ),
    );
    addTearDown(state.dispose);
    await pumpScreen(
      tester,
      DrillPage(
        request: DrillRequest.untaught('fa-en-rtl', skill: Skill.production),
        preset: const DrillPreset(target: _sentence, ask: Ask.rearrange),
      ),
      state: state,
    );

    expect(find.byType(RearrangeDrill), findsOneWidget);
    expect(find.byType(WordTile), findsWidgets);
    final rtlWraps = find.byWidgetPredicate(
      (widget) => widget is Wrap && widget.textDirection == TextDirection.rtl,
    );
    expect(rtlWraps, findsWidgets);
  });
}
