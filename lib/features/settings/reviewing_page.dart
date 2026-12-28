import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/language_directory_loader.dart';
import '../../core/data/spoken_languages.dart';
import '../../l10n/app_localizations.dart';
import '../languages/language_views.dart';
import '../review/review_decks.dart';
import '../review/review_section.dart';
import 'settings_section_page.dart';

/// The Review decks page (wiki/Plan-Onboarding.md, section 9): a card for
/// each course the person can review, or what is missing where there is
/// none, then what [ReviewSection] holds.
class ReviewingPage extends StatefulWidget {
  const ReviewingPage({super.key});

  @override
  State<ReviewingPage> createState() => _ReviewingPageState();
}

class _ReviewingPageState extends State<ReviewingPage> {
  /// The list of languages, for a course's mark and verification, and for
  /// adding a language.
  List<SpokenLanguage> _all = const <SpokenLanguage>[];
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    loadLanguageDirectory(
      DefaultAssetBundle.of(context),
      AppScope.maybeRead(context),
    ).then((languages) {
      if (mounted) setState(() => _all = languages);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return SettingsSectionPage(
      title: l10n.reviewSettingsSwitch,
      listenable: Listenable.merge(<Listenable>[
        state,
        state.settings,
        ?state.deckDownloads,
        state.reviewing.keyringNotifier,
      ]),
      builder: (context) {
        final courses = reviewDecksCourses(state);
        final views = <String, LanguageView>{
          if (courses.isNotEmpty)
            for (final view in languageViews(state, _all)) view.code: view,
        };
        return <Widget>[
          if (courses.isEmpty)
            NoReviewCourses(all: _all)
          else
            for (final course in courses)
              ReviewCourseCard(pair: course, view: views[course.target]),
          ReviewSection(eligible: courses.isNotEmpty),
        ];
      },
    );
  }
}
