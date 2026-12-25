// Split out of accessibility_test.dart so that CI can spread it over its shards;
// the tests and their names are unchanged. This file holds: First launch, Reviewing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/features/review/offensive_review_page.dart';
import 'package:fluenough/features/review/review_page.dart';
import 'package:fluenough/features/review/waiting_page.dart';

import 'support/harness.dart';
import 'support/review_fixture.dart';
import 'support/accessibility_shared.dart';

/// [page] in reviewer mode, then [open] done on it.
DrawScreen review(
  Widget page, [
  Future<void> Function(WidgetTester tester, AppState state)? open,
]) => (tester, mode) async {
  final state = await pumpScreen(
    tester,
    page,
    state: await reviewState(reviewing: true),
    themeMode: mode,
  );
  if (open != null) {
    await open(tester, state);
    await tester.pumpAndSettle();
  }
};

/// Setup's answers as far as the sound check: the app in English, learning
/// Hindi.
SetupDraft answers() => SetupDraft()
  ..app = 'en'
  ..settledApp = 'en'
  ..answer = SetupAnswer.yes
  ..explain = 'en'
  ..known['en'] = <String, int>{'speak': 2, 'hear': 2}
  ..learn.add('hi');

void main() {
  group('First launch', () {
    screen('the tour', page(const OnboardingFlow(startAt: 'tour', page: 1)));
    screen('the sound check', gallery('onboarding-sound'));
    // The gallery's entries read the language list from the asset bundle,
    // which a widget test's clock never finishes (a step shows a spinner
    // until it does, so pumpAndSettle times out): the list is handed in.
    for (final step in <String>[
      SetupSteps.app,
      SetupSteps.explain,
      SetupSteps.known,
      SetupSteps.learn,
      SetupSteps.check,
    ]) {
      screen(
        'setup, $step',
        page(OnboardingFlow(startAt: step, draft: answers(), choices: choices)),
      );
    }
    screen('a placement question', gallery('placement-check'));
  });

  group('Reviewing', () {
    screen(
      'the review page, a card open',
      review(
        const ReviewPage(deckId: wordsDeck),
        (tester, state) async => tapShown(tester, find.text('mother')),
      ),
    );
    screen(
      'Suggest a change',
      review(const ReviewPage(deckId: wordsDeck), (tester, state) async {
        await tapShown(tester, find.text('mother'));
        await tester.pumpAndSettle();
        await tapShown(
          tester,
          find.widgetWithText(OutlinedButton, l10nOf(tester).reviewSuggest),
        );
      }),
    );
    screen(
      'Waiting for review, a language unfolded',
      review(const WaitingForReviewPage(), (tester, state) async {
        state.settings
          ..spokenLanguages = const <String>['en', 'te']
          ..scriptsRead = const <String, bool>{'en': true, 'te': true}
          ..reviewLanguages = const <String>{'te'};
        await tester.pumpAndSettle();
        await tapShown(tester, find.text('Telugu'));
      }),
    );
    screen(
      'the offensive-words gate',
      review(const OffensiveReviewPage(language: 'te')),
    );
  });
}
