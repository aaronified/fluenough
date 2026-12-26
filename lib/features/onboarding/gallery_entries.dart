import '../../app/app_state.dart';
import '../../app/settings.dart';
import '../../core/languages/setup_draft.dart';
import '../downloads/download_fixtures.dart';
import '../gallery/fixtures.dart';
import '../gallery/gallery_entry.dart';
import 'onboarding_flow.dart';
import 'tour_step.dart';

/// Answers as they stand half way: an English speaker who reads Hindi,
/// learning Spanish.
SetupDraft _answers(String step) => SetupDraft()
  ..step = step
  ..app = 'en'
  ..settledApp = 'en'
  ..answer = SetupAnswer.yes
  ..explain = 'en'
  ..known['en'] = <String, int>{'speak': 2, 'hear': 2}
  ..known['hi'] = <String, int>{'speak': 1, 'hear': 2}
  ..learn.add('es');

/// A learner past setup, to go through it again.
AppState _learner(AppState app) => GalleryFixtures.state(
  app,
  settings: SettingsNotifier(spokenLanguages: const <String>['en'])
    ..learningChosen = true,
);

/// A step of setup with the answers to it given.
GalleryEntry _asked(String id, String label, String note, String step) =>
    GalleryEntry(
      id: id,
      section: GallerySection.profiles,
      label: label,
      note: note,
      builder: (_) => OnboardingFlow(startAt: step, draft: _answers(step)),
    );

/// Setup (#118, wiki/Plan-Language-Selection.md), each step in its own state.
/// They run on the gallery's fixture state, whose settings hold no spoken
/// language, as on a new install.
final List<GalleryEntry> onboardingGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'onboarding-app-language',
    section: GallerySection.profiles,
    label: 'Setup: app language', // ui-literal-ok: debug-only gallery
    note: 'Six tiles, none picked: the button waits', // ui-literal-ok: debug-only gallery
    builder: (_) => const OnboardingFlow(),
  ),
  GalleryEntry(
    id: 'onboarding-welcome',
    section: GallerySection.profiles,
    label: 'First launch: welcome', // ui-literal-ok: debug-only gallery
    note: 'Mark, name, what it does, Get started', // ui-literal-ok: debug-only gallery
    builder: (_) => const OnboardingFlow(startAt: 'welcome'),
  ),
  for (final (i, slide) in tourSlides.indexed)
    GalleryEntry(
      id: 'onboarding-tour-${slide.id}',
      section: GallerySection.profiles,
      label: 'First launch: tour, slide ${i + 1}', // ui-literal-ok: debug-only gallery
      note: 'Swipe or Next; Back; Skip', // ui-literal-ok: debug-only gallery
      builder: (_) => OnboardingFlow(startAt: 'tour', page: i),
    ),
  GalleryEntry(
    id: 'onboarding-sound',
    section: GallerySection.profiles,
    label: 'First launch: microphone and sound check', // ui-literal-ok: debug-only gallery
    note: 'Record two seconds, play back, did you hear it? (#89)', // ui-literal-ok: debug-only gallery
    builder: (_) => const OnboardingFlow(startAt: 'sound'),
  ),
  _asked(
    'onboarding-explain',
    'Setup: explaining lessons', // ui-literal-ok: debug-only gallery
    'Yes, or another language read', // ui-literal-ok: debug-only gallery
    SetupSteps.explain,
  ),
  _asked(
    'onboarding-known',
    'Setup: languages I know', // ui-literal-ok: debug-only gallery
    'A card for each, and the rest to add', // ui-literal-ok: debug-only gallery
    SetupSteps.known,
  ),
  _asked(
    'onboarding-learn',
    'Setup: what to learn', // ui-literal-ok: debug-only gallery
    'The finder, with what is picked', // ui-literal-ok: debug-only gallery
    SetupSteps.learn,
  ),
  _asked(
    'onboarding-check',
    'Setup: summary', // ui-literal-ok: debug-only gallery
    'Every answer, and Start', // ui-literal-ok: debug-only gallery
    SetupSteps.check,
  ),
  GalleryEntry(
    id: 'onboarding-download',
    section: GallerySection.profiles,
    label: 'Setup: first lessons, offline', // ui-literal-ok: debug-only gallery
    note: 'No connection: Try again, or change the answers', // ui-literal-ok: debug-only gallery
    builder: (_) => OnboardingFlow(draft: _answers(SetupSteps.download)),
    state: DownloadFixtures.offline,
  ),
  GalleryEntry(
    id: 'onboarding-redo',
    section: GallerySection.profiles,
    label: 'Setup gone through again', // ui-literal-ok: debug-only gallery
    note: 'The summary, with nothing changed yet', // ui-literal-ok: debug-only gallery
    builder: (_) => const OnboardingFlow(redo: true, startAt: SetupSteps.check),
    state: _learner,
  ),
];
