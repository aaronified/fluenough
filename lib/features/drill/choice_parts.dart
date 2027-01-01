import 'package:flutter/material.dart' hide Card;

import '../../app/settings.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/drill_frame.dart';
import '../../ui/widgets/feedback_banner.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/reading_first.dart';
import '../../ui/widgets/speaker.dart';
import '../../ui/widgets/target_text.dart';
import '../decks/ipa_info_dot.dart';
import 'drill_session.dart';
import 'going_on.dart';
import 'picture_tile.dart';
import 'taught_details.dart';

// What the choice drills share (`ChoiceDrill`, `PictureChoiceDrill`): the
// frame, the word shown, the word heard and the pictures to choose among.

/// The frame of a choice drill on [session]'s card: [card] in the card, the
/// options in [options] under it, and once answered the feedback, which is
/// [wrong] for a wrong answer. [hears] is whether the word is played, not
/// shown.
Widget choiceFrame(
  BuildContext context, {
  required DrillSession session,
  required VoidCallback onClose,
  required bool hears,
  required List<Widget> card,
  required Widget options,
  required FeedbackBanner Function() wrong,
  List<Widget> actions = const <Widget>[],
}) {
  final l10n = AppLocalizations.of(context)!;
  final picked = session.picked;
  final answered = picked != null;
  final right = picked != null && session.isRight(picked);
  return DrillFrame(
    skill: session.skill,
    deckName: session.deck.deck.name,
    position: session.position,
    total: session.total,
    report: ContentTarget.card(
      session.item.card.id,
      deck: session.deck.deck,
      listsOptions: true,
    ),
    progress: session.progress,
    onClose: onClose,
    needsSound: hears && !answered,
    going: goingOn(session, answered: answered),
    choicesBelow: true,
    card: card,
    belowCard: <Widget>[
      Semantics(container: true, label: l10n.drillOptionsGroup, child: options),
    ],
    feedback: !answered
        ? null
        : alreadyAnswered(context, session) ??
              (right
                  ? FeedbackBanner(
                      kind: FeedbackKind.correct,
                      title: l10n.feedbackCorrect,
                    )
                  : wrong()),
    actions: actions,
  );
}

/// The pictures to choose among, two by two ([PictureTile]): every option
/// until it is answered, then the right one and, when the learner chose
/// wrong, the one they chose (owner, 2026-10-31, doubt 13).
Widget pictureOptions(DrillSession session) {
  final options = session.options;
  final picked = session.picked;
  final answered = picked != null;
  final shown = <int>[
    for (var i = 0; i < options.length; i++)
      if (!answered ||
          session.isRight(options[i]) ||
          picked.id == options[i].id)
        i,
  ];
  Widget tile(int place) => Expanded(
    child: place >= 0 && place < options.length
        ? PictureTile(
            card: options[place],
            number: place + 1,
            total: options.length,
            right: answered && session.isRight(options[place]),
            chosen: picked?.id == options[place].id,
            answered: answered,
            onTap: () => session.pick(options[place]),
          )
        : const SizedBox.shrink(),
  );
  return Column(
    children: <Widget>[
      for (var row = 0; row < shown.length; row += 2) ...<Widget>[
        if (row > 0) const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              tile(shown[row]),
              const SizedBox(width: 12),
              tile(row + 1 < shown.length ? shown[row + 1] : -1),
            ],
          ),
        ),
      ],
    ],
  );
}

/// What is asked ([label]), then [card]'s word as recognition shows it: its
/// reading first while [session] reads first, else the word with its reading
/// under it, then how it is said. [lines] are the reading and the IPA to
/// show ([readingLines]).
List<Widget> shownWord(
  BuildContext context, {
  required DrillSession session,
  required Card card,
  required String label,
  required ({String? reading, String? ipa, bool swapped}) lines,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final language = session.deck.language;
  final reading = lines.reading;
  return <Widget>[
    Text(
      label,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelLarge!.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    if (reading != null && session.readsFirst)
      ReadingFirst(
        reading: reading,
        target: card.target,
        card: card,
        language: language,
        fontSize: 48,
        ipaFont: lines.swapped,
        readingWrapper: (r) =>
            ReadingWithInfo(reading: r, card: card, swapped: lines.swapped),
      )
    else ...<Widget>[
      TargetText.hero(card.target, language: language, card: card),
      if (reading != null)
        ReadingWithInfo(
          swapped: lines.swapped,
          card: card,
          reading: ReadingText(
            reading,
            swapped: lines.swapped,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge!.copyWith(
              fontSize: 18,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
    ],
    // How it is said: the word is shown, so this gives nothing away.
    if (lines.ipa case final ipa?) IpaWithInfo(ipa, card: card, fontSize: 16),
  ];
}

/// The card of a word that is played: the play button, what is asked
/// ([label]) and Slower; once answered, the word and its details.
List<Widget> heardWord(
  BuildContext context, {
  required DrillSession session,
  required String label,
}) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final slower = session.slower;
  return <Widget>[
    Speaker(onPlay: session.play, playing: session.playing, size: 136),
    Text(
      label,
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium!.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    FilterChip(
      label: Text(l10n.drillSlower(SettingsNotifier.slowerFactor)),
      selected: slower,
      onSelected: (_) => session.toggleSlower(),
      showCheckmark: false,
      shape: const StadiumBorder(),
      side: slower
          ? BorderSide(color: scheme.secondaryContainer)
          : BorderSide(color: scheme.outline),
      labelStyle: theme.textTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.w600,
        color: slower ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
      ),
    ),
    if (session.picked != null)
      TaughtDetails(
        card: session.item.card,
        language: session.deck.language,
        reading: TaughtReading.inReview(session),
        wordSize: 28,
        wordColor: scheme.primary,
      ),
  ];
}
