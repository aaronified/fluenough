/// The courses a person can review (wiki/Plan-Onboarding.md, section 6), from
/// what the phone knows of the courses and what is saved of the person.
library;

import '../core/decks/deck_index.dart';
import '../core/onboarding/review_rules.dart';
import '../core/private/private_ids.dart' show isPrivateCode;
import '../core/review/review_pairs.dart';
import 'app_state.dart';
import 'deck_catalog.dart';
import 'language_skills.dart';

/// Fluenough's own courses: listed in the deck index, downloaded or not, or
/// with decks that came with the app or were downloaded. Added decks and
/// private languages do not count.
List<ReviewPair> ownCoursesOf(AppState state) => fluenoughCourses(
  listed: <ReviewPair>[
    for (final language
        in state.deckDownloads?.index?.languages ?? const <IndexLanguage>[])
      for (final native in language.natives)
        ReviewPair(language.code, native.code),
  ],
  onPhone: <PhoneCourse>[
    for (final file in state.deckDownloads?.filesOnPhone ?? const <IndexFile>[])
      if (file.deck != null)
        if (file.native case final native?)
          (
            pair: ReviewPair(file.language, native),
            added: false,
            private: isPrivateCode(file.language),
          ),
    for (final DeckEntry entry in state.decks)
      (
        pair: ReviewPair(entry.language.code, entry.deck.native.code),
        added: !entry.bundled && !entry.private,
        private: entry.private,
      ),
  ],
);

/// Those of [ownCoursesOf] that this person can review, by what is saved.
List<ReviewPair> reviewableCoursesOf(AppState state) =>
    reviewableCourses(ownCoursesOf(state), state.reviewerLanguages());
