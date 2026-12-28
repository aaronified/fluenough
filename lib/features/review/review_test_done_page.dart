import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../core/review/review_pairs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import 'review_course_actions.dart';

/// What a finished review test ends on (wiki/Plan-Onboarding.md, section 7):
/// "Test finished", the reviewer code, "Answer one question" about the course
/// tested, and "Done". There is no score, no unit to start at and nothing to
/// change.
class ReviewTestDonePage extends StatelessWidget {
  const ReviewTestDonePage({
    super.key,
    required this.state,
    required this.course,
  });

  final AppState state;

  /// The course tested.
  final ReviewPair course;

  static const Key oneKey = ValueKey<String>('review-test-one');
  static const Key doneKey = ValueKey<String>('review-test-done');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final code = state.reviewing.code;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSizes.gutter,
                  40,
                  AppSizes.gutter,
                  16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline,
                      size: 56,
                      color: scheme.primary,
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.reviewTestFinished,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    if (code != null)
                      GroupedList(
                        children: <Widget>[
                          GroupedTile(
                            leading: const Icon(Icons.key_outlined),
                            title: l10n.reviewSettingsCode,
                            subtitle: '$code',
                          ),
                        ],
                      ),
                    Text(
                      l10n.reviewTestGoesWith,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSizes.gutter,
                8,
                AppSizes.gutter,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: <Widget>[
                  FilledButton(
                    key: oneKey,
                    onPressed: () => answerOneQuestion(context, state, course),
                    child: Text(
                      l10n.reviewAnswerOne,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  TextButton(
                    key: doneKey,
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonDone, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
