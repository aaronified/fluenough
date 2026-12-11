// The shared retry policy for downloads, and the hold that keeps the app
// running while they go on: what is retried, how often, after what waits,
// and what is never retried.

import 'dart:async';
import 'dart:io';

import 'package:fluenough/core/network/download_hold.dart';
import 'package:fluenough/core/network/retry_policy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _Work implements BackgroundWork {
  final List<String> calls = <String>[];
  bool failStart = false;

  @override
  Future<void> start() async {
    calls.add('start');
    if (failStart) throw StateError('no service');
  }

  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  group('RetryPolicy', () {
    late List<Duration> waits;
    late RetryPolicy policy;

    setUp(() {
      waits = <Duration>[];
      policy = RetryPolicy(sleep: (d) async => waits.add(d));
    });

    test(
      'tries again after 1, 2 and 4 seconds, four attempts in all',
      () async {
        var attempts = 0;
        await expectLater(
          policy.run<int>((_) async {
            attempts++;
            throw const SocketException('Connection reset by peer');
          }),
          throwsA(isA<SocketException>()),
        );
        expect(attempts, 4);
        expect(waits, const <Duration>[
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 4),
        ]);
      },
    );

    test(
      'answers as soon as a try gets through, telling it which try',
      () async {
        final seen = <int>[];
        final result = await policy.run<String>((attempt) async {
          seen.add(attempt);
          if (attempt < 2) throw TimeoutException('stalled');
          return 'done';
        });
        expect(result, 'done');
        expect(seen, <int>[0, 1, 2]);
        expect(waits.length, 2);
      },
    );

    test('retries a dropped connection and a server error, never a 4xx', () {
      for (final e in <Object>[
        const SocketException('reset'),
        TimeoutException('slow'),
        const HttpException('Connection closed while receiving data'),
        http.ClientException('Connection reset'),
        const HttpStatusException(503, 'unavailable'),
        const HttpStatusException(500, 'broken'),
      ]) {
        expect(RetryPolicy.isTransientError(e), isTrue, reason: '$e');
      }
      for (final e in <Object>[
        const HttpStatusException(404, 'gone'),
        const HttpStatusException(403, 'limited'),
        const HttpStatusException(429, 'too many'),
        const FormatException('not a manifest'),
        StateError('bug'),
      ]) {
        expect(RetryPolicy.isTransientError(e), isFalse, reason: '$e');
      }
      expect(RetryPolicy.isTransientStatus(502), isTrue);
      expect(RetryPolicy.isTransientStatus(404), isFalse);
      expect(RetryPolicy.isTransientStatus(200), isFalse);
    });

    test('does not retry a 404: one attempt, no wait', () async {
      var attempts = 0;
      await expectLater(
        policy.run<int>((_) async {
          attempts++;
          throw const HttpStatusException(404, 'gone');
        }),
        throwsA(isA<HttpStatusException>()),
      );
      expect(attempts, 1);
      expect(waits, isEmpty);
    });

    test('retries an answer the caller calls transient, then returns the '
        'last one', () async {
      var attempts = 0;
      final result = await policy.run<int>(
        (_) async => 500 + ++attempts,
        retryResult: (status) => RetryPolicy.isTransientStatus(status),
      );
      expect(attempts, 4);
      expect(result, 504);
      expect(waits.length, 3);
    });

    test('none tries once', () async {
      var attempts = 0;
      await expectLater(
        RetryPolicy.none.run<int>((_) async {
          attempts++;
          throw const SocketException('reset');
        }),
        throwsA(isA<SocketException>()),
      );
      expect(attempts, 1);
    });
  });

  group('DownloadHold', () {
    const linger = Duration(milliseconds: 40);
    const past = Duration(milliseconds: 150);

    test('starts once for downloads that overlap and stops after the last '
        'has ended', () async {
      final work = _Work();
      final hold = DownloadHold(work, linger: linger);
      final gate = Completer<void>();
      final a = hold.during(() => gate.future);
      final b = hold.during(() async => 1);
      await b;
      expect(hold.holding, isTrue);
      await Future<void>.delayed(past);
      // One is still running: nothing stopped.
      expect(work.calls, <String>['start']);
      gate.complete();
      await a;
      await Future<void>.delayed(past);
      expect(work.calls, <String>['start', 'stop']);
      expect(hold.holding, isFalse);
    });

    test(
      'a download that begins within the linger keeps the same hold',
      () async {
        final work = _Work();
        final hold = DownloadHold(work, linger: linger);
        await hold.during(() async {});
        await hold.during(() async {});
        await Future<void>.delayed(past);
        expect(work.calls, <String>['start', 'stop']);
      },
    );

    test('a failing start is logged and the download goes on', () async {
      final work = _Work()..failStart = true;
      final log = <String>[];
      final hold = DownloadHold(work, linger: linger, log: log.add);
      expect(await hold.during(() async => 7), 7);
      expect(log.single, contains('start failed'));
    });

    test('a download that throws still releases the hold', () async {
      final work = _Work();
      final hold = DownloadHold(work, linger: linger);
      await expectLater(
        hold.during<void>(() async => throw StateError('x')),
        throwsStateError,
      );
      await Future<void>.delayed(past);
      expect(work.calls, <String>['start', 'stop']);
    });
  });
}
