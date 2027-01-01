import 'dart:async';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/unlocks.dart';
import '../../app/deck_catalog.dart';
import '../../app/routes.dart';
import '../../app/session.dart';
import '../../app/skill.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/private/private_ids.dart' show languageOfId;
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/skill_visuals.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/borrowed_tag.dart';
import '../../ui/widgets/bottom_actions.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/ipa_line.dart';
import '../../ui/widgets/learn_button.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/content_report.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/target_text.dart';
import '../../ui/widgets/whole_words.dart';
import '../../ui/widgets/word_and_meaning.dart';
import 'deck_content.dart';
import 'deck_facts.dart';
import 'passage_preview.dart';
import 'path_model.dart';
import 'path_parts.dart';
import 'unreviewed_notice.dart';
import 'word_mastery.dart';
import 'word_sheet.dart';

/// One deck (#693, owner, 2026-10-20): every one of its words, each with its
/// meaning and where the learner stands with it; the tag chips, which filter
/// the words live; and at the foot Practice and Learn, both acting on the
/// words as the chips leave them. A reading deck lists its passages instead
/// (#98), and every deck ends with its licence, source, voice and id.
///
/// - **A word's row** opens its word sheet, with everything the card has.
///   Inspect, which listed the cards for reviewers, is gone: the sheet has its
///   fields.
/// - **Practice** asks which skills, with All, then drills every word taught
///   in them, due or not; every answer is recorded (#499, ADR-0033).
/// - **Learn** teaches the words in view that are not taught yet by a
///   walkthrough, card by card on the teach card (ADR-0024, #694), with a
///   badge on its corner counting them. The first view of each appends a
///   review-log row, graded 0, so FSRS starts it at the lowest window.
///   Once every word of the deck is taught it is **Relearn**, with no badge:
///   the same walk through them all, writing nothing.
///
/// Built from the `deck-page-and-teach-card` mockup, removed once built (in
/// git history). The tag chips choose the words
/// that carry any of the chosen tags, as a session's tags do.
class DeckDetailPage extends StatefulWidget {
  const DeckDetailPage({
    super.key,
    required this.deckId,
    this.initialTags = const <String>{},
  });

  /// The deck to show, by its id.
  final String deckId;

  /// Tags already chosen, for the gallery and tests.
  final Set<String> initialTags;

  @override
  State<DeckDetailPage> createState() => _DeckDetailPageState();
}

class _DeckDetailPageState extends State<DeckDetailPage> {
  late Set<String> _tags = Set<String>.of(widget.initialTags);

  /// Whether the deck's language is still being read: one language at a
  /// time, a deck of a language not loaded is read when it is opened.
  bool _reading(AppState state) =>
      state.status == CatalogStatus.loading ||
      state.isLanguageReading(languageOfId(widget.deckId));

  @override
  void initState() {
    super.initState();
    unawaited(AppScope.read(context).ensureLoaded(languageOfId(widget.deckId)));
    // A deck written in a script whose font is not on the phone offers the
    // font check, as a course does when it is downloaded.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.read(context);
      final entry = state.deckById(widget.deckId);
      if (entry != null) state.offerFonts(entry.language);
    });
  }

  void _toggle(String tag, bool on) => setState(() {
    _tags = Set<String>.of(_tags);
    on ? _tags.add(tag) : _tags.remove(tag);
  });

  /// Removes a deck the learner added (#22), once they confirm.
  Future<void> _confirmRemove(DeckEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deckRemoveTitle(entry.deck.name)),
        content: Text(l10n.deckRemoveBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deckRemoveConfirm),
          ),
        ],
      ),
    );
    if (remove != true || !mounted) return;
    final state = AppScope.read(context);
    showAppSnackBar(context, l10n.deckRemoved(entry.deck.name));
    await Navigator.of(context).maybePop();
    await state.removeDeck(entry.id);
  }

  /// Practice: asks which of [skills], then drills the words in view in them.
  Future<void> _practise(DeckEntry entry, List<Skill> skills) async {
    final chosen = await showDialog<Set<Skill>>(
      context: context,
      builder: (_) => _PracticeDialog(skills: skills),
    );
    if (chosen == null || !mounted) return;
    await AppNavigator.startDrill(
      context,
      DrillRequest.practice(
        entry.id,
        // Every skill ticked is every skill switched on.
        skills: chosen.length == skills.length ? null : chosen,
        tags: _tags,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final entry = state.deckById(widget.deckId);
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: _reading(state)
            ? Center(
                child: CircularProgressIndicator(
                  semanticsLabel: l10n.commonLoadingDecks,
                ),
              )
            : EmptyState(icon: Icons.style_outlined, title: l10n.deckNotFound),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        state.progress,
        state.settings,
      ]),
      builder: (context, _) {
        final reading = entry.deck.kind == DeckKind.reading;
        // The words the chips leave in view: every one that carries a
        // chosen tag, or all of them with none chosen.
        final words = <Card>[
          if (!reading)
            for (final card in entry.cards)
              if (_tags.isEmpty || card.tags.any(_tags.contains)) card,
        ];
        final answers = state.recentAnswers;
        // Taught status is information only: the badge counts the words in
        // view not taught, Learn walks every one of them, and the label is
        // Relearn once the whole deck, not just the words in view, is taught
        // (owner, 2026-10-31).
        final untaught = state.newToWalk(words);
        final deckUntaught = _tags.isEmpty
            ? untaught
            : state.newToWalk(<Card>[
                for (final w in state.walkCards(<DeckEntry>[entry])) w.card,
              ]);
        final learnRequest = DrillRequest.lesson(
          language: entry.language.code,
          deckId: entry.id,
          tags: _tags,
        );
        final skills = deckSkills(entry, state.settings);
        // A passage is learned through its questions, a lesson of its deck
        // (ADR-0019).
        final hasLesson = reading && state.lessonFor(learnRequest).isNotEmpty;
        final practiceCount = state
            .buildSession(DrillRequest.practice(entry.id, tags: _tags))
            .items
            .length;
        return Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              if (!entry.bundled && !entry.private)
                IconButton(
                  tooltip: l10n.deckRemove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmRemove(entry),
                ),
              ContentReportButton(target: ContentTarget.deck(entry.deck)),
            ],
          ),
          body: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              16,
              0,
              16,
              24,
            ).clearingSystemBar(context),
            children: <Widget>[
              _Header(entry: entry),
              const SizedBox(height: 16),
              if (showsTagFilter(entry) && !reading) ...<Widget>[
                _TagFilter(
                  tags: cardTagsOf(entry),
                  selected: _tags,
                  onChanged: _toggle,
                ),
                const SizedBox(height: 12),
              ],
              if (reading)
                PassagePreview(entry: entry)
              else ...<Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                  child: Text(
                    l10n.deckWordCount(words.length, entry.cards.length),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (words.isEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                      vertical: 24,
                    ),
                    child: Text(
                      l10n.deckNoWordsWithTags,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                for (final (i, card) in words.indexed)
                  _WordRow(
                    first: i == 0,
                    last: i == words.length - 1,
                    card: card,
                    language: entry.language,
                    showReading: state.settings.showRomanisation,
                    mastery: answers.of(card.id),
                    untaught: untaughtSentence(state, card),
                    onTap: () => showWordSheet(
                      context,
                      card: card,
                      language: entry.language,
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              DeckFacts(entry: entry),
            ],
          ),
          bottomNavigationBar: _ActionBar(
            practiceEnabled: practiceCount > 0 && skills.isNotEmpty,
            onPractice: () => _practise(entry, skills),
            untaught: untaught,
            relearn: deckUntaught == 0 && words.isNotEmpty,
            learnEnabled: reading ? hasLesson : words.isNotEmpty,
            note: !reading || practiceCount > 0
                ? null
                : hasLesson
                ? l10n.deckLearnPassageFirst
                : l10n.topicNothingToDrill,
            // Learn runs the learn rule on the words in view not learned
            // yet; with none left to learn it is the walkthrough, a way to
            // look that records nothing.
            onLearn: () => state.lessonFor(learnRequest).isNotEmpty
                ? AppNavigator.startDrill(context, learnRequest)
                : AppNavigator.openWalkthrough(context, <String>[
                    entry.id,
                  ], tags: _tags),
          ),
        );
      },
    );
  }
}

/// The glyph, "Spanish (spa) · Vocabulary", the card count, the name and the
/// description.
class _Header extends StatelessWidget {
  const _Header({required this.entry});

  final DeckEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final language = entry.language;
    final description = entry.deck.description;
    final guide = entry.isScript
        ? AppScope.of(context).scriptGuideFor(language)
        : null;
    final borrowed = AppScope.of(context).borrowedFrom(entry);
    // Only the text is inset: the notice and the Tips button are cards and
    // keep the 16 px edge of the stat tiles below.
    const inset = EdgeInsetsDirectional.symmetric(
      horizontal: AppSizes.textInset,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: inset,
          child: Row(
            children: <Widget>[
              DeckGlyph(glyph: entry.glyph, language: language, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.deckHeaderLine(
                          l10n.languageNameOf(language.code, language.name),
                          language.iso639_3,
                          deckKindLabel(l10n, entry),
                        ),
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      Text(
                        entry.deck.kind == DeckKind.reading
                            ? l10n.deckReadingCount(
                                entry.deck.passages.length,
                                entry.itemCount,
                              )
                            : l10n.commonCardCount(entry.itemCount),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (borrowed != null) ...<Widget>[
                        const SizedBox(height: 4),
                        BorrowedTag(language: borrowed),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: inset,
          child: Semantics(
            header: true,
            child: Text(entry.deck.name, style: theme.textTheme.headlineMedium),
          ),
        ),
        if (description != null && description.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Padding(
            padding: inset,
            child: Text(
              description,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
        if (UnreviewedNotice.appliesTo(entry)) ...<Widget>[
          const SizedBox(height: 12),
          UnreviewedNotice(entry: entry),
        ],
        // How the script works (#30): Tips, as Duolingo's script pages
        // have above their chart.
        if (guide != null) ...<Widget>[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButton),
              // The script's name wraps the label onto two lines at 1.4x,
              // which without this would touch the outline.
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
            ),
            onPressed: () => AppNavigator.openScriptGuide(context, guide.key),
            icon: const Icon(Icons.lightbulb_outline),
            label: Text(
              l10n.deckScriptTips(guide.name),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}

/// A chip per card tag. They filter the words below live: a word shows while
/// it carries any chosen tag, and with none chosen every word shows.
class _TagFilter extends StatelessWidget {
  const _TagFilter({
    required this.tags,
    required this.selected,
    required this.onChanged,
  });

  final List<String> tags;
  final Set<String> selected;
  final void Function(String tag, bool on) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.deckTagsLabel,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final tag in tags)
              FilterChip(
                label: Text(tag),
                selected: selected.contains(tag),
                onSelected: (on) => onChanged(tag, on),
              ),
          ],
        ),
      ),
    );
  }
}

/// A word's row: the word and its reading, its meaning and, under the
/// meaning, where the learner stands with it. Opens the word sheet.
///
/// The rows are drawn as one group (wiki/Design-Language.md), each with its own
/// part of it rather than in a [GroupedList], so that a long deck's rows are
/// still built only as they come into view.
class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.first,
    required this.last,
    required this.card,
    required this.language,
    required this.showReading,
    required this.mastery,
    required this.untaught,
    required this.onTap,
  });

  final bool first;
  final bool last;
  final Card card;
  final LanguageInfo language;
  final bool showReading;
  final Mastery mastery;
  final UntaughtSentence? untaught;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = readingLines(
      context,
      reading: card.reading,
      ipa: card.ipa,
      target: card.target,
      showReading: showReading,
    );
    final reading = lines.reading;
    const corner = Radius.circular(AppRadii.group);
    return Padding(
      padding: EdgeInsetsDirectional.only(top: first ? 0 : 2),
      child: Semantics(
        hint: l10n.unitOpenWord,
        child: MergeSemantics(
          child: Material(
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: first ? corner : Radius.zero,
                bottom: last ? corner : Radius.zero,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: WordAndMeaning(
                  word: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TargetText(
                        card.target,
                        language: language,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        textAlign: listTextAlign(context),
                        card: card,
                      ),
                      if (reading != null)
                        ReadingText(
                          reading,
                          swapped: lines.swapped,
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  meaning: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: <Widget>[
                      WholeWords(
                        child: Text(
                          card.native,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      MasteryChip(mastery: mastery, untaught: untaught),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two buttons at the foot, side by side: Practice and Learn, which
/// becomes Relearn once every word in view is taught.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.practiceEnabled,
    required this.onPractice,
    required this.untaught,
    required this.relearn,
    required this.learnEnabled,
    required this.onLearn,
    this.note,
  });

  final bool practiceEnabled;
  final VoidCallback onPractice;

  /// How many words in view are not taught yet: the badge on Learn.
  final int untaught;
  final bool relearn;
  final bool learnEnabled;

  /// Learn and Relearn walk the words in view, card by card.
  final VoidCallback onLearn;

  /// A line under the buttons saying what opens one that is off (#2490).
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(AppSizes.primaryButton),
    );
    // The badge starts 12 px in from the button's end and grows outwards,
    // into the page's 16 px margin: three digits, or two at 1.4x text, would
    // reach the edge of the screen. Whatever it has beyond 8 px of that
    // margin moves it further in (left to right only: the other way it
    // already grows inwards). 11 is the badge's text size, 0.62 a digit's
    // share of it at the widest, 8 the badge's own padding.
    final count = formatCount(context, untaught);
    final badgeWidth =
        MediaQuery.textScalerOf(context).scale(11) * 0.62 * count.length + 8;
    final inward = (badgeWidth - 20).clamp(0.0, 48.0);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final learn = Badge(
      isLabelVisible: untaught > 0,
      offset: Offset(ltr ? 4 - inward : -4, -4),
      backgroundColor: scheme.error,
      textColor: scheme.onError,
      label: Text(count, semanticsLabel: l10n.deckLearnBadge(untaught)),
      child: LearnButton(
        relearn: relearn,
        onPressed: learnEnabled ? onLearn : null,
      ),
    );
    final buttons = Row(
      spacing: 12,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: FilledButton.tonal(
            style: style,
            onPressed: practiceEnabled ? onPractice : null,
            child: Text(l10n.deckPractice),
          ),
        ),
        // Learn gets the larger share, so "Relearn" is never cut off at 1.4x.
        Expanded(flex: 3, child: learn),
      ],
    );
    final line = note;
    return BottomActions(
      child: line == null
          ? buttons
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                buttons,
                const SizedBox(height: 6),
                Text(
                  line,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
    );
  }
}

/// Practice's popup: the skills the deck offers, each ticked, with All on
/// top. Pops the ticked set, or null on Cancel.
class _PracticeDialog extends StatefulWidget {
  const _PracticeDialog({required this.skills});

  final List<Skill> skills;

  @override
  State<_PracticeDialog> createState() => _PracticeDialogState();
}

class _PracticeDialogState extends State<_PracticeDialog> {
  late final Set<Skill> _on = Set<Skill>.of(widget.skills);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final all = _on.length == widget.skills.length;
    return AlertDialog(
      title: Text(l10n.deckPracticeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.deckPracticeBody,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: all,
              onChanged: (on) => setState(() {
                _on.clear();
                if (on ?? false) {
                  _on.addAll(widget.skills);
                }
              }),
              title: Text(
                l10n.deckPracticeAll,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(height: 1),
            for (final skill in widget.skills)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _on.contains(skill),
                onChanged: (on) => setState(() {
                  (on ?? false) ? _on.add(skill) : _on.remove(skill);
                }),
                title: Text(skill.label(l10n)),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: _on.isEmpty
              ? null
              : () => Navigator.of(context).pop(Set<Skill>.of(_on)),
          child: Text(l10n.deckPracticeStart),
        ),
      ],
    );
  }
}
