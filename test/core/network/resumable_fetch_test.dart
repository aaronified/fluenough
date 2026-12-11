// GitHubDeckFetcher against a local server that drops the connection part
// way: it goes on from the byte it reached when the server allows it, tries
// four times at most with 1, 2 and 4 seconds between, and never retries a
// 404.

import 'dart:io';

import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:flutter_test/flutter_test.dart';

final List<int> _data = <int>[for (var i = 0; i < 4000; i++) (i * 7) & 0xff];

void main() {
  late HttpServer server;
  late List<String?> ranges;
  late Future<void> Function(HttpRequest request, int n) serve;

  setUp(() async {
    ranges = <String?>[];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      ranges.add(request.headers.value('range'));
      try {
        await serve(request, ranges.length);
      } catch (_) {
        // The client went away.
      }
    });
  });

  tearDown(() => server.close(force: true));

  GitHubDeckFetcher fetcher({
    List<Duration> delays = const <Duration>[
      Duration.zero,
      Duration.zero,
      Duration.zero,
    ],
    List<Duration>? waited,
  }) => GitHubDeckFetcher(
    userAgent: 'fluenough/test',
    base: Uri.parse('http://127.0.0.1:${server.port}/'),
    retryDelays: delays,
    sleep: waited == null ? null : (d) async => waited.add(d),
  );

  /// Says it will send the whole file, sends [sent] bytes and hangs up.
  Future<void> dropAfter(HttpRequest request, int sent) async {
    final socket = await request.response.detachSocket(writeHeaders: false);
    socket.write('HTTP/1.1 200 OK\r\ncontent-length: ${_data.length}\r\n\r\n');
    socket.add(_data.sublist(0, sent));
    await socket.flush();
    // Let the bytes reach the client before the hang-up.
    await Future<void>.delayed(const Duration(milliseconds: 30));
    socket.destroy();
  }

  /// Serves the file, from the byte a Range asks for.
  Future<void> serveFrom(HttpRequest request) async {
    final res = request.response;
    var from = 0;
    final range = request.headers.value('range');
    if (range != null) {
      from = int.parse(range.substring('bytes='.length).split('-').first);
      res.statusCode = HttpStatus.partialContent;
    }
    final body = _data.sublist(from);
    res.contentLength = body.length;
    res.add(body);
    await res.close();
  }

  test('goes on from the byte a dropped connection reached', () async {
    serve = (request, n) =>
        n == 1 ? dropAfter(request, 1500) : serveFrom(request);
    final fetched = await fetcher().fetch('decks/x.yaml');
    expect(fetched.failure, isNull);
    expect(fetched.bytes, _data);
    expect(ranges.length, 2);
    expect(ranges.first, isNull);
    final from = int.parse(
      ranges.last!.substring('bytes='.length).replaceAll('-', ''),
    );
    expect(from, greaterThan(0));
    expect(from, lessThanOrEqualTo(1500));
  });

  test(
    'starts again when the server ignores the Range and sends all',
    () async {
      serve = (request, n) async {
        if (n == 1) return dropAfter(request, 1500);
        final res = request.response;
        res.contentLength = _data.length;
        res.add(_data);
        await res.close();
      };
      final fetched = await fetcher().fetch('decks/x.yaml');
      expect(fetched.bytes, _data);
      expect(ranges.length, 2);
      expect(ranges.last, isNotNull);
    },
  );

  test('gives up after four attempts, waiting 1, 2 and 4 seconds, and says '
      'offline', () async {
    final waited = <Duration>[];
    serve = (request, n) => dropAfter(request, 100);
    final fetched = await fetcher(
      delays: const <Duration>[
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
      ],
      waited: waited,
    ).fetch('decks/x.yaml');
    expect(fetched.failure, FetchFailure.offline);
    expect(ranges.length, 4);
    expect(waited, const <Duration>[
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ]);
  });

  test('does not retry a 404', () async {
    serve = (request, n) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    };
    final fetched = await fetcher().fetch('decks/x.yaml');
    expect(fetched.failure, FetchFailure.notFound);
    expect(ranges.length, 1);
  });

  test('retries a 503, then reports a bad reply after four attempts', () async {
    serve = (request, n) async {
      request.response.statusCode = HttpStatus.serviceUnavailable;
      await request.response.close();
    };
    final fetched = await fetcher().fetch('decks/x.yaml');
    expect(fetched.failure, FetchFailure.badReply);
    expect(ranges.length, 4);
  });

  test('a 503 that passes is a file', () async {
    serve = (request, n) async {
      if (n == 1) {
        request.response.statusCode = HttpStatus.badGateway;
        await request.response.close();
        return;
      }
      await serveFrom(request);
    };
    final fetched = await fetcher().fetch('decks/x.yaml');
    expect(fetched.bytes, _data);
    expect(ranges.length, 2);
  });
}
