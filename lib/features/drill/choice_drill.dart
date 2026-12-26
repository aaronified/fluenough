import 'package:flutter/material.dart' hide Card;

import '../../app/settings.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/scheduling/ask.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/card_picture.dart';
import '../../ui/widgets/drill_frame.dart';
import '../../ui/widgets/feedback_banner.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/reading_first.dart';
import '../../ui/widgets/speaker.dart';
import '../../ui/widgets/target_text.dart';
import '../../ui/widgets/whole_words.dart';
import '../../ui/theme.dart';
import 'cant_now.dart';
import 'choice_tile.dart';
import 'drill_session.dart';
import 'going_on.dart';
import 'picture_tile.dart';
import 'rule_forms.dart';
import 'set_drill.dart';
import 'taught_details.dart';
import '../decks/ipa_info_dot.dart';

/// Multiple choice (ADR-0024), recorded as soon as an option is picked:
///
/// - [Ask.chooseMeaning]: the word, and its meaning to choose. Recognition.
/// - [Ask.chooseWord]: the meaning, and its word to choose. Production.
/// - [Ask.hearAndChoose]: the word played, and the word to choose.
///   Listening, in script practice.
/// - [Ask.hearMeaning]: the word played, and its meaning to choose. Hear
///   (ADR-0034).
/// - [Ask.chooseFormMeaning]: a rules table's form with its reading, as a
///   word is shown, and its meaning to choose among those of the same
///   word's forms. Grammar understood (DECK-FORMAT.md, Rules decks).
/// - [Ask.chooseForm]: a rules table's word and the meaning to express, and
///   the form to choose among the same word's, with their readings. Grammar
///   produced (DECK-FORMAT.md, Rules decks).
///
/// Words to choose show their reading first until the script is expected
/// of the learner, as typed answers start in Latin letters then. The word
/// has its speaker from the start when it is shown, and once answered when
/// it is chosen. Once answered, the card shows what the word's lesson showed
/// ([TaughtDetails]). Build one per card (key it by the card's position).
class ChoiceDrill extends StatelessWidget {
  const ChoiceDrill({super.key, required this.session, required this.onClose});

  final DrillSession session;
  final VoidCallback onClose;

  bool get _hears =>
      session.ask == Ask.hearAndChoose || session.ask == Ask.hearMeaning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final card = session.item.card;
    final language = session.deck.language;
    final ask = session.ask;
    final picked = session.picked;
    final answered = picked != null;
    final right = picked != null && session.isRight(picked);
    // The word as the card shows it, in the learner's script.
    final answer = shownTarget(context, card, language);

    return DrillFrame(
      skill: session.skill,
      deckName: session.deck.deck.name,
      position: session.position,
      total: session.total,
      report: ContentTarget.card(
        card.id,
        deck: session.deck.deck,
        listsOptions: true,
      ),
      progress: session.progress,
      onClose: onClose,
      needsSound: _hears && !answered,
      going: goingOn(session, answered: answered),
      choicesBelow: true,
      card: <Widget>[
        ...switch (ask) {
          Ask.chooseMeaning || Ask.chooseFormMeaning => _meaningCard(
            context,
            card,
            language,
            answered,
          ),
          Ask.hearAndChoose ||
          Ask.hearMeaning => _heardCard(context, card, language, answered),
          _ => _wordCard(context, card, language, answered),
        },
        ...answeredSetList(context, session, answered: answered),
        ...answeredRuleForms(context, session, answered: answered),
      ],
      belowCard: <Widget>[
        Semantics(
          container: true,
          label: l10n.drillOptionsGroup,
          // The signs of a choice of signs are pictures, two by two, as a
          // picture choice's are (ADR-0056).
          child: !ask.choosesMeaning && card.isSign
              ? _signOptions(answered: answered, picked: picked)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Answered, only the right option and, when the learner chose
                    // wrong, the one they chose, marked wrong (owner, 2026-10-31,
                    // doubt 13); the others are not shown.
                    for (final (place, option) in <Card>[
                      for (final option in session.options)
                        if (!answered ||
                            session.isRight(option) ||
                            picked.id == option.id)
                          option,
                    ].indexed) ...[
                      if (place > 0) const SizedBox(height: 10),
                      ChoiceTile(
                        right: answered && session.isRight(option),
                        chosen: picked?.id == option.id,
                        answered: answered,
                        onTap: () => session.pick(option),
                        label: (style) => ask == Ask.hearMeaning
                            ? _OptionMeaning(card: option, style: style)
                            : ask.choosesMeaning
                            ? WholeWords(
                                child: Text(option.native, style: style),
                              )
                            : _OptionWord(
                                card: option,
                                language: language,
                                readingFirst:
                                    !session.expectsScript &&
                                    !session.hidesReading(option),
                                style: style,
                              ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
      feedback: !answered
          ? null
          : alreadyAnswered(context, session) ??
                (right
                    ? FeedbackBanner(
                        kind: FeedbackKind.correct,
                        title: l10n.feedbackCorrect,
                      )
                    : FeedbackBanner(
                        kind: FeedbackKind.wrong,
                        title: l10n.feedbackWrong,
                        // A sign's FSW text is never shown: its meaning is
                        // the answer, and its picture is on the card.
                        detail: l10n.feedbackAnswer(
                          card.isSign
                              ? card.native
                              : ask.choosesMeaning
                              ? ask.optionOf(card)
                              : answer.text,
                        ),
                        quotes: <String>[
                          if (!ask.choosesMeaning && !card.isSign) answer.text,
                        ],
                        language: ask.choosesMeaning ? null : answer.language,
                      )),
      // Nothing is left to do once answered: going on is the swipe and the
      // chevron.
      actions: answered
          ? const <Widget>[]
          : <Widget>[if (_hears) CantNowButton(session: session)],
    );
  }

  /// The options of a choice of signs: four sign pictures, two by two, with
  /// nothing written until it is answered ([PictureTile]).
  Widget _signOptions({required bool answered, required Card? picked}) {
    final options = session.options;
    final shown = <int>[
      for (var i = 0; i < options.length; i++)
        if (!answered ||
            session.isRight(options[i]) ||
            picked?.id == options[i].id)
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

  /// The word, as recognition shows it; once answered, its meaning.
  List<Widget> _meaningCard(
    BuildContext context,
    Card card,
    LanguageInfo language,
    bool answered,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A letter's sound is its meaning: how it is read and its voice wait for
    // the answer (#2392).
    final hidden = session.hidesReading(card);
    final lines = readingLines(
      context,
      reading: hidden ? null : card.reading,
      ipa: hidden ? null : card.ipa,
      target: card.target,
    );
    final reading = lines.reading;
    return <Widget>[
      Text(
        l10n.drillChooseMeaning,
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
      // From the start: the word is shown anyway.
      if (!hidden) ?_speaker(),
      // The word is on the card already: what its lesson showed under it.
      if (answered)
        TaughtDetails(
          card: card,
          language: language,
          reading: TaughtReading.inReview(session),
          word: false,
        ),
    ];
  }

  /// The word's speaker, where the phone has a voice. Keyed, so that what
  /// comes after it does not make it play again.
  Widget? _speaker() => session.canPlay
      ? Speaker(
          key: const ValueKey<String>('speaker'),
          onPlay: session.play,
          playing: session.playing,
        )
      : null;

  /// The meaning, after its word for a rules table's form; once answered,
  /// the word.
  List<Widget> _wordCard(
    BuildContext context,
    Card card,
    LanguageInfo language,
    bool answered,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final prompt = session.ask.promptOf(card, session.item.mode);
    return <Widget>[
      Text(
        session.ask == Ask.chooseForm
            ? l10n.drillChooseForm
            : l10n.drillChooseWord(
                l10n.languageNameOf(language.code, language.name),
              ),
        textAlign: TextAlign.center,
        style: theme.textTheme.labelLarge!.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      if (card.hasPicture) CardPicture(card, size: 88),
      Text(
        prompt,
        textAlign: TextAlign.center,
        style: theme.textTheme.promptOf(prompt),
      ),
      // Only once answered: hearing the word would give the answer away.
      // The meaning is the prompt above.
      if (answered)
        TaughtDetails(
          card: card,
          language: language,
          reading: TaughtReading.inReview(session),
          wordSize: 28,
          wordColor: scheme.primary,
          meaning: false,
          between: _speaker(),
        ),
    ];
  }

  /// The play button and Slower; once answered, the meaning.
  List<Widget> _heardCard(
    BuildContext context,
    Card card,
    LanguageInfo language,
    bool answered,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slower = session.slower;
    return <Widget>[
      Speaker(onPlay: session.play, playing: session.playing, size: 136),
      Text(
        session.ask == Ask.hearMeaning
            ? l10n.drillChooseHeardMeaning
            : l10n.drillChooseHeard,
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
      if (answered)
        TaughtDetails(
          card: card,
          language: language,
          reading: TaughtReading.inReview(session),
          wordSize: 28,
          wordColor: scheme.primary,
        ),
    ];
  }
}

/// A word to choose: in its script, with its reading under it while the
/// script is not expected of the learner (#2476).
class _OptionWord extends StatelessWidget {
  const _OptionWord({
    required this.card,
    required this.language,
    required this.readingFirst,
    required this.style,
  });

  final Card card;
  final LanguageInfo language;
  final bool readingFirst;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final lines = readingLines(
      context,
      reading: card.reading,
      ipa: readingFirst ? card.ipa : null,
      target: card.target,
      showReading: readingFirst,
    );
    final reading = lines.reading;
    final word = TargetText(
      card.target,
      // An option may come from a deck written first in another script.
      language: cardLanguage(context, card, language),
      fontSize: style.fontSize! + 4,
      color: style.color,
      textAlign: TextAlign.start,
      card: card,
    );
    if (reading == null) return word;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        word,
        ReadingText(
          reading,
          swapped: lines.swapped,
          style: style.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

/// A meaning Hear offers, with its picture where the word has one
/// (ADR-0034).
class _OptionMeaning extends StatelessWidget {
  const _OptionMeaning({required this.card, required this.style});

  final Card card;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final meaning = WholeWords(child: Text(card.native, style: style));
    if (!card.hasPicture) return meaning;
    return Row(
      children: <Widget>[
        CardPicture(card, size: 32),
        const SizedBox(width: 12),
        Expanded(child: meaning),
      ],
    );
  }
}
