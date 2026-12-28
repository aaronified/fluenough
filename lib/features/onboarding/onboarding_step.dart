import 'package:flutter/widgets.dart';

import '../../app/setup.dart';

/// One screen of setup (#118, wiki/Plan-Language-Selection.md).
/// `OnboardingFlow` draws the top bar and the button; a step draws only its
/// content, between them.
///
/// To add a step, define one in its own file and add it to
/// `onboardingSteps`. A step named in [SetupSteps.numbered] is one of the
/// questions: its button says why it is held ([SetupAnswers.waitFor]), and,
/// where the first run asks it, it gets the progress bar.
@immutable
class OnboardingStep {
  const OnboardingStep({required this.id, required this.content});

  /// Stable: the draft, the gallery and tests start the flow at a step by its
  /// id.
  final String id;

  final Widget Function(BuildContext context, OnboardingPosition at) content;
}

/// What the flow hands a step's content.
@immutable
class OnboardingPosition {
  const OnboardingPosition({
    required this.setup,
    required this.jump,
    this.lead,
  });

  final SetupAnswers setup;

  /// Goes to the step with this id, from the last one: its button then comes
  /// back.
  final ValueChanged<String> jump;

  /// What a step draws first: the note of setup gone through again.
  final Widget? lead;
}
