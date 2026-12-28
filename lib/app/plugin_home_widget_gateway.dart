import 'dart:async';

import 'package:home_widget/home_widget.dart';

import '../core/widget/home_widget_summary.dart';
import 'home_widget_gateway.dart';

/// [HomeWidgetGateway] through the `home_widget` plugin (#108, owner,
/// 2026-11-27), on Android.
///
/// Only `lib/main.dart` imports this file, and only on Android, so the web
/// build, which starts from `lib/main_web.dart`, never reaches the plugin.
/// The widget itself, `DueWidgetProvider`, is native code that
/// `tools/brand_android.py` writes into the generated android/ from
/// `tools/android_templates/widget/`: the small `DueWidgetProvider` and the
/// medium `DueMediumWidgetProvider`.
class PluginHomeWidgetGateway implements HomeWidgetGateway {
  PluginHomeWidgetGateway();

  StreamSubscription<Uri?>? _clicks;
  void Function()? _onStart;

  @override
  bool get supported => true;

  @override
  void Function()? get onStart => _onStart;

  @override
  set onStart(void Function()? callback) {
    _onStart = callback;
    _clicks?.cancel();
    _clicks = null;
    if (callback == null) return;
    _clicks = HomeWidget.widgetClicked.listen((uri) {
      if (HomeWidgetKeys.isStart(uri)) callback();
    });
  }

  @override
  Future<bool> launchedByStart() async => HomeWidgetKeys.isStart(
    await HomeWidget.initiallyLaunchedFromHomeWidget(),
  );

  @override
  Future<bool> isAdded() async =>
      (await HomeWidget.getInstalledWidgets()).isNotEmpty;

  @override
  Future<bool> canAdd() async =>
      await HomeWidget.isRequestPinWidgetSupported() ?? false;

  @override
  Future<void> add() =>
      HomeWidget.requestPinWidget(androidName: HomeWidgetKeys.androidName);

  @override
  Future<void> save(Map<String, String> data) async {
    for (final MapEntry(:key, :value) in data.entries) {
      await HomeWidget.saveWidgetData<String>(key, value);
    }
  }

  @override
  Future<void> redraw() async {
    await HomeWidget.updateWidget(androidName: HomeWidgetKeys.androidName);
    await HomeWidget.updateWidget(
      androidName: HomeWidgetKeys.mediumAndroidName,
    );
  }

  @override
  Future<void> scheduleRedraws(List<DateTime> times) async {
    await HomeWidget.scheduleWidgetUpdates(
      times,
      androidName: HomeWidgetKeys.androidName,
    );
    await HomeWidget.scheduleWidgetUpdates(
      times,
      androidName: HomeWidgetKeys.mediumAndroidName,
    );
  }
}
