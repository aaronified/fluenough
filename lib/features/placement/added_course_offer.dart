/// The level test offered for a course added from the Languages page, once for
/// each course (wiki/Plan-Onboarding.md, section 8).
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/invitations.dart';
import '../../core/onboarding/intros.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import 'find_level_entry.dart';
import 'find_level_flow.dart' show FindLevelEnd;
import 'onboarding_placement.dart';

/// Shows "Do you already know some X?" over [context]'s screen for the course
/// of [code] just added, where it has a level test. Leaving it, or "Start at
/// the beginning", keeps the test on Today's card.
Future<void> offerLevelForAddedCourse(BuildContext context, String code) async {
  final state = AppScope.read(context);
  if (!state.levelOfferDue(code)) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => _AddedCourseOffer(code: code)),
  );
  // A test found or "Beginner" answered has ended it; a course taken back
  // needs none.
  if (state.levelOfferDue(code)) {
    state.settings.intros = state.settings.intros.noted(
      IntroId.levelCard(code),
    );
  }
}

class _AddedCourseOffer extends StatefulWidget {
  const _AddedCourseOffer({required this.code});

  final String code;

  @override
  State<_AddedCourseOffer> createState() => _AddedCourseOfferState();
}

class _AddedCourseOfferState extends State<_AddedCourseOffer> {
  bool _busy = false;

  Future<void> _find(AppState state, String name) async {
    setState(() => _busy = true);
    final end = await openFindLevel(
      context,
      state: state,
      code: widget.code,
      name: name,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    // Paused or left part-way: the offer stays, to go on or start instead.
    if (end != FindLevelEnd.cancelled) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final l10n = AppLocalizations.of(context)!;
    final name = l10n.languageNameOf(
      widget.code,
      state.summaryOf(widget.code)?.info.name ?? widget.code,
    );
    return ListenableBuilder(
      // The courses learned are the profile's, or the settings'.
      listenable: Listenable.merge(<Listenable>[state, state.settings]),
      builder: (context, _) {
        // Taken back while it is shown ("Undo"): there is nothing to ask.
        if (!state.learningCodes.contains(widget.code)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
              Navigator.of(context).pop();
            }
          });
        }
        return LevelOffer(
          name: name,
          onFind: _busy ? null : () => _find(state, name),
          onStart: _busy ? null : () => Navigator.of(context).pop(),
        );
      },
    );
  }
}
