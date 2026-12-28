/// "Can you hear this?", before the first listening card
/// (wiki/Plan-Onboarding.md, section 8; the mockup `onboarding`): what the
/// sound check of setup asked, asked where it matters.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/skill.dart';
import '../../core/onboarding/intros.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/drill_frame.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/speaker.dart';
import 'drill_session.dart';

/// The question, on the first listening card's own sound. "Yes" shows the
/// card; "No" offers another try, and then to turn listening off.
class HearingCheck extends StatefulWidget {
  const HearingCheck({super.key, required this.session, required this.onClose});

  final DrillSession session;
  final VoidCallback onClose;

  @override
  State<HearingCheck> createState() => _HearingCheckState();
}

class _HearingCheckState extends State<HearingCheck> {
  /// Whether "No" was answered, and the volume is asked to be checked.
  bool _unheard = false;

  DrillSession get _session => widget.session;

  void _answered() {
    final settings = AppScope.read(context).settings;
    settings.intros = settings.intros.ended(IntroId.sound, IntroOutcome.done);
  }

  void _heard() {
    AppScope.read(context).haptics.confirm();
    _answered();
    _session.checkedSound();
  }

  void _turnOff() {
    final state = AppScope.read(context);
    final l10n = AppLocalizations.of(context)!;
    state.haptics.tap();
    state.settings.setSkillEnabled(Skill.listening, false);
    _answered();
    showAppSnackBar(context, l10n.drillListeningOff);
    _session.skipSkill();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.read(context);
    final session = _session;
    return DrillFrame(
      skill: Skill.listening,
      deckName: session.deck.deck.name,
      position: session.position,
      total: session.total,
      progress: session.progress,
      onClose: widget.onClose,
      needsSound: true,
      card: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l10n.drillHearQuestion,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        Center(
          child: Speaker(
            onPlay: session.play,
            playing: session.playing,
            size: 72,
            playOnAppear: true,
          ),
        ),
        if (_unheard)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.drillCheckVolume,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
      ],
      actions: _unheard
          ? <Widget>[
              FilledButton(
                key: const ValueKey<String>('hear-retry'),
                style: AppButtonStyles.tall(context),
                onPressed: () {
                  state.haptics.tap();
                  setState(() => _unheard = false);
                  session.play();
                },
                child: Text(l10n.commonRetry, textAlign: TextAlign.center),
              ),
              OutlinedButton(
                key: const ValueKey<String>('hear-off'),
                style: AppButtonStyles.tall(context),
                onPressed: _turnOff,
                child: Text(
                  l10n.drillTurnListeningOff,
                  textAlign: TextAlign.center,
                ),
              ),
            ]
          : <Widget>[
              FilledButton(
                key: const ValueKey<String>('hear-yes'),
                style: AppButtonStyles.tall(context),
                onPressed: _heard,
                child: Text(
                  l10n.onboardingSoundYes,
                  textAlign: TextAlign.center,
                ),
              ),
              OutlinedButton(
                key: const ValueKey<String>('hear-no'),
                style: AppButtonStyles.tall(context),
                onPressed: () {
                  state.haptics.tap();
                  setState(() => _unheard = true);
                },
                child: Text(
                  l10n.onboardingSoundNo,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
    );
  }
}
