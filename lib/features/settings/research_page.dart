import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart' show AppState;
import '../../app/citations_source.dart';
import '../../core/data/citations.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/system_bar.dart';
import 'sources_page.dart';
import '../../ui/widgets/fit_title.dart';

/// Research and standards (#214, #287): the standards the app follows, the
/// research behind how it teaches, and the decks' own sources, which are the
/// Sources screen's groups, kept as they were (a row per language, read from
/// the language summaries, ADR-0062).
///
/// Every citation says whether it has been checked against the publisher;
/// one that has not is shown and labelled, never hidden. A group whose
/// feature is not visible in this version is left out. Opened by Settings'
/// Research and standards row, which replaced its Sources row.
class ResearchPage extends StatefulWidget {
  /// [source] is where the citations are read from; null reads the bundled
  /// file.
  const ResearchPage({super.key, this.source});

  final CitationsSource? source;

  @override
  State<ResearchPage> createState() => _ResearchPageState();
}

class _ResearchPageState extends State<ResearchPage> {
  Future<CitationLibrary?>? _library;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _library ??= _load(
      AppScope.read(context),
      widget.source ?? CitationsSource(DefaultAssetBundle.of(context)),
    );
  }

  /// The groups this version shows, or null (the error is in the app log)
  /// when the bundled file could not be read.
  Future<CitationLibrary?> _load(AppState state, CitationsSource source) async {
    try {
      return visibleCitations(await source.load(), state.features);
    } on Object catch (error, stack) {
      state.log.error('The citations could not be read: $error\n$stack');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: FitTitle(l10n.settingsResearch)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          16,
          4,
          16,
          24,
        ).clearingSystemBar(context),
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 16),
            child: Text(l10n.researchIntro, style: theme.textTheme.bodyLarge),
          ),
          FutureBuilder<CitationLibrary?>(
            future: _library,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                // The file is bundled, so this is a moment; no spinner.
                return const SizedBox(height: 48);
              }
              final library = snapshot.data;
              if (library == null) {
                return Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(l10n.researchLoadError),
                );
              }
              return _Citations(library);
            },
          ),
          _Heading(l10n.researchDeckSources),
          const SourcesPage(embedded: true),
        ],
      ),
    );
  }
}

/// The standards, then the research, of [library].
class _Citations extends StatelessWidget {
  const _Citations(this.library);

  final CitationLibrary library;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final standards = library.ofKind(CitationKind.standard).toList();
    final research = library.ofKind(CitationKind.research).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (standards.isNotEmpty) _Heading(l10n.researchStandards),
        for (final group in standards) ...<Widget>[
          _GroupView(group),
          const SizedBox(height: 16),
        ],
        if (research.isNotEmpty) _Heading(l10n.researchResearch),
        for (final group in research) ...<Widget>[
          _GroupView(group),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

/// A section's heading, read by a screen reader as one.
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 12),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// One group: its title and, for research, what the app does because of it,
/// then a row a citation.
class _GroupView extends StatelessWidget {
  const _GroupView(this.group);

  final CitationGroup group;

  @override
  Widget build(BuildContext context) {
    final line = group.line;
    return GroupedList.settings(
      key: ValueKey<String>('citations-${group.id}'),
      header: group.kind == CitationKind.research ? group.title : null,
      children: <Widget>[
        if (line != null)
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Text(line, style: Theme.of(context).textTheme.bodyLarge),
          ),
        for (final citation in group.citations) _CitationTile(citation),
      ],
    );
  }
}

/// One standard or piece of research: who and when, what it is, where it
/// appeared, and whether it has been checked. Tapping it opens its link when
/// it has one.
class _CitationTile extends StatelessWidget {
  const _CitationTile(this.citation);

  final Citation citation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final who = citation.authors ?? citation.issuer;
    final year = citation.year;
    final url = citation.url;
    final byline = who != null && year != null
        ? l10n.researchWhoYear(who, year)
        : who ?? year;
    return GroupedTile(
      key: ValueKey<String>('citation-${citation.id}'),
      leading: Icon(
        citation.checked ? Icons.verified_outlined : Icons.pending_outlined,
      ),
      title: citation.title,
      subtitleLines: <String>[
        ?byline,
        ?citation.line,
        ?citation.venue,
        citation.checked ? l10n.researchChecked : l10n.researchUnchecked,
      ],
      trailing: url == null ? null : const Icon(Icons.open_in_new),
      onTap: url == null
          ? null
          : () => openLink(context, url, copied: l10n.sourcesLinkCopied),
    );
  }
}
