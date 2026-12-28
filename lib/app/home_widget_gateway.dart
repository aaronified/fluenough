/// The phone's home-screen widget, as the app needs it: an interface so that
/// tests, the web build, iOS and the desktop need no plugin (docs/adr/0007).
/// `lib/app/plugin_home_widget_gateway.dart` is the implementation on
/// Android, and only `lib/main.dart` names it (#108).
abstract interface class HomeWidgetGateway {
  /// Whether this build has a home-screen widget at all: Android only.
  bool get supported;

  /// Whether the widget is on the home screen.
  Future<bool> isAdded();

  /// Whether the phone can add the widget from the app.
  Future<bool> canAdd();

  /// Opens the phone's own box to add the widget.
  Future<void> add();

  /// Stores [data] where the widget reads it.
  Future<void> save(Map<String, String> data);

  /// Has the widget drawn again from what is stored.
  Future<void> redraw();

  /// Replaces the times the phone has the widget drawn again by itself, with
  /// no help from the app.
  Future<void> scheduleRedraws(List<DateTime> times);

  /// Called when the learner taps the medium widget's Start button while the
  /// app is running. Null clears it.
  void Function()? get onStart;
  set onStart(void Function()? callback);

  /// Whether the app was started by the Start button (its tap arrives before
  /// [onStart] is set).
  Future<bool> launchedByStart();
}

/// No widget: the web build, iOS, the desktop, and Android if the plugin
/// could not start.
class NullHomeWidgetGateway implements HomeWidgetGateway {
  const NullHomeWidgetGateway();

  @override
  bool get supported => false;

  @override
  Future<bool> isAdded() async => false;

  @override
  Future<bool> canAdd() async => false;

  @override
  Future<void> add() async {}

  @override
  Future<void> save(Map<String, String> data) async {}

  @override
  Future<void> redraw() async {}

  @override
  Future<void> scheduleRedraws(List<DateTime> times) async {}

  @override
  void Function()? get onStart => null;

  @override
  set onStart(void Function()? callback) {}

  @override
  Future<bool> launchedByStart() async => false;
}
