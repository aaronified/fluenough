import 'package:flutter/services.dart';

import '../core/network/download_hold.dart';

/// [BackgroundWork] on Android: a foreground service, `DownloadService`,
/// through the app's channel `app.fluenough/downloads`. Its Kotlin side is
/// written by `tools/brand_android.py`. The service only keeps the process
/// alive, so that downloads go on when the app is left; the downloads
/// themselves stay in Dart, and their progress is the state the app already
/// holds. Where there is no such channel (tests, other platforms) a call
/// throws, which [DownloadHold] logs and goes on without.
class ChannelBackgroundWork implements BackgroundWork {
  ChannelBackgroundWork({this.channel = defaultChannel});

  static const MethodChannel defaultChannel = MethodChannel(
    'app.fluenough/downloads',
  );

  final MethodChannel channel;

  @override
  Future<void> start() => channel.invokeMethod<void>('start');

  @override
  Future<void> stop() => channel.invokeMethod<void>('stop');
}
