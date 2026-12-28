import 'dart:async';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/skill.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/onboarding/intros.dart';
import '../../core/scheduling/ask.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/drill_frame.dart';
import '../../ui/widgets/speaker.dart';
import 'drill_hint.dart';
import 'drill_session.dart';
import 'going_on.dart';
import 'rule_card.dart';
import 'taught_details.dart' show TaughtReading;
import 'teach_card.dart';

/// A lesson teaching a rule (#417): the rule card, with the rule's name, its
/// explanation and its forms on words the learner knows, gone on from the
/// same way, with nothing recorded.
///
/// A lesson teaching a word (ADR-0024): the one-screen teach card (#691),
/// with the word played aloud as it shows where the phone has a voice and
/// sound is on.
///
/// Both are drawn in the shared shell (#509, phase 0): the header, one card
/// whose band says "New word" or "Rule" with the skill's badge (a screen
/// reader hears the skill too), and no foot. The learner goes on by swiping
/// or tapping the chevron, and back to what was before; nothing is recorded.
///
/// The first teach card ever says how to go on, and the first one of a
/// course the phone has no voice for says so (wiki/Plan-Onboarding.md,
/// section 8). Both are done with once the card is gone on from.
///
/// Build one per card (key it by the card's position).
class TeachDrill extends StatelessWidget {
  const TeachDrill({super.key, required this.session, required this.onClose});

  final DrillSession session;
  final VoidCallback onClose;

  /// Whether [card]'s words cannot be played for want of a voice, and that
  /// was not yet said of its course.
  static bool _mute(AppState state, LanguageInfo language, Card card) =>
      state.hasSpeaker &&
      state.settings.soundOn &&
      !language.isNotation &&
      !card.isSign &&
      state.voiceStatus(language) == VoiceStatus.missing &&
      !state.hasVoice(language) &&
      state.settings.intros[IntroId.noVoice(language.code)]?.outcome == null;

  /// Keeps what this card said, once it is gone on from, and goes on.
  void _goOn(AppState state, LanguageInfo language) {
    if (!session.readOnly) {
      final settings = state.settings;
      var intros = settings.intros.ended(IntroId.swipe, IntroOutcome.done);
      if (_mute(state, language, session.item.card)) {
        intros = intros.ended(
          IntroId.noVoice(language.code),
          IntroOutcome.done,
        );
      }
      settings.intros = intros;
    }
    session.learnt();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final card = session.item.card;
    final language = session.deck.language;
    final rule = session.ask == Ask.teachRule;
    final swipe = state.settings.intros[IntroId.swipe]?.outcome == null;
    final mute = _mute(state, language, card);
    // The phone is asked for the voice where it was not yet.
    if (state.voiceStatus(language) == VoiceStatus.checking) {
      unawaited(state.checkVoices(<LanguageInfo>[language]));
    }
    return DrillFrame(
      // The skill the card leads into gives the badge its colour (owner,
      // 2026-10-31, doubt 4): a word is Recognition, a rule Grammar.
      skill: rule ? Skill.grammar : Skill.recognition,
      bandLabel: rule ? l10n.ruleCardKind : newCardLabel(l10n, state, card),
      deckName: session.deck.deck.name,
      position: session.position,
      total: session.total,
      progress: session.progress,
      onClose: onClose,
      report: ContentTarget.card(card.id, deck: session.deck.deck),
      fade: true,
      // No foot and no button: the chevrons show as the card is swiped,
      // as they always have on a teach card, and stay while the hint points
      // at them.
      going: goingOn(
        session,
        answered: true,
        onNext: () => _goOn(state, language),
        pinned: swipe,
      ),
      aboveCard: mute
          ? DrillHint(
              l10n.pairNoVoice(
                l10n.languageNameOf(language.code, language.name),
              ),
              key: const ValueKey<String>('hint-no-voice'),
            )
          : null,
      belowCard: swipe
          ? <Widget>[
              DrillHint(
                l10n.drillSwipeHint,
                key: const ValueKey<String>('hint-swipe'),
              ),
            ]
          : null,
      card: <Widget>[
        if (rule)
          RuleCard(card: card, language: language, inShell: true)
        else
          TeachCard(
            card: card,
            language: language,
            inShell: true,
            // Reading first until the script is expected of the learner;
            // else under the word, whatever Latin-letter readings says.
            reading: session.expectsScript
                ? TaughtReading.always
                : TaughtReading.first,
            // Played as it shows, whatever Play words automatically says.
            audio: session.canPlay
                ? Speaker(
                    onPlay: session.play,
                    playing: session.playing,
                    size: 56,
                    playOnAppear: true,
                  )
                : null,
          ),
      ],
    );
  }
}
