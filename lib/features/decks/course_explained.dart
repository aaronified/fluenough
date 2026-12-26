import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/language_directory_loader.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/explaining.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../languages/explaining_sheets.dart';

/// What explains the course, on its card (ADR-0064): where exactly two of the
/// languages it is made in are read, both are there, one tap apart; else a
/// button opens "Explain X in". Under it, why, and how much is written when
/// more than three units are missing.
class CourseExplainedIn extends StatefulWidget {
  const CourseExplainedIn({super.key, required this.language, this.spokenList});

  /// The course's language code.
  final String language;

  /// The catalog of languages, in place of the asset: for tests.
  final List<SpokenLanguage>? spokenList;

  @override
  State<CourseExplainedIn> createState() => _CourseExplainedInState();
}

class _CourseExplainedInState extends State<CourseExplainedIn> {
  Future<List<SpokenLanguage>>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog ??= widget.spokenList != null
        ? Future<List<SpokenLanguage>>.value(widget.spokenList)
        : loadLanguageDirectory(
            DefaultAssetBundle.of(context),
            AppScope.maybeRead(context),
          );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return FutureBuilder<List<SpokenLanguage>>(
      future: _catalog,
      builder: (context, snapshot) {
        final all = snapshot.data;
        if (all == null) return const SizedBox.shrink();
        return ListenableBuilder(
          listenable: state.settings,
          builder: (context, _) => _line(context, state, all),
        );
      },
    );
  }

  Widget _line(BuildContext context, AppState state, List<SpokenLanguage> all) {
    final code = widget.language;
    final use = state.courseNative(code);
    if (use == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final usual = state.usualExplaining;
    final made = state.madeIn(code);
    final read = <String>[
      for (final option in made)
        if (option.native.code != code &&
            (option.native.code == state.appLanguageCode ||
                (state.readLevelOf(option.native.code) ?? ReadLevel.notYet) >=
                    ReadLevel.little))
          option.native.code,
    ]..sort((a, b) => a == usual ? -1 : (b == usual ? 1 : 0));
    final why = explainWhyLine(l10n, state, all, code, use);
    final option = made.where((o) => o.native.code == use).firstOrNull;
    final covered = option?.covered;
    final total = option?.total;
    String? partial;
    if (covered != null && total != null && total - covered > 3) {
      final chain = state.courseChain(code, use);
      partial = chain.length > 1
          ? l10n.explainCardUnits(
              covered,
              total,
              explainerName(state, all, use),
              explainerName(state, all, chain[1]),
            )
          : l10n.explainCardComing(
              covered,
              total,
              explainerName(state, all, use),
            );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (read.length == 2 && read.contains(use))
            _two(context, state, all, read, use)
          else
            TextButton.icon(
              key: const ValueKey<String>('course-explained'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              onPressed: () =>
                  showCourseExplainSheet(context, all: all, course: code),
              icon: const Icon(Icons.school_outlined, size: 20),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      l10n.explainedInBorrowedLabel(
                        explainerName(state, all, use),
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          if (why.isNotEmpty) Text(why, style: small),
          if (partial != null) Text(partial, style: small),
        ],
      ),
    );
  }

  /// Both read languages, one tap apart.
  Widget _two(
    BuildContext context,
    AppState state,
    List<SpokenLanguage> all,
    List<String> read,
    String use,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final code = widget.language;
    final chosen = state.settings.courseNext(code) ?? use;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.tileExplained,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExcludeSemantics(
            child: Text(
              l10n.tileExplained,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            expandedInsets: EdgeInsets.zero,
            style: SegmentedButton.styleFrom(
              // 52 high: a segment is 40, plus three steps of density.
              visualDensity: const VisualDensity(vertical: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.field),
              ),
            ),
            segments: <ButtonSegment<String>>[
              for (final native in read)
                ButtonSegment<String>(
                  value: native,
                  label: Text(
                    explainerName(state, all, native),
                    key: ValueKey<String>('course-explained-$native'),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
            selected: <String>{chosen},
            onSelectionChanged: (picked) {
              if (picked.single == chosen) return;
              final undo = state.languageUndo();
              state.chooseNative(code, picked.single);
              state.haptics.select();
              toastExplaining(context, state, all, code, undo);
            },
          ),
        ],
      ),
    );
  }
}
