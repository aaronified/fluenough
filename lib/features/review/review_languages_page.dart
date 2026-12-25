import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/routes.dart';
import '../../core/review/review_pairs.dart';
import '../../core/review/review_quorum.dart' show ReviewerTier;
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/script_name.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/page_parts.dart';
import '../../ui/widgets/system_bar.dart';
import '../downloads/download_text.dart';
import '../downloads/language_download_row.dart';
import '../settings/settings_controls.dart';
import 'review_waiting.dart';
import 'reviewer_key_sheet.dart' show reviewerTierLabel;
import '../../app/language_directory_loader.dart';

/// Opens Languages you review.
Future<void> showReviewLanguages(BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/review-languages'),
        builder: (_) => const ReviewLanguagesPage(),
      ),
    );

/// What a reviewer's page says while no language to review is chosen: to
/// choose one first, with a button that opens Languages you review.
class NoReviewLanguages extends StatelessWidget {
  const NoReviewLanguages({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.translate_outlined,
      title: l10n.reviewWaitingNoLanguages,
      action: FilledButton(
        onPressed: () => showReviewLanguages(context),
        child: Text(l10n.reviewWaitingChoose),
      ),
    );
  }
}

/// Languages you review (#462): the courses in the deck index, a language
/// and the one it is taught from, such as "Bengali from English",
/// downloaded or not. A course is listed only when the reviewer knows both
/// languages and reads both scripts, as an info button explains; the others
/// are hidden. A course already ticked stays listed even when it no longer
/// qualifies, with the reason, so that it can be unticked. Ticking a course whose decks are not on the phone offers their
/// download, for reviewing only: the language is not learned, so it stays
/// out of Today, the language menu and lessons.
///
/// A course on the phone shows its size and state, with Update and Remove
/// (#467). A button opens Languages you know; until the reviewer has said
/// there which scripts they read, nothing can be ticked.
class ReviewLanguagesPage extends StatefulWidget {
  const ReviewLanguagesPage({super.key});

  @override
  State<ReviewLanguagesPage> createState() => _ReviewLanguagesPageState();
}

class _ReviewLanguagesPageState extends State<ReviewLanguagesPage> {
  /// Each known language's script, from `assets/languages.yaml`, for the
  /// languages a course is taught from, which the deck index does not
  /// describe.
  Map<String, String> _knownScripts = const <String, String>{};

  /// Each known language's English name, from the same list.
  Map<String, String> _knownNames = const <String, String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_knownScripts.isNotEmpty) return;
    loadLanguageDirectory(
      DefaultAssetBundle.of(context),
      AppScope.maybeRead(context),
    ).then((languages) {
      if (!mounted) return;
      setState(() {
        _knownScripts = <String, String>{
          for (final l in languages) l.code: ?l.script,
        };
        _knownNames = <String, String>{
          for (final l in languages) l.code: l.name,
        };
      });
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewSettingsLanguages)),
      body: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          state.settings,
          ?state.deckDownloads,
          state.reviewing.keyringNotifier,
        ]),
        builder: (context, _) => _body(context, state),
      ),
    );
  }

  Widget _body(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final reviewer = reviewerOf(state);
    final offered = offeredPairs(state);
    final reviewed = reviewPairsOf(state);
    final stored = state.settings.reviewPairs ?? const <String>{};
    // A good signed reviewer key (ADR-0058, W7) unlocks its courses, ticked
    // and not to be unticked, whatever the reviewer said they know.
    final keyed = keyPairsOf(state);
    final shown = <ReviewPair>[
      for (final pair in offered)
        if (reviewer.canReview(pair) ||
            stored.contains(pair.key) ||
            keyed.contains(pair))
          pair,
    ];
    final names = l10n.languageNamesByCode(<String, String>{
      ...languageNamesOf(state),
      ..._knownNames,
    });
    String name(String code) => names[code] ?? code;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        16,
        8,
        16,
        24,
      ).clearingSystemBar(context),
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.reviewLanguagesBody,
                  style: settingsHelpStyle(theme),
                ),
              ),
              IconButton(
                tooltip: l10n.reviewLanguagesInfoTooltip,
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showInfo(context),
              ),
            ],
          ),
        ),
        if (!reviewer.scriptsAnswered)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Card.filled(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: <Widget>[
                      Text(
                        l10n.reviewScriptsGateTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        l10n.reviewScriptsGateBody,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => AppNavigator.openSpokenLanguages(context),
            icon: const Icon(Icons.translate_outlined),
            label: Text(l10n.reviewOpenKnown),
          ),
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          EmptyState(
            icon: offered.isEmpty
                ? Icons.cloud_off_outlined
                : Icons.translate_outlined,
            title: offered.isEmpty
                ? l10n.reviewPairsNone
                : l10n.reviewPairsNoneKnown,
          )
        else
          GroupedList.settings(
            children: <Widget>[
              for (final pair in shown)
                _row(
                  context,
                  state,
                  pair,
                  block: keyed.contains(pair) ? null : reviewer.blockOf(pair),
                  keyTier: keyed.contains(pair)
                      ? state.reviewing.key?.tier
                      : null,
                  ticked: reviewed.contains(pair),
                  reviewed: reviewed,
                  name: name,
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _showInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reviewLanguagesInfoTitle),
        content: SingleChildScrollView(
          child: Text(l10n.reviewLanguagesInfoBody),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonGotIt),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppState state,
    ReviewPair pair, {
    required PairBlock? block,
    required ReviewerTier? keyTier,
    required bool ticked,
    required Set<ReviewPair> reviewed,
    required String Function(String) name,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final downloads = state.deckDownloads;
    final spoken = state.settings.spokenLanguages;
    final target = name(pair.target);
    final onPhone = _onPhone(state, pair);
    String script(String code) => l10n.reviewPairNoScript(
      l10n.scriptNameOr(_scriptOf(state, code), name(code)),
    );
    final stale =
        block != null &&
        (state.settings.reviewPairs ?? const <String>{}).contains(pair.key);
    final line = switch (block) {
      _ when keyTier != null => reviewerTierLabel(l10n, keyTier),
      PairBlock.scriptsUnanswered => null,
      PairBlock.unknownTarget => l10n.reviewPairUnknown(target),
      PairBlock.unknownNative => l10n.reviewPairUnknown(name(pair.native)),
      PairBlock.targetScript => script(pair.target),
      PairBlock.nativeScript => script(pair.native),
      null when downloads != null && hasDownloadRow(downloads, pair.target) =>
        languageDownloadLine(l10n, downloads, pair.target, spoken),
      null when !onPhone && downloads != null => l10n.reviewPairNotOnPhone(
        formatSize(l10n, _downloadSize(state, pair)),
      ),
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          // A ticked course that no longer qualifies stays, ticked, so that
          // it can be unticked.
          enabled: keyTier == null && (block == null || stale),
          value: ticked || stale || keyTier != null,
          title: Text(l10n.reviewPairName(target, name(pair.native))),
          subtitle: line == null ? null : Text(line),
          onChanged: (on) => _tick(context, state, pair, on ?? false, reviewed),
        ),
        if (block == null &&
            downloads != null &&
            hasDownloadRow(downloads, pair.target))
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: LanguageDownloadActions(code: pair.target, name: target),
          ),
      ],
    );
  }

  /// Whether [pair]'s decks are on the phone, or on their way.
  static bool _onPhone(AppState state, ReviewPair pair) {
    final downloads = state.deckDownloads;
    if (downloads == null) return true;
    if (downloads.isDownloading(pair.target)) return true;
    final here =
        downloads.languagesOnPhone.contains(pair.target) ||
        pairsOnPhone(state).contains(pair);
    // A course has only what it uses: the one reviewed may be another.
    return here &&
        downloads.missingIn(pair.target, <String>[pair.native]).isEmpty;
  }

  /// [code]'s script, as decks name it: from the deck index, else the
  /// decks on the phone, else the list of languages known.
  String? _scriptOf(AppState state, String code) {
    if (state.deckDownloads?.index?.language(code)?.script case final s?) {
      return s;
    }
    for (final language in state.languages) {
      if (language.code == code) return language.script;
    }
    return _knownScripts[code];
  }

  /// What downloading [pair]'s language for review takes, in bytes.
  static int _downloadSize(AppState state, ReviewPair pair) =>
      state.deckDownloads?.bytesToReview(
        pair.target,
        pair.native,
        state.settings.spokenLanguages,
      ) ??
      0;

  Future<void> _tick(
    BuildContext context,
    AppState state,
    ReviewPair pair,
    bool on,
    Set<ReviewPair> reviewed,
  ) async {
    final fetch = on && !_onPhone(state, pair);
    if (fetch) {
      final l10n = AppLocalizations.of(context)!;
      final name = l10n.languageNameOf(
        pair.target,
        languageNamesOf(state)[pair.target] ?? pair.target,
      );
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.reviewDownloadTitle(name)),
          content: Text(
            l10n.reviewDownloadBody(
              formatSize(l10n, _downloadSize(state, pair)),
              name,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.reviewDownload),
            ),
          ],
        ),
      );
      if (yes != true) return;
    }
    // From what was ticked, not only what can be reviewed now: a course
    // whose language or script was unticked for a while keeps its tick.
    final chosen =
        state.settings.reviewPairs ?? <String>{for (final p in reviewed) p.key};
    state.settings.reviewPairs = <String>{
      for (final key in chosen)
        if (key != pair.key) key,
      if (on) pair.key,
    };
    // After the tick, so that the download takes the course ticked. For
    // review only: never added to the languages learned.
    if (fetch) {
      unawaited(state.downloadLanguage(pair.target));
    } else if (state.deckDownloads case final downloads?
        when on && downloads.hasJob(pair.target)) {
      // The one under way was asked before the tick: this one follows it.
      unawaited(
        downloads.downloadRest(pair.target, state.settings.spokenLanguages),
      );
    }
  }
}
