import 'package:flutter/widgets.dart';

import '../../app/setup.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';

/// One screen of setup (#118, wiki/Plan-Language-Selection.md).
/// `OnboardingFlow` draws the top bar, the slot above the button and the
/// button; a step draws only its content, between them.
///
/// To add a step, define one in its own file and add it to
/// `onboardingSteps`. A step named in [SetupSteps.numbered] is one of the
/// five questions: it gets the progress bar, and its button says why it is
/// held ([SetupAnswers.waitFor]).
@immutable
class OnboardingStep {
  const OnboardingStep({
    required this.id,
    required this.content,
    this.pages = 1,
    this.skippable = false,
    this.firstRunOnly = false,
    this.action,
    this.marker,
  });

  /// Stable: the draft, the gallery and tests start the flow at a step by its
  /// id.
  final String id;

  final Widget Function(BuildContext context, OnboardingPosition at) content;

  /// More than 1 for the tour: its slides. Next walks them before leaving.
  final int pages;

  /// Shows Skip, which goes on to the next step, on every page but the last,
  /// and on a step with one page.
  final bool skippable;

  /// Shown on the first launch only, not when setup is gone through again.
  final bool firstRunOnly;

  /// The main button's label. Null: "Next".
  final String Function(AppLocalizations l10n)? action;

  /// Drawn above the button on a step with pages: the tour's dots.
  final Widget Function(BuildContext context, int page)? marker;
}

/// What the flow hands a step's content.
@immutable
class OnboardingPosition {
  const OnboardingPosition({
    required this.page,
    required this.onPage,
    required this.setup,
    required this.jump,
    required this.firstVisit,
    this.lead,
  });

  /// This step's page; 0 on a step without pages.
  final int page;

  /// A swipe reports the page it settled on here.
  final ValueChanged<int> onPage;

  final SetupAnswers setup;

  /// Goes to the step with this id, from the last one: its button then comes
  /// back.
  final ValueChanged<String> jump;

  /// False when the learner has come back to this step: entrances play once.
  final bool firstVisit;

  /// What a step draws first: the note of setup gone through again.
  final Widget? lead;
}
