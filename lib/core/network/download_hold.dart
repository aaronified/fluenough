import 'dart:async';

/// Something that keeps the app's process running while downloads are under
/// way (on Android, a foreground service). Narrow so that tests fake it.
abstract interface class BackgroundWork {
  Future<void> start();
  Future<void> stop();
}

/// Starts [BackgroundWork] when the first download begins and stops it
/// [linger] after the last one ends, so that a run of files, which ends and
/// begins again between each, holds it once. A failure to start or stop is
/// reported to [log] and never reaches the download: it then goes on as it
/// did, and only stops when the app is left.
class DownloadHold {
  DownloadHold(
    this._work, {
    this.linger = const Duration(seconds: 20),
    this.log,
  });

  final BackgroundWork _work;
  final Duration linger;
  final void Function(String message)? log;

  int _active = 0;
  bool _held = false;
  Timer? _release;

  /// Whether the work is started.
  bool get holding => _held;

  /// Runs [body] with the work started.
  Future<T> during<T>(Future<T> Function() body) async {
    _release?.cancel();
    _release = null;
    _active++;
    if (!_held) {
      _held = true;
      // A start that failed is tried again by the next download.
      if (!await _guard('start', _work.start)) _held = false;
    }
    try {
      return await body();
    } finally {
      _active--;
      if (_active == 0) _release = Timer(linger, _stop);
    }
  }

  Future<void> _stop() async {
    _release = null;
    if (_active > 0 || !_held) return;
    _held = false;
    await _guard('stop', _work.stop);
  }

  Future<bool> _guard(String what, Future<void> Function() call) async {
    try {
      await call();
      return true;
    } catch (e) {
      log?.call('DownloadHold: $what failed: $e');
      return false;
    }
  }
}
