import 'dart:convert';

import '../onboarding/intros.dart';
import 'deck_review.dart';
import 'rater_code.dart';

/// The file a deck's review is sent as, one per deck, attached to one mail
/// (docs/plans/deck-browser.md, "Review in the app, by mail").
///
/// **The files are the record, not the mail:** a reviewer may change or
/// delete the mail's subject or body, so each file carries the rater code,
/// the language, the deck id, the app version and when it was made, and
/// stands on its own. `tools/mail_to_issues.py` reads the code and the
/// languages from the files, and [format] is how it knows one.
abstract final class ReviewFile {
  /// What a review file says it is, under `format`.
  static const String format = 'fluenough-review';

  /// The file format's version, under `version`. Raised only when a field
  /// changes meaning; a new field does not need it.
  static const int version = 1;

  static const String mimeType = 'application/json';

  /// The name it is attached as.
  static String name(String deckId) => 'fluenough-review-$deckId.json';

  /// [deck]'s unsent reviews as the file's text, made at [made] by [code]
  /// with app [appVersion]. Cards come in [order], their deck's order,
  /// then any the deck no longer has.
  ///
  /// With [reviewerKey], the reviewer's signed key (ADR-0058, W7) goes in the
  /// file as `reviewer_key`, the secret proof that this code is a Verified
  /// reviewer's. It is the only place the key leaves the phone, and the mail
  /// bot strips it before anything is published. Additive: a file without it
  /// is read exactly as before, and `version` stays.
  ///
  /// With [passedFacets] (the reviewer check, ADR-0058 decision 1, W6) the
  /// file also carries `passed_facets`: the facet names the reviewer passed
  /// the check for, nothing else (no score, no count), for triage in the first
  /// mail of a course. Additive in the same way.
  ///
  /// `review_test` is the review test taken of the deck's language
  /// (wiki/Plan-Onboarding.md, section 7): the day, the language its
  /// questions were explained in and its result, or null where none was
  /// taken. A note for whoever reads the reviews; the mail bot does not read
  /// it, so no public issue shows it.
  static String encode(
    DeckReview deck, {
    required RaterCode code,
    required String appVersion,
    required DateTime made,
    String? reviewerKey,
    List<String> passedFacets = const <String>[],
    List<String> order = const <String>[],
    ReviewTestRecord? test,
  }) {
    final unsent = deck.unsentCards;
    final ids = <String>[
      for (final id in order)
        if (unsent.containsKey(id)) id,
      for (final id in unsent.keys)
        if (!order.contains(id)) id,
    ];
    return const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'format': format,
      'version': version,
      'rater_code': '$code',
      if (reviewerKey != null && reviewerKey.isNotEmpty)
        'reviewer_key': reviewerKey,
      if (passedFacets.isNotEmpty) 'passed_facets': passedFacets,
      'language': deck.language,
      'review_test': test == null ? null : reviewTestToJson(test),
      'deck': deck.deckId,
      'app_version': appVersion,
      'made': made.toUtc().toIso8601String(),
      'signed_off': deck.unsentSignOff,
      'cards': <Object?>[
        for (final id in ids)
          <String, Object?>{'card': id, ...?unsent[id]?.toJson()},
      ],
    });
  }
}

/// The mail the review files go in: to Fluenough, with a subject that
/// carries the rater code and the languages, which the files carry too.
abstract final class ReviewMail {
  /// What a review mail's subject starts with. English, whatever the
  /// app's language, as the mail workflow reads it.
  static const String subjectPrefix = '[Fluenough review]';

  /// `[Fluenough review] FL-7K3M-Q9TD-6 (te, bn)`: the code and every
  /// language in [decks], in their order, then those of the daily-question
  /// answers that travel in the same mail ([alsoLanguages], #519) not
  /// already named.
  static String subject(
    RaterCode code,
    Iterable<DeckReview> decks, {
    Iterable<String> alsoLanguages = const <String>[],
  }) {
    final languages = <String>{
      for (final deck in decks) deck.language,
      ...alsoLanguages,
    };
    return '$subjectPrefix $code (${languages.join(', ')})';
  }
}
