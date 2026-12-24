import 'package:drift/drift.dart';

import '../../models/drill_mode.dart';
import 'converters.dart';

/// The review log: one row per answered card, never updated or deleted
/// (AGENTS.md rule 9, ADR-0005).
///
/// Everything the app knows about a learner's progress derives from this
/// table, and it is the only one whose loss cannot be repaired. The schema
/// refuses any UPDATE or DELETE on it (see `AppDatabase`).
@DataClassName('ReviewRow')
class Reviews extends Table {
  /// Rises with every append, so it orders the log even if the phone's
  /// clock moves backwards.
  IntColumn get id => integer().autoIncrement()();

  /// When the answer was given.
  IntColumn get ts => integer().map(const EpochMs())();

  TextColumn get deckId => text()();

  TextColumn get cardId => text()();

  /// Stored by name, so renaming a [DrillMode] value needs a migration.
  TextColumn get mode => textEnum<DrillMode>()();

  /// The grade, 0 to 5. FSRS reads it as a rating (`Fsrs.ratingOf`).
  IntColumn get grade => integer()();

  IntColumn get elapsedMs => integer()();

  /// What was typed, for a machine-graded mode. Null for recognition.
  TextColumn get answerGiven => text().nullable()();

  /// The script the card was shown in, or the answer typed in, when the
  /// learner learns it (#653). Added by migration 9: null on the rows
  /// written before it, and for transliteration.
  TextColumn get script => text().nullable()();

  /// How the card was asked, an `Ask` by name (#653). Added by migration
  /// 9: null on the rows written before it.
  TextColumn get asked => text().nullable()();

  /// Whether the row is a learn attempt (`ReviewEvent.attempt`), which the
  /// replay skips. Added by migration 13: false on the rows written before
  /// it.
  BoolColumn get attempt => boolean().withDefault(const Constant(false))();

  /// Null on the pair's first review.
  IntColumn get intervalBefore => integer().nullable()();

  IntColumn get intervalAfter => integer()();

  /// FSRS's stability after this review, in days. Added by migration 5:
  /// null on the rows written before it.
  RealColumn get stabilityAfter => real().nullable()();

  /// FSRS's difficulty after this review, 1 to 10. Added by migration 5:
  /// null on the rows written before it.
  RealColumn get difficultyAfter => real().nullable()();

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (grade BETWEEN 0 AND 5)',
  ];
}
