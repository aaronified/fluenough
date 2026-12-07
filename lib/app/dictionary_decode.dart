import 'dart:isolate';
import 'dart:typed_data';

import '../core/dictionary/pack_reader.dart';

/// Unzips and splits a dictionary shard on an isolate of its own: a shard is
/// a megabyte or more of text, and on the UI isolate each new one stuttered
/// the Words tab as it scrolled. If the isolate cannot start or fails, the
/// shard is decoded in place, so the lines are the same either way (a shard
/// that cannot be read throws from the reader as before).
Future<List<String>> shardInIsolate(
  Uint8List bytes, {
  void Function(String message)? onFallback,
}) async {
  try {
    return await Isolate.run(() => decodeShardLines(bytes));
  } catch (e) {
    onFallback?.call('Dictionary shard: decoding on an isolate failed: $e');
    return decodeShardLines(bytes);
  }
}
