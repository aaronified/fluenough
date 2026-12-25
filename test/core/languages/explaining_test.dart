/// The rule for the language that explains a course, and for the language
/// that fills in for a unit not written in it (ADR-0064).
library;

import 'package:fluenough/core/languages/explaining.dart';
import 'package:flutter_test/flutter_test.dart';

/// The language that explains [course] of [offered], with [read] as each
/// language's Read level (none for one never asked about).
String? _use(
  List<String> offered, {
  String course = 'te',
  String app = 'ta',
  Map<String, int> read = const <String, int>{},
  String? chosen,
  String? usual,
  List<String> order = const <String>[],
}) => explainingLanguage(
  course: course,
  offered: offered,
  app: app,
  readLevel: (code) => read[code],
  chosen: chosen,
  usual: usual,
  order: order,
);

/// The language that fills in for [use], of the languages [units] counts.
String _fallback(
  String use,
  Map<String, int> units, {
  Map<String, int> read = const <String, int>{},
}) => fallbackLanguage(
  course: 'te',
  use: use,
  offered: units.keys,
  app: 'ta',
  readLevel: (code) => read[code],
  units: (code) => units[code] ?? 0,
);

void main() {
  group('the language that explains a course', () {
    test('the learner\'s own choice comes first', () {
      expect(_use(<String>['en', 'hi', 'bn'], chosen: 'bn', usual: 'hi'), 'bn');
      // A choice the course is not made in is not one.
      expect(_use(<String>['en', 'hi'], chosen: 'bn', usual: 'hi'), 'hi');
    });

    test('then the usual language, or the app\'s while none is set', () {
      expect(_use(<String>['en', 'hi'], usual: 'hi'), 'hi');
      expect(_use(<String>['en', 'hi'], app: 'hi'), 'hi');
      expect(_use(<String>['en', 'hi'], app: 'hi', usual: ''), 'hi');
    });

    test('then the best read, ties going by the learner\'s order', () {
      const read = <String, int>{'bn': ReadLevel.getBy, 'hi': ReadLevel.well};
      expect(_use(<String>['bn', 'hi'], read: read), 'hi');
      expect(
        _use(
          <String>['bn', 'hi'],
          read: const <String, int>{'bn': 3, 'hi': 3},
          order: const <String>['hi', 'bn'],
        ),
        'hi',
      );
    });

    test('the app\'s language reads above I get by and below Well', () {
      expect(
        _use(
          <String>['bn', 'hi'],
          app: 'bn',
          usual: 'ta',
          read: const <String, int>{'hi': ReadLevel.getBy},
        ),
        'bn',
      );
      expect(
        _use(
          <String>['bn', 'hi'],
          app: 'bn',
          usual: 'ta',
          read: const <String, int>{'hi': ReadLevel.well},
        ),
        'hi',
      );
    });

    test('then one read a little', () {
      expect(
        _use(
          <String>['en', 'bn'],
          read: const <String, int>{'bn': ReadLevel.little},
        ),
        'bn',
      );
    });

    test('then English, and where there is none the first offered', () {
      expect(
        _use(
          <String>['kn', 'en'],
          read: const <String, int>{'kn': ReadLevel.notYet},
        ),
        'en',
      );
      expect(_use(<String>['kn']), 'kn');
    });

    test('a course is never explained in its own language', () {
      expect(
        _use(
          <String>['hi', 'en'],
          course: 'hi',
          app: 'hi',
          chosen: 'hi',
          usual: 'hi',
          read: const <String, int>{'hi': ReadLevel.well},
        ),
        'en',
      );
      expect(_use(<String>['hi'], course: 'hi'), isNull);
    });
  });

  group('the language that fills in', () {
    test('is another the learner reads that has more units', () {
      expect(
        _fallback(
          'bn',
          <String, int>{'bn': 10, 'hi': 30, 'en': 20},
          read: const <String, int>{'hi': ReadLevel.getBy, 'en': 3},
        ),
        'hi',
      );
    });

    test('is else English', () {
      expect(
        _fallback(
          'bn',
          <String, int>{'bn': 10, 'hi': 30},
          read: const <String, int>{'hi': ReadLevel.little},
        ),
        'en',
      );
      expect(
        _fallback(
          'bn',
          <String, int>{'bn': 10, 'hi': 5},
          read: const <String, int>{'hi': ReadLevel.well},
        ),
        'en',
      );
    });

    test('the decks are taken from it, then from English', () {
      expect(
        explainingChain(course: 'te', use: 'bn', fallback: 'hi'),
        <String>['bn', 'hi', 'en'],
      );
      expect(
        explainingChain(course: 'te', use: 'en', fallback: 'en'),
        <String>['en'],
      );
      expect(
        explainingChain(course: 'en', use: 'hi', fallback: 'en'),
        <String>['hi'],
      );
    });
  });
}
