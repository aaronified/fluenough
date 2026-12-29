import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../network/download_hold.dart';
import '../network/retry_policy.dart';

/// Why a file could not be downloaded (ADR-0037).
enum FetchFailure {
  /// GitHub could not be reached, or the connection broke part-way: no
  /// network, or one that goes nowhere.
  offline,

  /// GitHub refused for now: too many requests from this network.
  rateLimited,

  /// GitHub has no such file: it was removed after the index was read.
  notFound,

  /// GitHub answered with something that is not the file: an error, a
  /// file too large, or one that does not match the index's hash.
  badReply,
}

/// A downloaded file's bytes, or why there are none.
class Fetched {
  const Fetched(Uint8List this.bytes) : failure = null, cause = null;

  const Fetched.failed(FetchFailure this.failure, {this.cause}) : bytes = null;

  final Uint8List? bytes;
  final FetchFailure? failure;

  /// The exception's type behind a [FetchFailure.offline], such as
  /// `SocketException`, for the log. The learner sees only [failure].
  final String? cause;

  bool get ok => bytes != null;
}

/// Where the decks come from: the decks repository's `main` branch, path by
/// path, `decks/index.json` first. Narrow enough that tests fake it; only
/// `main.dart` names the one that reaches GitHub.
abstract interface class DeckFetcher {
  /// Downloads [path], such as `decks/index.json`. Never throws: a failure
  /// is a [Fetched.failed]. With [fresh], any copy a cache between GitHub
  /// and the phone holds is bypassed: asked for only when a file did not
  /// match the index, so that the cache serves every first request.
  Future<Fetched> fetch(String path, {bool fresh = false});
}

/// No network: every download fails as [FetchFailure.offline]. The
/// default, so that no test or gallery state reaches GitHub.
class NullDeckFetcher implements DeckFetcher {
  const NullDeckFetcher();

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async =>
      const Fetched.failed(FetchFailure.offline);
}

/// Files held in memory, by path, as GitHub would serve them: for the
/// gallery, which never reaches the network. While [failure] is set, every
/// download fails that way.
class MemoryDeckFetcher implements DeckFetcher {
  MemoryDeckFetcher(this.files, {this.failure});

  final Map<String, String> files;
  FetchFailure? failure;

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) async {
    if (failure case final failure?) return Fetched.failed(failure);
    final text = files[path];
    if (text == null) return const Fetched.failed(FetchFailure.notFound);
    return Fetched(Uint8List.fromList(utf8.encode(text)));
  }
}

/// The decks on GitHub, from `raw.githubusercontent.com` through dart:io's
/// own client, as the update check reaches GitHub (ADR-0017). No account
/// and no token.
///
/// What GitHub learns is the phone's address, which files it asked for, and
/// [userAgent]. Nothing else is sent.
class GitHubDeckFetcher implements DeckFetcher {
  GitHubDeckFetcher({
    required this.userAgent,
    Uri? base,
    this.timeout = const Duration(minutes: 2),
    this.maxBytes = 32 * 1024 * 1024,
    this.retryDelays = RetryPolicy.standardDelays,
    this.hold,
    Future<void> Function(Duration)? sleep,
  }) : base = base ?? defaultBase,
       _retry = RetryPolicy(
         delays: retryDelays,
         sleep: sleep ?? RetryPolicy.standard.sleep,
       );

  /// The `main` branch of the decks repository, aaronified/fluenough-decks,
  /// which the app downloads its decks and dictionaries from: the latest ones,
  /// not those of the app's release (ADR-0037). Releases 0.9.0 to 0.20.0 read
  /// the `decks-live` branch of the app's repository, which mirrors this one
  /// for a limited time; older ones read the frozen copy on that repository's
  /// `main`.
  static final Uri defaultBase = Uri.https(
    'raw.githubusercontent.com',
    '/aaronified/fluenough-decks/main/',
  );

  final Uri base;

  /// Sent as the User-Agent: `fluenough/0.3.4`.
  final String userAgent;

  /// How long one file may take, from connecting to the last byte.
  final Duration timeout;

  /// The most a file may be. The largest deck is far under it, and the
  /// largest font (Noto Sans SC, 17.8 MB, #611) is under it too; more is
  /// neither.
  final int maxBytes;

  /// The waits before each retry of a file that failed as
  /// [FetchFailure.offline] or with a server error: a dropped connection is
  /// tried again after each, from the byte it reached where the server
  /// allows it, then reported. Empty for no retries.
  final List<Duration> retryDelays;

  /// Keeps the app running while a file downloads, so that leaving the app
  /// does not cut it off. Null where nothing needs holding.
  final DownloadHold? hold;

  final RetryPolicy _retry;

  /// One client for every file, so that the connection to GitHub is kept
  /// alive between them. Made on the first download.
  HttpClient? _client;

  /// Closes the connection kept for the next file. A later [fetch] opens a
  /// new one.
  void close() {
    _client?.close(force: true);
    _client = null;
  }

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) {
    final hold = this.hold;
    return hold == null
        ? _fetchRetrying(path, fresh)
        : hold.during(() => _fetchRetrying(path, fresh));
  }

  Future<Fetched> _fetchRetrying(String path, bool fresh) {
    // The bytes that arrived before a connection dropped, kept across the
    // tries so that the next asks only for the rest.
    final got = BytesBuilder(copy: false);
    // One address for every try, so that a cache buster is not new each time.
    final uri = uriFor(path, fresh: fresh);
    // Only a dropped connection or a server error is worth another try: a
    // 404, a rate limit or a file too large would answer the same.
    return _retry.run<Fetched>(
      (_) => _fetchOnce(uri, got),
      retryResult: (f) =>
          f.failure == FetchFailure.offline || f.cause == _server,
    );
  }

  /// The [Fetched.cause] of a server error, which is a
  /// [FetchFailure.badReply] unless it passes on a retry.
  static const String _server = 'ServerError';

  /// The address of [path]. [fresh] adds a query nothing has cached, so that
  /// `raw.githubusercontent.com` answers from the branch as it is now: its
  /// cache holds a file for minutes, so a file and the index read just before
  /// it can come from different moments.
  Uri uriFor(String path, {bool fresh = false}) {
    final uri = base.resolve(path);
    return fresh ? withCacheBuster(uri) : uri;
  }

  /// [uri] with a query nothing has cached.
  static Uri withCacheBuster(Uri uri) => uri.replace(
    queryParameters: <String, String>{
      'cb': DateTime.now().microsecondsSinceEpoch.toString(),
    },
  );

  Future<Fetched> _fetchOnce(Uri uri, BytesBuilder got) async {
    final client = _client ??= HttpClient()..connectionTimeout = timeout;
    final attempt = _Attempt();
    try {
      return await _get(client, uri, got, attempt).timeout(timeout);
    } on _TooLarge {
      return const Fetched.failed(FetchFailure.badReply);
    } catch (e) {
      attempt.over = true;
      // No network, no DNS, a refused connection, a failed TLS handshake,
      // the connection closing part-way, or the timeout: GitHub was not
      // reached, or not all the way.
      return Fetched.failed(
        FetchFailure.offline,
        cause: e.runtimeType.toString(),
      );
    }
  }

  Future<Fetched> _get(
    HttpClient client,
    Uri uri,
    BytesBuilder bytes,
    _Attempt attempt,
  ) async {
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.userAgentHeader, userAgent);
    var resumed = bytes.length;
    if (resumed > 0) {
      // Resuming: the offset counts the file's own bytes, not a gzipped
      // copy of them.
      request.headers.set(HttpHeaders.rangeHeader, 'bytes=$resumed-');
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
    }
    final response = await request.close();
    // A try that timed out is over: it must not touch the bytes a later one
    // is building.
    if (attempt.over) throw const _Superseded();
    final status = response.statusCode;
    if (status == HttpStatus.ok) {
      // The whole file, whether or not a Range was asked: start again.
      bytes.clear();
      resumed = 0;
    } else if (status != HttpStatus.partialContent || resumed == 0) {
      // Drain, so the connection closes cleanly.
      await response.drain<void>().catchError((_) {});
      if (status == HttpStatus.requestedRangeNotSatisfiable) {
        bytes.clear();
        return const Fetched.failed(FetchFailure.offline, cause: 'BadRange');
      }
      if (RetryPolicy.isTransientStatus(status)) {
        return const Fetched.failed(FetchFailure.badReply, cause: _server);
      }
      return Fetched.failed(failureFor(status));
    }
    await for (final chunk in response) {
      if (attempt.over) throw const _Superseded();
      bytes.add(chunk);
      if (bytes.length > maxBytes) throw const _TooLarge();
    }
    final expected = response.contentLength;
    // A body cut short of what the server said is a broken connection. A
    // compressed reply is unzipped as it arrives, and its Content-Length is
    // the compressed size, so it cannot be compared: GitHub gzips every
    // file. The SHA-256 in the index still catches a file cut short.
    if (response.compressionState ==
            HttpClientResponseCompressionState.notCompressed &&
        expected >= 0 &&
        bytes.length - resumed != expected) {
      return const Fetched.failed(FetchFailure.offline, cause: 'ShortBody');
    }
    return Fetched(bytes.takeBytes());
  }

  /// What an HTTP [status] other than 200 means here. GitHub answers 429,
  /// and sometimes 403, when one address asks too often.
  static FetchFailure failureFor(int status) => switch (status) {
    HttpStatus.notFound => FetchFailure.notFound,
    HttpStatus.tooManyRequests ||
    HttpStatus.forbidden => FetchFailure.rateLimited,
    _ => FetchFailure.badReply,
  };
}

/// One try at a file, marked over once it failed or timed out, so that its
/// stream, which may still be running, stops writing into the shared bytes.
class _Attempt {
  bool over = false;
}

class _Superseded implements Exception {
  const _Superseded();
}

class _TooLarge implements Exception {
  const _TooLarge();
}
