import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/feedback/report.dart';
import '../features/culture/culture_deck_page.dart';
import '../features/culture/culture_item_page.dart';
import '../features/culture/culture_timeline.dart';
import '../features/culture/work_page.dart';
import '../features/culture/work_questions_page.dart';
import '../features/decks/deck_detail_page.dart';
import '../features/decks/import_page.dart';
import '../features/decks/unit_page.dart';
import '../features/drill/drill_page.dart';
import '../features/drill/walkthrough_page.dart';
import '../features/gallery/gallery_page.dart';
import '../features/languages/languages_page.dart';
import '../features/profiles/new_profile_page.dart';
import '../features/profiles/pin_page.dart';
import '../features/profiles/profiles_page.dart';
import '../features/report/report_page.dart';
import '../features/review/offensive_review_page.dart';
import '../features/review/review_page.dart';
import '../features/review/reviewed_sent_page.dart';
import '../features/review/reviews_to_send_page.dart';
import '../features/review/waiting_page.dart';
import '../features/script/script_guide_page.dart';
import '../features/situations/situation_inspect_page.dart';
import '../features/situations/situation_page.dart';
import '../features/fonts/script_fonts_page.dart';
import '../features/settings/app_log_page.dart';
import '../features/settings/activities_page.dart';
import '../features/settings/appearance_page.dart';
import '../features/settings/dictionaries_page.dart';
import '../features/words/dictionary_entry_page.dart';
import '../features/settings/profiles_privacy_page.dart';
import '../features/settings/reminders_page.dart';
import '../features/settings/reviewing_page.dart';
import '../features/settings/updates_page.dart';
import '../features/settings/your_data_page.dart';
import '../features/settings/your_decks_page.dart';
import '../features/settings/release_notes_page.dart';
import '../features/settings/research_page.dart';
import '../features/settings/support_page.dart';
import '../features/settings/voices_page.dart';
import '../features/stats/all_tags_page.dart';
import '../features/stats/over_time_page.dart';
import '../features/stats/how_you_learn_page.dart';
import '../features/achievements/achievements_page.dart';
import '../features/stats/leeches_page.dart';
import '../features/stats/stats_numbers.dart';
import '../features/summary/summary_page.dart';
import '../features/topics/topic_page.dart';
import '../ui/widgets/language_unit_loader.dart';
import 'app_scope.dart';
import 'session.dart';
import 'shell_tab.dart';

/// Every screen pushed over the shell, by name, with the argument it takes.
///
/// The four tabs are not routes: they live in the shell (`AppShell` in
/// `lib/app.dart`) and are switched with [AppNavigator.selectTab].
///
/// Navigate with [AppNavigator] rather than with these names, so that the
/// argument's type is checked where the call is made.
abstract final class AppRoutes {
  /// A deck's screen. Argument: the deck id, a [String].
  static const String deck = '/deck';

  /// A unit of a course's path. Argument: the id of a deck in it, a
  /// [String].
  static const String unit = '/unit';

  /// Add a deck.
  static const String import = '/import';

  /// A drill session. Argument: a [DrillRequest].
  static const String drill = '/drill';

  /// A deck's or a unit's Learn and Relearn: its cards walked through on the
  /// teach card.
  /// Argument: a [WalkthroughRequest].
  static const String walkthrough = '/walkthrough';

  /// The session summary. Argument: a [SessionResult].
  static const String summary = '/summary';

  /// Leeches. Argument: a language code, a [String], for that language's
  /// only; none for every language.
  static const String leeches = '/leeches';

  /// The badges of a language and the app (#323). Argument: a language code,
  /// a [String]; the language the app shows when none.
  static const String achievements = '/achievements';

  /// Every tag with its bar and a Practise button. Argument: the
  /// [StatsRange] counted.
  static const String allTags = '/all-tags';

  /// The charts over time that the Progress star opens.
  static const String progressOverTime = '/progress-over-time';

  /// How you learn: each skill's pace beside how it started. Argument: a
  /// language code, a [String], for that language's only; none for every
  /// language learned.
  static const String howYouLearn = '/how-you-learn';

  /// Look and language: the appearance page, with the app language.
  static const String appearance = '/appearance';

  /// The pages the Settings tab lists, one per row (docs/mockups/
  /// settings.html).
  static const String settingsLanguages = '/settings/languages';
  static const String settingsActivities = '/settings/activities';
  static const String settingsReviewing = '/settings/reviewing';
  static const String settingsDecks = '/settings/decks';
  static const String settingsReminders = '/settings/reminders';
  static const String settingsData = '/settings/data';
  static const String settingsUpdates = '/settings/updates';
  static const String settingsSupport = '/settings/support';
  static const String settingsFonts = '/settings/fonts';

  /// The dictionaries: what is downloaded, its size, updates and removing.
  static const String settingsDictionaries = '/settings/dictionaries';

  /// A dictionary entry's page. Argument: a [DictionaryEntryRequest].
  static const String dictionaryEntry = '/dictionary-entry';

  /// Profiles and privacy, opened from the profile card.
  static const String settingsProfiles = '/settings/profiles';
  static const String spokenLanguages = '/spoken-languages';
  static const String learnLanguages = '/learn-languages';
  static const String voices = '/voices';

  /// Settings' "What's new": each release's notes, from GitHub.
  static const String releaseNotes = '/release-notes';

  /// Where the decks' texts come from, opened from Settings.
  static const String research = '/research';

  /// The app's own log (#162), opened from Settings and from a report.
  static const String appLog = '/app-log';

  /// A situation's sheet (#724). Argument: a [SituationRequest].
  static const String situation = '/situation';

  /// A sheet's cards in full, one at a time. Argument: a [SituationRequest].
  static const String situationInspect = '/situation-inspect';

  /// A topic's page (#1137). Argument: a [TopicRequest].
  static const String topic = '/topic';

  /// A language's full culture deck, with its people. Argument: the language
  /// code, a [String]. Deck-kinds plan, T20.
  static const String culture = '/culture';

  /// A culture item's page. Argument: a [CultureItemRequest].
  static const String cultureItem = '/culture-item';

  /// The culture timeline, to today. Argument: a [CultureTimelineRequest].
  static const String cultureTimeline = '/culture-timeline';

  /// A recommended work's page. Argument: a [WorkRequest].
  static const String work = '/work';

  /// The questions of a completed work. Argument: a [WorkQuestionsRequest].
  static const String workQuestions = '/work-questions';

  /// A script's guide. Argument: the language code, a [String].
  static const String scriptGuide = '/script-guide';
  static const String profiles = '/profiles';

  /// A profile's PIN. Argument: the profile id, a [String].
  static const String pin = '/pin';

  static const String newProfile = '/new-profile';

  /// Every screen and state, like the design's Gallery. Debug builds only.
  static const String gallery = '/gallery';

  /// A report from the screen under it (ADR-0021). Argument: a
  /// [ReportRequest].
  static const String report = '/report';

  /// Reviewing a unit's cards (docs/plans/deck-browser.md). Argument: the
  /// id of a deck in the unit, a [String].
  static const String review = '/review';

  /// What waits for review in the reviewer's languages.
  static const String waitingForReview = '/waiting-for-review';

  /// Reviews to send: the one home for sending reviews, and the mails sent
  /// (owner, 2026-11-22). It was "Reviewed, not sent" (#471); the route keeps
  /// its name.
  static const String reviewedNotSent = '/reviewed-not-sent';

  /// What became of the suggestions the reviewer sent (#471).
  static const String reviewedSent = '/reviewed-sent';

  /// A language's offensive words, reviewed apart and only on purpose
  /// (docs/plans/deck-browser.md). Argument: the language's code, a
  /// [String].
  static const String offensiveReview = '/offensive-review';

  /// The page for [settings], or null for an unknown name or a wrong
  /// argument, which Flutter reports.
  static Route<void>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget? page = switch (settings.name) {
      deck when args is String => DeckDetailPage(deckId: args),
      unit when args is String => UnitPage(deckId: args),
      import => const ImportPage(),
      drill when args is DrillRequest => DrillPage(request: args),
      walkthrough when args is WalkthroughRequest => WalkthroughPage(
        request: args,
      ),
      summary when args is SessionResult => SummaryPage(result: args),
      leeches => LeechesPage(language: args is String ? args : null),
      achievements when args is ({String? language, String? badge}) =>
        AchievementsPage(language: args.language, badge: args.badge),
      achievements => const AchievementsPage(),
      allTags when args is StatsRange => AllTagsPage(range: args),
      progressOverTime => const OverTimePage(),
      howYouLearn => HowYouLearnPage(language: args is String ? args : null),
      appearance => const AppearancePage(),
      settingsLanguages => const LanguagesPage(),
      settingsActivities => const ActivitiesPage(),
      settingsReviewing => const ReviewingPage(),
      settingsDecks => const YourDecksPage(),
      settingsReminders => const RemindersPage(),
      settingsData => const YourDataPage(),
      settingsUpdates => const UpdatesPage(),
      settingsSupport => const SupportPage(),
      settingsFonts => const ScriptFontsPage(),
      settingsDictionaries => const DictionariesPage(),
      dictionaryEntry when args is DictionaryEntryRequest =>
        DictionaryEntryPage(request: args),
      settingsProfiles => const ProfilesPrivacyPage(),
      spokenLanguages => const LanguagesPage(),
      learnLanguages => LanguagesPage(
        initialQuery: args is String ? args : null,
      ),
      voices => VoicesPage(language: args is String ? args : null),
      releaseNotes => const ReleaseNotesPage(),
      research => const ResearchPage(),
      appLog => const AppLogPage(),
      situation when args is SituationRequest => _of(
        args.language,
        SituationPage(request: args),
      ),
      situationInspect when args is SituationRequest => _of(
        args.language,
        SituationInspectPage(request: args),
      ),
      topic when args is TopicRequest => _of(
        args.language,
        TopicPage(request: args),
      ),
      culture when args is String => _of(args, CultureDeckPage(language: args)),
      cultureItem when args is CultureItemRequest => _of(
        args.language,
        CultureItemPage(request: args),
      ),
      cultureTimeline when args is CultureTimelineRequest => _of(
        args.language,
        CultureTimelinePage(request: args),
      ),
      work when args is WorkRequest => _of(
        args.language,
        WorkPage(request: args),
      ),
      workQuestions when args is WorkQuestionsRequest => _of(
        args.language,
        WorkQuestionsPage(request: args),
      ),
      scriptGuide when args is String => ScriptGuidePage(guideKey: args),
      profiles => const ProfilesPage(),
      pin when args is String => PinPage(profileId: args),
      newProfile => const NewProfilePage(),
      gallery when kDebugMode => const GalleryPage(),
      report when args is ReportRequest => ReportPage(request: args),
      review when args is String => ReviewPage(deckId: args),
      waitingForReview => const WaitingForReviewPage(),
      reviewedNotSent => const ReviewsToSendPage(),
      reviewedSent => const ReviewedSentPage(),
      offensiveReview when args is String => OffensiveReviewPage(
        language: args,
      ),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  /// [page], which reads one language's files, once that language's unit is
  /// read (ADR-0062): it opens on a spinner for a language not read yet.
  static Widget _of(String language, Widget page) =>
      LanguageUnitLoader(language: language, child: page);
}

/// Typed navigation. Every call uses the nearest [Navigator], so the same
/// code works inside the gallery's previews.
abstract final class AppNavigator {
  static Future<void> openDeck(BuildContext context, String deckId) =>
      Navigator.of(context).pushNamed(AppRoutes.deck, arguments: deckId);

  /// The unit of its course's path that [deckId] is in.
  static Future<void> openUnit(BuildContext context, String deckId) =>
      Navigator.of(context).pushNamed(AppRoutes.unit, arguments: deckId);

  /// The page of topic [topicId] of [language] (#1137).
  static Future<void> openTopic(
    BuildContext context,
    String language,
    String topicId,
  ) => Navigator.of(context).pushNamed(
    AppRoutes.topic,
    arguments: TopicRequest(language: language, topicId: topicId),
  );

  /// [language]'s full culture deck, with its people (T20).
  static Future<void> openCulture(BuildContext context, String language) =>
      Navigator.of(context).pushNamed(AppRoutes.culture, arguments: language);

  /// The page of culture item [itemId] of [language] (T20).
  static Future<void> openCultureItem(
    BuildContext context,
    String language,
    String itemId,
  ) => Navigator.of(context).pushNamed(
    AppRoutes.cultureItem,
    arguments: CultureItemRequest(language: language, itemId: itemId),
  );

  /// The full culture timeline of [language], with [creatorId] marked (T20).
  static Future<void> openCultureTimeline(
    BuildContext context,
    String language, [
    String? creatorId,
  ]) => Navigator.of(context).pushNamed(
    AppRoutes.cultureTimeline,
    arguments: CultureTimelineRequest(language: language, creatorId: creatorId),
  );

  /// Shows [language]'s culture list on the Decks screen, with the work
  /// [openId] open: the cover on Today. Not a page: the Decks tab switches from
  /// its path to the culture list (`culture-in-decks`).
  static void openCultureList(
    BuildContext context,
    String language, {
    String? openId,
  }) {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    if (state.shownLanguage != language) state.showLanguage(language);
    state.decksCultureRequest.value = CultureListRequest(
      language: language,
      openId: openId,
    );
    state.shellTab.value = ShellTab.decks;
  }

  /// The page of the work [recommendationId]: its poster, briefing, legal
  /// routes and "I've completed this".
  static Future<void> openWork(
    BuildContext context,
    String language,
    String recommendationId,
  ) => Navigator.of(context).pushNamed(
    AppRoutes.work,
    arguments: WorkRequest(
      language: language,
      recommendationId: recommendationId,
    ),
  );

  /// The questions of the completed work [recommendationId] (T26).
  static Future<void> openWorkQuestions(
    BuildContext context,
    String language,
    String recommendationId,
  ) => Navigator.of(context).pushNamed(
    AppRoutes.workQuestions,
    arguments: WorkQuestionsRequest(
      language: language,
      recommendationId: recommendationId,
    ),
  );

  /// A report from the screen [request] was raised on.
  static Future<void> openReport(BuildContext context, ReportRequest request) =>
      Navigator.of(context).pushNamed(AppRoutes.report, arguments: request);

  /// Reviewing the unit of its course's path that [deckId] is in.
  static Future<void> openReview(BuildContext context, String deckId) =>
      Navigator.of(context).pushNamed(AppRoutes.review, arguments: deckId);

  /// What waits for review in the reviewer's languages.
  static Future<void> openWaitingForReview(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.waitingForReview);

  /// Reviews to send: what waits, by deck, and the mails sent.
  static Future<void> openReviewedNotSent(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.reviewedNotSent);

  /// What became of the suggestions sent.
  static Future<void> openReviewedSent(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.reviewedSent);

  /// [language]'s Offensive words review, which explains why the words
  /// are there and asks the reviewer's age before showing any.
  static Future<void> openOffensiveReview(
    BuildContext context,
    String language,
  ) =>
      Navigator.of(context)
          .pushNamed(AppRoutes.offensiveReview, arguments: language);

  static Future<void> openImport(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.import);

  /// Starts a session. The drill page builds its queue from [request].
  static Future<void> startDrill(BuildContext context, DrillRequest request) =>
      Navigator.of(context).pushNamed(AppRoutes.drill, arguments: request);

  /// The walkthrough (#694): every card of [deckIds], in order (a deck's, or
  /// a unit's decks'), or with [tags] only those carrying one of them, one by
  /// one on the teach card. Each first view of a card not taught is recorded.
  static Future<void> openWalkthrough(
    BuildContext context,
    List<String> deckIds, {
    Set<String> tags = const <String>{},
  }) => Navigator.of(context).pushNamed(
    AppRoutes.walkthrough,
    arguments: WalkthroughRequest(deckIds: deckIds, tags: tags),
  );

  /// Replaces the summary with another session: the next language's, which
  /// the summary offers, so finished summaries do not pile up behind it.
  static Future<void> nextDrill(BuildContext context, DrillRequest request) =>
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.drill, arguments: request);

  /// Replaces the drill with its summary, so that back from the summary does
  /// not return to a finished session.
  static Future<void> showSummary(BuildContext context, SessionResult result) =>
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.summary, arguments: result);

  /// The summary of a day's session, opened from Today's ring once the day
  /// has ended, on top of Today (its Done returns there).
  static Future<void> openSummary(BuildContext context, SessionResult result) =>
      Navigator.of(context).pushNamed(AppRoutes.summary, arguments: result);

  /// Leeches, in [language] only when given.
  static Future<void> openLeeches(BuildContext context, {String? language}) =>
      Navigator.of(context).pushNamed(AppRoutes.leeches, arguments: language);

  /// The badges, in [language] when given (#323), at the badge with the id
  /// [badge] when given (#2488).
  static Future<void> openAchievements(
    BuildContext context, {
    String? language,
    String? badge,
  }) => Navigator.of(context).pushNamed(
    AppRoutes.achievements,
    arguments: (language: language, badge: badge),
  );

  /// The All tags page, counting [range].
  static Future<void> openAllTags(BuildContext context, StatsRange range) =>
      Navigator.of(context).pushNamed(AppRoutes.allTags, arguments: range);

  /// The charts over time, opened from the Progress star.
  static Future<void> openOverTime(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.progressOverTime);

  /// How you learn, in [language] only when given. With [replacing], in
  /// place of the route on top, such as the sheet that links to it.
  static Future<void> openHowYouLearn(
    BuildContext context, {
    String? language,
    bool replacing = false,
  }) => replacing
      ? Navigator.of(context)
            .popAndPushNamed(AppRoutes.howYouLearn, arguments: language)
      : Navigator.of(context)
            .pushNamed(AppRoutes.howYouLearn, arguments: language);

  static Future<void> openAppearance(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.appearance);

  /// One of the pages the Settings tab lists, by its route name.
  static Future<void> openSettingsPage(BuildContext context, String route) =>
      Navigator.of(context).pushNamed(route);

  static Future<void> openSpokenLanguages(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.spokenLanguages);

  /// The page that picks the languages to learn, with its search holding
  /// [query] (a language's name) when given, so that it opens at that
  /// course (#527).
  static Future<void> openLearnLanguages(
    BuildContext context, {
    String? query,
  }) =>
      Navigator.of(context)
          .pushNamed(AppRoutes.learnLanguages, arguments: query);

  /// The list of languages to add one from, Languages behind it (#2430).
  static Future<void> openAddLanguage(BuildContext context) =>
      openLearnLanguages(context, query: '');

  /// The Voices page; with [language], scrolled to that language's card
  /// (#233).
  static Future<void> openVoices(BuildContext context, {String? language}) =>
      Navigator.of(context).pushNamed(AppRoutes.voices, arguments: language);

  /// What changed in each release, which the page fetches from GitHub.
  static Future<void> openReleaseNotes(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.releaseNotes);

  /// Research and standards, with the decks' sources (#214).
  static Future<void> openResearch(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.research);

  /// The entry [number] of [language]'s dictionary, with the standing of its
  /// word in the learner's decks.
  static Future<void> openDictionaryEntry(
    BuildContext context,
    String language,
    int number, {
    String? typedForm,
  }) => Navigator.of(context).pushNamed(
    AppRoutes.dictionaryEntry,
    arguments: DictionaryEntryRequest(
      language: language,
      number: number,
      form: typedForm,
    ),
  );

  /// The app's own log, a line an entry.
  static Future<void> openAppLog(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.appLog);

  /// How a script works (#30): a script deck's Tips. [key] is the guide's
  /// `ScriptGuide.key`.
  static Future<void> openScriptGuide(BuildContext context, String key) =>
      Navigator.of(context).pushNamed(AppRoutes.scriptGuide, arguments: key);

  static Future<void> openProfiles(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.profiles);

  static Future<void> openPin(BuildContext context, String profileId) =>
      Navigator.of(context).pushNamed(AppRoutes.pin, arguments: profileId);

  static Future<void> openNewProfile(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.newProfile);

  /// The debug gallery. Does nothing in a release build.
  static Future<void> openGallery(BuildContext context) async {
    if (!kDebugMode) return;
    await Navigator.of(context).pushNamed(AppRoutes.gallery);
  }

  /// Switches the shell to [tab]. Works from a page pushed over the shell.
  static void selectTab(BuildContext context, ShellTab tab) =>
      AppScope.read(context).shellTab.value = tab;

  /// Pops back to the shell, then shows [tab] if given: the summary's
  /// "Done", a finished profile switch.
  static void backToShell(BuildContext context, {ShellTab? tab}) {
    final state = AppScope.read(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (tab != null) state.shellTab.value = tab;
  }
}
