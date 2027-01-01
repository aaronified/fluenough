import 'package:flutter/material.dart' hide Card;

import '../../core/scheduling/ask.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/feedback_banner.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/speaker.dart';
import 'choice_parts.dart';
import 'drill_session.dart';
import 'picture_tile.dart';
import 'set_drill.dart';
import 'taught_details.dart';

/// Picture choice (#91, owner 2026-10-30: "A form of Recognition"): the word,
/// shown ([Ask.choosePicture]) or played ([Ask.hearPicture]), and its picture
/// to choose among four of the same deck's, two by two. It records Recognition
/// as soon as one is picked, as the meaning choice does, so it has no schedule
/// of its own. The pictures carry no words until it is answered, so a screen
/// reader hears "Picture 1 of 4" and not the answer ([PictureTile]); then each
/// shows its meaning, and the word's details show as they do after any choice.
/// Build one per card (key it by the card's position).
class PictureChoiceDrill extends StatelessWidget {
  const PictureChoiceDrill({
    super.key,
    required this.session,
    required this.onClose,
  });

  final DrillSession session;
  final VoidCallback onClose;

  bool get _hears => session.ask == Ask.hearPicture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final card = session.item.card;
    final answered = session.picked != null;
    return choiceFrame(
      context,
      session: session,
      onClose: onClose,
      hears: _hears,
      card: <Widget>[
        ...(_hears
            ? heardWord(
                context,
                session: session,
                label: l10n.drillChooseHeardPicture,
              )
            : _wordCard(context, answered)),
        ...answeredSetList(context, session, answered: answered),
      ],
      options: pictureOptions(session),
      wrong: () => FeedbackBanner(
        kind: FeedbackKind.wrong,
        title: l10n.feedbackWrong,
        detail: l10n.feedbackAnswer(card.native),
      ),
    );
  }

  /// The word, as recognition shows it, with its speaker from the start; once
  /// answered, what its lesson showed under it.
  List<Widget> _wordCard(BuildContext context, bool answered) {
    final l10n = AppLocalizations.of(context)!;
    final card = session.item.card;
    return <Widget>[
      ...shownWord(
        context,
        session: session,
        card: card,
        label: l10n.drillChoosePicture,
        lines: readingLines(
          context,
          reading: card.reading,
          ipa: card.ipa,
          target: card.target,
        ),
      ),
      if (session.canPlay)
        Speaker(
          key: const ValueKey<String>('speaker'),
          onPlay: session.play,
          playing: session.playing,
        ),
      if (answered)
        TaughtDetails(
          card: card,
          language: session.deck.language,
          reading: TaughtReading.inReview(session),
          word: false,
        ),
    ];
  }
}
