import 'dart:async';

import 'package:flutter/material.dart' hide Card;

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_catalog.dart';
import '../../app/routes.dart';
import '../../app/shell_tab.dart';
import '../../app/unlocks.dart';
import '../../core/dictionary/dictionary_entry.dart';
import '../../core/dictionary/dictionary_standing.dart';
import '../../core/dictionary/form_tags.dart';
import '../../core/dictionary/pack_reader.dart';
import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/progress/recent_answers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../review/review_sheets.dart' show CardFace;
import '../../ui/theme.dart';
import '../../ui/widgets/system_bar.dart';
import '../../ui/widgets/content_report.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/target_text.dart';
import 'words_parts.dart';
import 'words_text.dart';
import '../../ui/widgets/fit_title.dart';

/// Which entry of which dictionary to open, and the inflected form the
/// learner typed to reach it, if any.
class DictionaryEntryRequest {
  const DictionaryEntryRequest({
    required this.language,
    required this.number,
    this.form,
  });

  final String language;
  final int number;
  final String? form;
}

/// One word of the dictionary: its meanings, examples, forms and origin, the
/// learner's standing with it, and where the words come from
/// (docs/mockups/dictionary.md, screen 3).
class DictionaryEntryPage extends StatefulWidget {
  const DictionaryEntryPage({super.key, required this.request});

  final DictionaryEntryRequest request;

  @override
  State<DictionaryEntryPage> createState() => _DictionaryEntryPageState();
}

class _Loaded {
  const _Loaded(this.reader, this.entry, this.notice, this.version);

  final DictionaryPackReader reader;
  final DictionaryEntry entry;
  final String? notice;
  final String? version;
}

class _DictionaryEntryPageState extends State<DictionaryEntryPage> {
  Future<_Loaded?>? _loaded;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loaded ??= _load(AppScope.read(context));
  }

  Future<_Loaded?> _load(AppState state) async {
    final service = state.dictionaries;
    try {
      unawaited(state.ensureLoaded(widget.request.language));
      final reader = await service.reader(widget.request.language);
      if (reader == null) return null;
      final entry = await reader.entry(widget.request.number);
      final notice = await reader.notice();
      return _Loaded(
        reader,
        entry,
        notice,
        service.installedOf(widget.request.language)?.version,
      );
    } on Object catch (e) {
      state.log.warning('Dictionary: opening an entry failed: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<_Loaded?>(
      future: _loaded,
      builder: (context, snapshot) {
        final loaded = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.wordsOpening,
              ),
            ),
          );
        }
        if (loaded == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.menu_book_outlined,
              title: l10n.wordsEntryNotFound,
            ),
          );
        }
        return _EntryView(request: widget.request, loaded: loaded);
      },
    );
  }
}

class _EntryView extends StatefulWidget {
  const _EntryView({required this.request, required this.loaded});

  final DictionaryEntryRequest request;
  final _Loaded loaded;

  @override
  State<_EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<_EntryView> {
  DictionaryEntryRequest get request => widget.request;
  _Loaded get loaded => widget.loaded;
  DictionaryEntry get entry => loaded.entry;

  DictionaryStanding? _standing;
  String? _standingKey;
  bool _allCards = false;
  static const int _shownCards = 5;

  /// The learner's standing with the words of the decks, worked out again
  /// only when the answers or the decks change, not on each build.
  DictionaryStanding _standingOf(AppState state) {
    final decks = state.decksOf(request.language);
    final key = '${state.progress.log.length}/${decks.length}';
    if (_standing == null || key != _standingKey) {
      _standingKey = key;
      _standing = DictionaryStanding([
        for (final deck in decks) ...deck.cards,
      ], state.recentAnswers);
    }
    return _standing!;
  }

  Future<void> _openRelated(BuildContext context, String word) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final state = AppScope.read(context);
    try {
      final found = await loaded.reader.byHeadword(word);
      if (!context.mounted) return;
      if (found.isEmpty) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.wordsEntryRelatedMissing(word))),
        );
        return;
      }
      unawaited(
        AppNavigator.openDictionaryEntry(
          context,
          request.language,
          found.first.number,
        ),
      );
    } on Object catch (e) {
      state.log.warning('Dictionary: opening a related word failed: $e');
    }
  }

  /// The credit Tatoeba's licence asks for under one of its sentences: who
  /// wrote it, who translated it, and a link to the sentence.
  Widget _tatoebaCredit(BuildContext context, DictionaryExample e) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final url = e.id == null
        ? null
        : loaded.reader.manifest.sources['t']?.sentenceFor(e.id!);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: <Widget>[
          Text(
            e.by == null
                ? l10n.wordsEntryTatoeba
                : l10n.wordsEntryTatoebaBy(e.by!),
            style: style,
          ),
          if (e.translationBy != null)
            Text(
              l10n.wordsEntryTatoebaTranslation(e.translationBy!),
              style: style,
            ),
          if (url != null)
            TextButton(
              onPressed: () =>
                  AppScope.read(context).links.open(url.toString()),
              child: Text(l10n.wordsEntrySentenceLink),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final info = state.languageByCode(request.language);
    final manifest = loaded.reader.manifest;
    final standing = _standingOf(state);
    final level = standing.ofEntry(entry);
    final inDecks = standing.cardsContaining(entry);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final sound = <String>[
      ?entry.reading,
      if (entry.ipa != null) '/${entry.ipa}/',
      ?entry.narrowIpa,
    ].join(l10n.commonListSeparator);
    final wiktionary = manifest.sources['w']?.pageFor(entry.headword);
    final form = request.form;
    final typed = form == null
        ? null
        : entry.forms.where((f) => f.form == form).firstOrNull;

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsetsDirectional.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );

    Widget chips(List<String> words) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        for (final w in words)
          ActionChip(label: Text(w), onPressed: () => _openRelated(context, w)),
      ],
    );

    Widget example(DictionaryExample e) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Container(
        padding: const EdgeInsetsDirectional.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (info == null)
              Text(e.text, style: theme.textTheme.bodyLarge)
            else
              TargetText(
                e.text,
                language: info,
                fontSize: 17,
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.start,
              ),
            if (e.translation.isNotEmpty) Text(e.translation, style: muted),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: FitTitle(
          l10n.wordsEntryTitle,
          style: theme.textTheme.titleMedium,
        ),
        actions: <Widget>[
          ContentReportButton(
            target: ContentTarget(
              subject: ContentSubject.entry,
              id:
                  '${request.language}/${entry.id}'
                  '${loaded.version == null ? '' : '@${loaded.version}'}',
              pair: languagePair(
                request.language,
                state.courseNative(request.language),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          20,
          0,
          20,
          32,
        ).clearingSystemBar(context),
        children: <Widget>[
          if (form != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: Text(
                typed == null || shownFormTags(typed.tags).isEmpty
                    ? l10n.wordsEntryFormNote(form)
                    : l10n.wordsEntryFormNoteTags(
                        form,
                        shownFormTags(typed.tags)
                            .join(l10n.commonListSeparator),
                      ),
                style: muted,
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: info == null
                      ? Text(
                          entry.headword,
                          style: theme.textTheme.headlineLarge,
                        )
                      : TargetText(
                          entry.headword,
                          language: info,
                          fontSize: 34,
                          textAlign: TextAlign.start,
                        ),
                ),
              ),
              if (info != null && state.hasVoice(info))
                IconButton(
                  tooltip: l10n.wordsEntrySpeak,
                  icon: const Icon(Icons.volume_up_outlined),
                  onPressed: () => state.speak(entry.headword, info),
                ),
            ],
          ),
          if (entry.otherForms.isNotEmpty)
            Text(
              entry.otherForms.join(l10n.commonListSeparator),
              style: theme.textTheme.titleMedium,
            ),
          if (sound.isNotEmpty)
            Semantics(
              label: l10n.wordsEntrySound(sound),
              excludeSemantics: true,
              child: Text(sound, style: muted),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(posLine(l10n, entry.pos, entry.gender), style: muted),
              if (level != null)
                level == MasteryLevel.fresh && !standing.hasWordCard(entry)
                    ? const InDecksNewPill()
                    : StatusPill(level: level),
            ],
          ),
          if (entry.senses.isNotEmpty)
            section(l10n.wordsEntryMeanings, <Widget>[
              for (final (i, sense) in entry.senses.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${i + 1}. ${sense.gloss}',
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (sense.tags.isNotEmpty)
                        Text(
                          sense.tags.join(l10n.commonListSeparator),
                          style: muted,
                        ),
                      if (sense.synonyms.isNotEmpty)
                        Text(
                          l10n.wordsEntrySynonyms(
                            sense.synonyms.join(l10n.commonListSeparator),
                          ),
                          style: muted,
                        ),
                      for (final e in sense.examples)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(top: 8),
                          child: example(e),
                        ),
                    ],
                  ),
                ),
            ]),
          section(l10n.wordsEntryInDecks, <Widget>[
            if (inDecks.isEmpty) ...<Widget>[
              Text(l10n.wordsEntryNoCards, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              Text(l10n.wordsEntryNoCardsHint, style: muted),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  AppNavigator.selectTab(context, ShellTab.decks);
                },
                child: Text(
                  l10n.wordsEntryOpenCourse(
                    l10n.languageNameOf(
                      request.language,
                      info?.name ?? request.language,
                    ),
                  ),
                ),
              ),
            ] else ...<Widget>[
              for (final (i, found)
                  in (_allCards ? inDecks : inDecks.take(_shownCards).toList())
                      .indexed) ...<Widget>[
                if (i == 0 || found.fit != inDecks[i - 1].fit)
                  Padding(
                    padding: EdgeInsetsDirectional.only(top: i == 0 ? 0 : 8),
                    child: Semantics(
                      header: true,
                      child: Text(switch (found.fit) {
                        CardFit.word => l10n.wordsGroupWords,
                        CardFit.phrase => l10n.wordsGroupPhrases,
                        CardFit.sentence => l10n.wordsGroupSentences,
                      }, style: muted),
                    ),
                  ),
                _CardRow(
                  card: found.card,
                  fit: found.fit,
                  word: entry.headword,
                  deck: state.deckById(found.card.deckId),
                ),
              ],
              if (inDecks.length > _shownCards)
                TextButton(
                  onPressed: () => setState(() => _allCards = !_allCards),
                  child: Text(
                    _allCards
                        ? l10n.wordsEntryShowFewer
                        : l10n.wordsEntryShowAll(
                            wordCount(l10n, inDecks.length),
                          ),
                  ),
                ),
              Text(
                l10n.wordsEntryCardCount(
                  inDecks.length,
                  wordCount(l10n, inDecks.length),
                ),
                style: muted,
              ),
            ],
          ]),
          if (entry.examples.isNotEmpty)
            section(l10n.wordsEntryExamples, <Widget>[
              for (final e in entry.examples)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    example(e),
                    if (e.source == 't') _tatoebaCredit(context, e),
                  ],
                ),
            ]),
          if (entry.forms.isNotEmpty)
            section(l10n.wordsEntryForms, <Widget>[
              for (final f in entry.forms)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: info == null
                            ? Text(f.form)
                            : TargetText(
                                f.form,
                                language: info,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                textAlign: TextAlign.start,
                              ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          shownFormTags(f.tags).join(l10n.commonListSeparator),
                          style: muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
          if (entry.etymology != null)
            section(l10n.wordsEntryOrigin, <Widget>[Text(entry.etymology!)]),
          if (entry.related.isNotEmpty)
            section(l10n.wordsEntryRelated, <Widget>[chips(entry.related)]),
          if (entry.derived.isNotEmpty)
            section(l10n.wordsEntryDerived, <Widget>[chips(entry.derived)]),
          if (entry.antonyms.isNotEmpty)
            section(l10n.wordsEntryOpposites, <Widget>[chips(entry.antonyms)]),
          section(l10n.wordsEntrySources, <Widget>[
            if (sourceLine(l10n, manifest.sources) case final line?)
              Text(line, style: muted),
            if (wiktionary != null)
              TextButton.icon(
                onPressed: () => state.links.open(wiktionary.toString()),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.wordsEntryViewOriginal),
              ),
            if (loaded.notice != null)
              ExpansionTile(
                title: Text(l10n.wordsEntryNotice),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsetsDirectional.only(bottom: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[Text(loaded.notice!, style: muted)],
              ),
          ]),
        ],
      ),
    );
  }
}

/// A deck card that is, or holds, the entry's word: its text with the word
/// in bold, its meaning, and the deck and how it has the word. Opens the card.
class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.card,
    required this.fit,
    required this.word,
    required this.deck,
  });

  final Card card;
  final CardFit fit;
  final String word;
  final DeckEntry? deck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final deckName = deck?.deck.name ?? card.deckId;
    final fitName = deck?.deck.genre == 'culture'
        ? l10n.wordsCardFitCulture
        : switch (fit) {
            CardFit.word => l10n.wordsCardFitWord,
            CardFit.phrase => l10n.wordsCardFitPhrase,
            CardFit.sentence => l10n.wordsCardFitSentence,
          };
    final text = card.target;
    final spans = DictionaryStanding.wordSpansIn(text, word);
    final style = theme.textTheme.bodyLarge!;
    final bold = style.copyWith(fontWeight: FontWeight.w700);
    return Semantics(
      button: deck != null,
      excludeSemantics: true,
      label: l10n.wordsCardRow(text, deckName),
      child: InkWell(
        onTap: deck == null ? null : () => _open(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // The word's own tokens are bold, never letters inside others.
              if (spans.isNotEmpty)
                Text.rich(
                  TextSpan(
                    style: style,
                    children: <InlineSpan>[
                      TextSpan(text: text.substring(0, spans.first.start)),
                      for (final (i, span) in spans.indexed) ...<InlineSpan>[
                        if (i > 0)
                          TextSpan(
                            text: text.substring(spans[i - 1].end, span.start),
                          ),
                        TextSpan(
                          text: text.substring(span.start, span.end),
                          style: bold,
                        ),
                      ],
                      TextSpan(text: text.substring(spans.last.end)),
                    ],
                  ),
                )
              else
                Text(text, style: style),
              Text(card.native, style: theme.textTheme.bodyMedium),
              Text(l10n.wordsCardMeta(fitName, deckName), style: muted),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final entry = deck!;
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CardFace(card: card, language: entry.language),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(sheet).pop();
                  AppNavigator.openDeck(context, entry.id);
                },
                child: Text(l10n.wordsCardOpenDeck),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
