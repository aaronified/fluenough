import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../core/decks/deck_fetch.dart';
import '../core/network/retry_policy.dart';

/// The decks on GitHub, fetched by the browser: `GitHubDeckFetcher` reads
/// them through dart:io's client, which a browser does not have.
/// `raw.githubusercontent.com` answers with `access-control-allow-origin: *`,
/// so a page on github.io may read it. A dropped connection is retried as
/// `GitHubDeckFetcher` does; the browser sets the User-Agent itself.
class WebDeckFetcher implements DeckFetcher {
  WebDeckFetcher({
    http.Client? client,
    Uri? base,
    this.timeout = const Duration(minutes: 2),
    this.maxBytes = 32 * 1024 * 1024,
    this.retryDelays = RetryPolicy.standardDelays,
    Future<void> Function(Duration)? sleep,
  }) : _client = client ?? http.Client(),
       base = base ?? GitHubDeckFetcher.defaultBase,
       _retry = RetryPolicy(
         delays: retryDelays,
         sleep: sleep ?? RetryPolicy.standard.sleep,
       );

  final http.Client _client;
  final Uri base;
  final Duration timeout;
  final int maxBytes;
  final List<Duration> retryDelays;
  final RetryPolicy _retry;

  @override
  Future<Fetched> fetch(String path, {bool fresh = false}) =>
      _retry.run<Fetched>(
        (_) => _fetchOnce(path, fresh),
        // A dropped connection or a server error; never a 404 or a limit.
        retryResult: (f) =>
            f.failure == FetchFailure.offline || f.cause == 'ServerError',
      );

  Future<Fetched> _fetchOnce(String path, bool fresh) async {
    try {
      final uri = base.resolve(path);
      final response = await _client
          .get(fresh ? GitHubDeckFetcher.withCacheBuster(uri) : uri)
          .timeout(timeout);
      if (RetryPolicy.isTransientStatus(response.statusCode)) {
        return const Fetched.failed(
          FetchFailure.badReply,
          cause: 'ServerError',
        );
      }
      if (response.statusCode != 200) {
        return Fetched.failed(
          GitHubDeckFetcher.failureFor(response.statusCode),
        );
      }
      if (response.bodyBytes.length > maxBytes) {
        return const Fetched.failed(FetchFailure.badReply);
      }
      return Fetched(Uint8List.fromList(response.bodyBytes));
    } catch (e) {
      return Fetched.failed(
        FetchFailure.offline,
        cause: e.runtimeType.toString(),
      );
    }
  }
}
