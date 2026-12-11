import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// How a download answers a dropped connection: a few more tries over a few
/// seconds, then the failure is reported as it always was. One policy for
/// every download (decks, dictionaries, fonts, pictures, speech packs, deck
/// links), so that they all give up alike.
///
/// Only what can pass is retried: a connection that fails, resets or times
/// out ([isTransientError]) and a server error ([isTransientStatus]). A 4xx
/// would answer the same again, so it never is.
class RetryPolicy {
  const RetryPolicy({this.delays = standardDelays, this.sleep = _sleep});

  /// The waits before each retry: about seven seconds in all, over four
  /// attempts.
  static const List<Duration> standardDelays = <Duration>[
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  static const RetryPolicy standard = RetryPolicy();

  /// No retries.
  static const RetryPolicy none = RetryPolicy(delays: <Duration>[]);

  /// The waits before each retry; its length is the number of retries.
  final List<Duration> delays;

  /// Waits [delays]'s duration; a test passes one that only records it.
  final Future<void> Function(Duration) sleep;

  static Future<void> _sleep(Duration wait) => Future<void>.delayed(wait);

  /// Whether [e] is a connection that dropped, reset or timed out.
  static bool isTransientError(Object e) =>
      e is HttpStatusException
      ? isTransientStatus(e.status)
      : e is SocketException ||
            e is TimeoutException ||
            e is HttpException ||
            e is HandshakeException ||
            e is http.ClientException;

  /// Whether an HTTP [status] is the server failing for now.
  static bool isTransientStatus(int status) => status >= 500 && status <= 599;

  /// Runs [body] (told which attempt it is, from 0) until it answers, then
  /// returns what it answered. A throw that [retryOn] (default
  /// [isTransientError]) accepts, or an answer that [retryResult] accepts,
  /// is tried again after the next of [delays]; once those are spent, the
  /// last throw is rethrown and the last answer returned.
  Future<T> run<T>(
    Future<T> Function(int attempt) body, {
    bool Function(Object error)? retryOn,
    bool Function(T result)? retryResult,
  }) async {
    final retryable = retryOn ?? isTransientError;
    for (var attempt = 0; ; attempt++) {
      final spent = attempt >= delays.length;
      try {
        final result = await body(attempt);
        if (spent || retryResult == null || !retryResult(result)) {
          return result;
        }
      } catch (e) {
        if (spent || !retryable(e)) rethrow;
      }
      await sleep(delays[attempt]);
    }
  }
}

/// An HTTP answer that was not the file, thrown so that [RetryPolicy] can
/// tell a server failing for now (5xx) from one that refuses (4xx).
class HttpStatusException implements HttpException {
  const HttpStatusException(this.status, this.message, {this.uri});

  final int status;

  @override
  final String message;

  @override
  final Uri? uri;

  @override
  String toString() => 'HttpException: $message, uri = $uri';
}
