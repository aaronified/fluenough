// What a Find my level run writes at its end (wiki/Plan-Placement-V2.md,
// section 5.5): each skill credited up to its own placed level through the
// existing placement credit, the Verified mark kept per skill, and a skill
// that was not tested left alone.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/placement_plan.dart';
import 'package:fluenough/app/placement_credit.dart';
import 'package:fluenough/app/placement_run_setup.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/app/language_offer.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/placement/assurance_model.dart';
import 'package:fluenough/core/placement/assurance_readout.dart';
import 'package:fluenough/core/placement/placement_questions.dart';
import 'package:fluenough/core/placement/script_gate.dart';
import 'package:fluenough/core/placement/v3_result.dart';
import 'package:fluenough/core/placement/v3_session.dart' show V3ScriptCheck;
import 'package:fluenough/features/placement/path_places.dart';
import 'package:fluenough/features/placement/skill_labels_line.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/v3_write.dart';

void main() {
  late AppState state;
  late PlacementRunPlan plan;

  setUp(() async {
    state = AppState.test();
    await state.load();
    plan = state.placementRunPlan('hi')!;
  });
  tearDown(() => state.dispose());

  FinishedV3 finishedRun(Set<PlacementSkill> skills, bool right) =>
      FinishedV3(plan, skills, right);

  group('the course a run reads', () {
    test('is the word decks up to the unit marked B1, in path order', () {
      final all = state.walkDecks('hi');
      expect(plan.decks, isNotEmpty);
      expect(plan.decks.length, lessThanOrEqualTo(all.length));
      expect(plan.decks.first.id, all.first.id);
      expect(plan.data.deckCount, plan.decks.length);
      expect(
        <String>[for (final d in plan.data.decks) d.id],
        <String>[for (final d in plan.decks) d.id],
      );
    });

    test('a result is named by the units of the path, not by the word decks '
        'counted (#2421)', () {
      final places = PathPlaces.of(state, 'hi');
      final units = state.courseUnits('hi');
      for (final (known, deck) in plan.decks.indexed) {
        final unit = units[places.at(known).number - 1];
        expect(
          <String>[for (final e in unit) e.id],
          contains(deck.id),
          reason: '$known',
        );
      }
      final numbers = <int>[
        for (final known in places.steps(plan.decks.length))
          places.at(known).number,
      ];
      expect(numbers, orderedEquals(<int>{...numbers}.toList()..sort()));
    });

    test('is asked in the only script the learner learns (#2419)', () async {
      final devanagari = RegExp(r'\p{Script=Devanagari}', unicode: true);
      expect(plan.data.wordScript, isNull);
      expect(plan.shown.script, 'devanagari');

      final urdu = AppState.test(
        settings: SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: const <String>['hi'],
          learningChosen: true,
          scriptsLearned: const <String, Set<String>>{
            'hi': <String>{'perso_arabic'},
          },
        ),
      );
      addTearDown(urdu.dispose);
      await urdu.load();
      final other = urdu.placementRunPlan('hi')!;
      expect(other.data.wordScript, 'perso_arabic');
      expect(other.shown.script, 'perso_arabic');
      expect(other.shown.rightToLeft, isTrue);
      final cards = <Card>[for (final deck in other.data.decks) ...deck.cards];
      expect(cards, isNotEmpty);
      for (final card in cards) {
        expect(devanagari.hasMatch(card.target), isFalse, reason: card.id);
      }
      // A voice still says the word as the deck writes it.
      expect(devanagari.hasMatch(other.card!(cards.first.id)!.target), isTrue);
    });

    test('marks where A1, A2 and B1 end, ascending', () {
      final marks = plan.data.levelMarkDecks;
      expect(marks, isNotEmpty);
      expect(marks, orderedEquals(<int>[...marks]..sort()));
      // B1 ends the course the run reads.
      expect(marks.last, plan.data.deckCount - 1);
    });

    test('knows the grammar units of the path', () {
      expect(plan.data.decks.any((d) => d.isGrammar), isTrue);
    });
  });

  group('the end of a run', () {
    test('credits each skill up to its placed level, in its own drills, and '
        'marks the skills that were Verified', () {
      final session = finishedRun(<PlacementSkill>{
        PlacementSkill.read,
        PlacementSkill.write,
      }, true);
      final readout = session.readout;
      session.write(state, 'hi', plan);

      final modes = <PlacementSkill, DrillMode>{
        PlacementSkill.read: DrillMode.recognition,
        PlacementSkill.write: DrillMode.production,
      };
      for (final MapEntry(:key, :value) in modes.entries) {
        final found = readout[key]!;
        // A clean run tests each skill and places it past the first deck:
        // nothing here is skipped, so a write that credits nothing fails.
        expect(found.label, isNot(AssuranceLabel.notTested), reason: key.name);
        expect(found.placedLevel, greaterThanOrEqualTo(0), reason: key.name);
        final first = plan.decks.first;
        expect(
          first.cards.any((c) => state.progress.stateOf(c.id, value) != null),
          isTrue,
          reason: '${key.name} credits the first deck',
        );
      }
      expect(state.settings.verifiedSkillsOf('hi'), <String>{
        for (final skill in <PlacementSkill>[
          PlacementSkill.read,
          PlacementSkill.write,
        ])
          if (readout[skill]!.isVerified) skill.name,
      });
      expect(state.settings.placedDecks, contains(plan.decks.first.id));
      expect(state.levelFound('hi'), isTrue);
    });

    test('a skill is credited in its own drills only', () {
      final first = plan.decks.first;
      final written = state.creditPlacement(
        'hi',
        placed: <String>{first.id},
        only: const <DrillMode>{DrillMode.listening},
      );
      expect(written, greaterThan(0));
      for (final card in first.cards) {
        expect(
          state.progress.stateOf(card.id, DrillMode.recognition),
          isNull,
          reason: card.id,
        );
        expect(state.progress.stateOf(card.id, DrillMode.production), isNull);
      }
      expect(
        first.cards.any(
          (c) => state.progress.stateOf(c.id, DrillMode.listening) != null,
        ),
        isTrue,
      );
    });

    test('a skill placed at none is credited nothing, and one the run did not '
        'test keeps its mark', () {
      state.settings.setVerifiedSkills('hi', <String>{'say'});
      final session = finishedRun(<PlacementSkill>{PlacementSkill.read}, false);
      session.write(state, 'hi', plan);
      // Read was tested and not Verified; Say was not in the run.
      expect(state.settings.verifiedSkillsOf('hi'), <String>{'say'});
      expect(state.settings.placedDecks, isEmpty);
      // Its label is kept for the sheet's row, and Say has none.
      expect(state.settings.skillLabelsOf('hi').keys, <String>['read']);
    });

    test('a skill the run covered but could not test loses its stored label, '
        'one it tested is replaced, and one it did not cover keeps it', () {
      state.settings.setSkillLabels('hi', <String, String>{
        'read': 'fairlySure',
        'say': 'verySure',
        'script': 'sure',
      });
      // The run's microphone is off: Say is in play and cannot be tested.
      final session = finishedRun(<PlacementSkill>{
        PlacementSkill.read,
        PlacementSkill.say,
      }, true);
      final readout = session.readout;
      expect(readout[PlacementSkill.say]!.label, AssuranceLabel.notTested);
      session.write(state, 'hi', plan);
      expect(state.settings.skillLabelsOf('hi'), <String, String>{
        'read': readout[PlacementSkill.read]!.label.name,
        'script': 'sure',
      });
    });

    test('a run that tested nothing still drops the label of a skill it '
        'covered', () {
      state.settings.setSkillLabels('hi', <String, String>{'say': 'sure'});
      final session = finishedRun(<PlacementSkill>{PlacementSkill.say}, true);
      session.write(state, 'hi', plan);
      expect(state.settings.skillLabelsOf('hi'), isEmpty);
    });

    test('credit an earlier run gave survives a later run that places the '
        'skill lower', () {
      final first = plan.decks.first;
      finishedRun(<PlacementSkill>{
        PlacementSkill.read,
      }, true).write(state, 'hi', plan);
      bool credited() => first.cards.any(
        (c) => state.progress.stateOf(c.id, DrillMode.recognition) != null,
      );
      expect(credited(), isTrue, reason: 'the first run credits Read');
      expect(state.settings.placedDecks, contains(first.id));
      final reviews = <String, Object?>{
        for (final c in first.cards)
          c.id: state.progress.stateOf(c.id, DrillMode.recognition),
      };

      // Not one right answer: Read is now placed at the beginning.
      finishedRun(<PlacementSkill>{
        PlacementSkill.read,
      }, false).write(state, 'hi', plan);
      expect(credited(), isTrue);
      expect(state.settings.placedDecks, contains(first.id));
      for (final c in first.cards) {
        expect(
          state.progress.stateOf(c.id, DrillMode.recognition),
          reviews[c.id],
          reason: '${c.id} keeps its review',
        );
      }
    });

    test('a learner who has not learned the alphabet keeps the script '
        'lessons and the placed-review choice as they were', () {
      state.settings.setLearnsAlphabet('hi', false);
      final review = state.settings.placedReviewOf('hi');
      final skipped = state.scriptLessonsSkipped('hi', native: 'en');
      finishedRun(<PlacementSkill>{
        PlacementSkill.read,
        PlacementSkill.write,
      }, true).write(state, 'hi', plan);
      expect(state.settings.learnsAlphabet('hi'), isFalse);
      expect(state.settings.placedReviewOf('hi'), review);
      expect(state.scriptLessonsSkipped('hi', native: 'en'), skipped);
      final lessons = <String>{
        for (final entry in state.scriptLessons('hi', native: 'en')) entry.id,
      };
      expect(state.settings.placedDecks.intersection(lessons), isEmpty);
    });

    group('a course written in two scripts', () {
      V3Result checked(ScriptLevel deva, ScriptLevel perso) {
        ScriptGateResult found(ScriptLevel level) => ScriptGateResult(
          level: level,
          items: 3,
          skipped: false,
          posterior: const <ScriptLevel, double>{},
        );
        int at(String script) {
          return plan.scripts.indexWhere((s) => s.script == script);
        }

        return V3Result(
          skills: const <V3SkillResult>[],
          levels: PlacementLevels(plan.data.deckCount, maxParts: 20),
          readout: null,
          script: found(ScriptLevel.all),
          scriptChecks: <V3ScriptCheck>[
            V3ScriptCheck(
              script: 'devanagari',
              index: at('devanagari'),
              result: found(deva),
            ),
            V3ScriptCheck(
              script: 'perso_arabic',
              index: at('perso_arabic'),
              result: found(perso),
            ),
          ],
          items: 5,
          seconds: 20,
          endReason: null,
        );
      }

      /// The reviews the script's decks got, as (recognition, production).
      (bool, bool) reviewed(String script) {
        final check = plan.scripts.firstWhere((s) => s.script == script);
        final cards = <Card>[
          for (final entry in check.decks)
            if (entry.isScript) ...entry.cards,
        ];
        bool any(DrillMode mode) =>
            cards.any((c) => state.progress.stateOf(c.id, mode) != null);
        return (any(DrillMode.recognition), any(DrillMode.production));
      }

      test('a pass in Devanagari and a fail in Perso-Arabic credit only '
          'Devanagari', () {
        final both = plan.scripts.map((s) => s.script).toSet();
        expect(both, containsAll(<String>['devanagari', 'perso_arabic']));
        state.writePlacementV3(
          'hi',
          plan,
          checked(ScriptLevel.all, ScriptLevel.none),
        );
        expect(reviewed('devanagari'), (true, true));
        expect(reviewed('perso_arabic'), (false, false));
      });

      test('a fail in Devanagari and a pass in Perso-Arabic credit only '
          'Perso-Arabic', () {
        state.writePlacementV3(
          'hi',
          plan,
          checked(ScriptLevel.none, ScriptLevel.all),
        );
        expect(reviewed('devanagari'), (false, false));
        expect(reviewed('perso_arabic'), (true, true));
      });

      test('a pass in both credits both, and a fail in both neither', () {
        state.writePlacementV3(
          'hi',
          plan,
          checked(ScriptLevel.none, ScriptLevel.none),
        );
        expect(reviewed('devanagari'), (false, false));
        expect(reviewed('perso_arabic'), (false, false));
        state.writePlacementV3(
          'hi',
          plan,
          checked(ScriptLevel.all, ScriptLevel.all),
        );
        expect(reviewed('devanagari'), (true, true));
        expect(reviewed('perso_arabic'), (true, true));
      });
    });

    test('never changes a skill\'s Leave, Know or Learn', () {
      final before = state.settings.languageSkillsOf('hi');
      final session = finishedRun(<PlacementSkill>{PlacementSkill.read}, true);
      session.write(state, 'hi', plan);
      expect(state.settings.languageSkillsOf('hi'), before);
    });
  });

  group('the paused run', () {
    test('is dropped once the outcome is written', () {
      state.settings.setPlacementRun('hi', '{"events":[]}');
      final session = finishedRun(<PlacementSkill>{PlacementSkill.read}, true);
      session.write(state, 'hi', plan);
      expect(state.settings.placementRunOf('hi'), isNull);
    });

    test('is kept when the write throws', () {
      state.settings.setPlacementRun('hi', '{"events":[]}');
      expect(
        () => state.writePlacementV3('hi', plan, _BrokenResult()),
        throwsStateError,
      );
      expect(state.settings.placementRunOf('hi'), '{"events":[]}');
    });
  });

  group('what is read back from the stored settings', () {
    Map<String, String> stored(String verified, String runs) =>
        <String, String>{'verified_skills': verified, 'placement_runs': runs};

    test('keeps what is well formed and ignores the rest', () {
      final settings = SettingsNotifier()
        ..restore(
          stored(
            '{"hi":["read",3,"bad name!","hear"],"HIN":["read"],'
                '"bn":"read","de":[]}',
            '{"hi":"{\\"events\\":[]}","bn":5,"BAD":"x"}',
          ),
        );
      expect(settings.verifiedSkillsOf('hi'), <String>{'read', 'hear'});
      expect(settings.verifiedSkillsOf('bn'), isEmpty);
      expect(settings.verifiedSkillsOf('de'), isEmpty);
      expect(settings.placementRunOf('hi'), '{"events":[]}');
      expect(settings.placementRunOf('bn'), isNull);
    });

    test('a value that is not a map, or not JSON, changes nothing', () {
      final settings = SettingsNotifier()
        ..setVerifiedSkills('hi', <String>{'read'})
        ..setPlacementRun('hi', 'run');
      settings.restore(stored('[1,2]', 'not json'));
      expect(settings.verifiedSkillsOf('hi'), <String>{'read'});
      expect(settings.placementRunOf('hi'), 'run');
      settings.restore(stored('"read"', '{'));
      expect(settings.verifiedSkillsOf('hi'), <String>{'read'});
      expect(settings.placementRunOf('hi'), 'run');
    });

    test('skill labels: keeps what is well formed and ignores the rest', () {
      final settings = SettingsNotifier()
        ..restore(<String, String>{
          'skill_labels':
              '{"hi":{"read":"sure","say":3,"bad name!":"sure","hear":"a b"},'
              '"HIN":{"read":"sure"},"bn":"sure","de":{}}',
        });
      expect(settings.skillLabelsOf('hi'), <String, String>{'read': 'sure'});
      expect(settings.skillLabelsOf('bn'), isEmpty);
      expect(settings.skillLabelsOf('de'), isEmpty);
    });

    test('skill labels: a value that is not a map, or not JSON, changes '
        'nothing', () {
      final settings = SettingsNotifier()
        ..setSkillLabels('hi', <String, String>{'read': 'sure'});
      settings.restore(const <String, String>{'skill_labels': '[1,2]'});
      expect(settings.skillLabelsOf('hi'), <String, String>{'read': 'sure'});
      settings.restore(const <String, String>{'skill_labels': 'not json'});
      expect(settings.skillLabelsOf('hi'), <String, String>{'read': 'sure'});
    });

    test('skill labels: a backup from before them restores without any, and '
        'a round trip keeps them', () {
      final old = SettingsNotifier()..restore(const <String, String>{});
      expect(old.skillLabelsOf('hi'), isEmpty);

      final source = SettingsNotifier()
        ..setSkillLabels('hi', <String, String>{
          'read': 'verySure',
          'hear': 'notSureYet',
        });
      final copy = SettingsNotifier()..restore(source.toStored());
      expect(copy.skillLabelsOf('hi'), <String, String>{
        'read': 'verySure',
        'hear': 'notSureYet',
      });
    });

    test('settings saved before Find my level had them restore without '
        'either', () {
      final settings = SettingsNotifier()..restore(const <String, String>{});
      expect(settings.verifiedSkillsOf('hi'), isEmpty);
      expect(settings.placementRunOf('hi'), isNull);
    });
  });

  group('the labels the sheet shows', () {
    const skills = <PlacementSkill>[
      PlacementSkill.read,
      PlacementSkill.hear,
      PlacementSkill.say,
    ];

    test(
      'a stored name is shown, but Verified only with the skill\'s mark',
      () {
        state.settings
          ..setSkillLabels('hi', <String, String>{
            'read': 'verified',
            'hear': 'verified',
            'say': 'sure',
          })
          ..setVerifiedSkills('hi', <String>{'hear'});
        final shown = placedLabelsOf(state.settings, 'hi', skills);
        // Read's stored `verified` has no mark behind it: not shown at all.
        expect(shown, <PlacementSkill, AssuranceLabel>{
          PlacementSkill.hear: AssuranceLabel.verified,
          PlacementSkill.say: AssuranceLabel.sure,
        });
      },
    );
  });

  group('what is kept', () {
    test('Verified marks and a paused run are in the stored settings', () {
      state.settings
        ..setVerifiedSkills('hi', <String>{'read', 'hear'})
        ..setPlacementRun('hi', '{"events":[]}');
      final stored = state.settings.toStored();
      expect(stored['verified_skills'], '{"hi":["hear","read"]}');
      expect(stored['placement_runs'], '{"hi":"{\\"events\\":[]}"}');
      state.settings
        ..setVerifiedSkills('hi', <String>{})
        ..setPlacementRun('hi', null);
      expect(state.settings.toStored()['verified_skills'], '{}');
      expect(state.settings.toStored()['placement_runs'], '{}');
    });
  });
}

/// A result whose outcome cannot be read, as a write that fails part-way.
class _BrokenResult extends V3Result {
  _BrokenResult()
    : super(
        skills: const <V3SkillResult>[],
        levels: PlacementLevels(10, maxParts: 20),
        readout: null,
        script: null,
        items: 0,
        seconds: 0,
        endReason: null,
      );

  @override
  Map<PlacementSkill, SkillAssurance> assurances({
    Map<PlacementSkill, int> overrides = const <PlacementSkill, int>{},
    int scripts = 0,
    int readByWords = -1,
  }) => throw StateError('the outcome cannot be read');
}
