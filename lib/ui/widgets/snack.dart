import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';

/// Shows [message] as the app's toast, replacing any already showing.
///
/// It sits at the top, just under where an app bar ends, not at the bottom
/// as a SnackBar does: there it covered the buttons a learner presses next.
/// Taps go through it to whatever is under it, so it never stands in the way
/// of a button. It goes after [AppToast.showFor]. Screen readers announce
/// it.
///
/// With [actionLabel] and [onAction], such as Undo, it has that button, takes
/// the taps on itself, and stays for [AppToast.showWithAction] or until the
/// next tap elsewhere, so that its Undo never takes back what came after.
///
/// With [atBottom] it sits at the bottom instead: for a message that comes
/// with a card at the top of the page, which it would cover.
void showAppSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool atBottom = false,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  showAppSnackBarOn(
    overlay,
    message,
    actionLabel: actionLabel,
    onAction: onAction,
    atBottom: atBottom,
  );
}

/// [showAppSnackBar] on [overlay], the root one, for a caller whose own
/// screen may be gone by the time it has something to say.
void showAppSnackBarOn(
  OverlayState overlay,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool atBottom = false,
}) {
  if (!overlay.mounted) return;
  hideAppSnackBar();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => AppToast(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      atBottom: atBottom,
      onGone: () {
        if (identical(_toast, entry)) hideAppSnackBar();
      },
    ),
  );
  _toast = entry;
  _toastOverlay = overlay;
  overlay.insert(entry);
}

/// Hides the toast showing, if any, at once.
void hideAppSnackBar() {
  final entry = _toast;
  final overlay = _toastOverlay;
  _toast = null;
  _toastOverlay = null;
  // Only while its overlay is still there: a test's tree may be gone.
  if (entry != null && overlay != null && overlay.mounted) {
    entry
      ..remove()
      ..dispose();
  }
}

OverlayEntry? _toast;
OverlayState? _toastOverlay;

/// One toast: the theme's SnackBar colours, shape and text, at the top or,
/// with [atBottom], at the bottom.
class AppToast extends StatefulWidget {
  const AppToast({
    super.key,
    required this.message,
    required this.onGone,
    this.actionLabel,
    this.onAction,
    this.atBottom = false,
  });

  /// How long a toast stays, as long as a SnackBar did.
  static const Duration showFor = Duration(seconds: 4);

  /// How long one with a button stays.
  static const Duration showWithAction = Duration(seconds: 10);

  final String message;

  /// The button's text and what it does; none where null.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Whether it sits at the bottom of the screen, not the top.
  final bool atBottom;

  /// Called once it has slid away, to take it off the screen.
  final VoidCallback onGone;

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  )..forward();
  late final Timer _timer;
  bool _leaving = false;

  bool get _hasAction => widget.actionLabel != null && widget.onAction != null;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      _hasAction ? AppToast.showWithAction : AppToast.showFor,
      _leave,
    );
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    _timer.cancel();
    _motion.reverse().whenComplete(widget.onGone);
  }

  @override
  void dispose() {
    _timer.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snack = theme.snackBarTheme;
    final scheme = theme.colorScheme;
    final fade = CurvedAnimation(parent: _motion, curve: Curves.easeOut);
    return Positioned(
      top: widget.atBottom
          ? null
          : MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
      bottom: widget.atBottom
          ? MediaQuery.paddingOf(context).bottom + 12
          : null,
      left: 16,
      right: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, widget.atBottom ? 0.5 : -0.5),
                end: Offset.zero,
              ).animate(fade),
              child: TapRegion(
                onTapOutside: _hasAction ? (_) => _leave() : null,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  // Taps reach what is under it: a toast is something to read,
                  // never something in the way. One with a button takes them.
                  child: IgnorePointer(
                    ignoring: !_hasAction,
                    child: Material(
                      color: snack.backgroundColor ?? scheme.inverseSurface,
                      shape: snack.shape,
                      elevation: 6,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          16,
                          _hasAction ? 4 : 14,
                          _hasAction ? 4 : 16,
                          _hasAction ? 4 : 14,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: _hasAction ? 10 : 0,
                                ),
                                child: Text(
                                  widget.message,
                                  style:
                                      snack.contentTextStyle ??
                                      theme.textTheme.bodyMedium!.copyWith(
                                        color: scheme.onInverseSurface,
                                      ),
                                ),
                              ),
                            ),
                            if (_hasAction)
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      snack.actionTextColor ??
                                      scheme.inversePrimary,
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: () {
                                  widget.onAction!();
                                  _leave();
                                },
                                child: Text(widget.actionLabel!),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [url] in the browser, or the app that handles it, through
/// `AppState.links`. When nothing can open it, copies it instead and says
/// [copied] in a toast, so that it can be pasted into a browser.
Future<void> openLink(
  BuildContext context,
  String url, {
  required String copied,
}) async {
  final opened = await AppScope.read(context).links.open(url);
  if (!opened && context.mounted) {
    await copyToClipboard(context, url, confirmation: copied);
  }
}

/// Copies [text] and says [confirmation] in a toast.
Future<void> copyToClipboard(
  BuildContext context,
  String text, {
  required String confirmation,
}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showAppSnackBar(context, confirmation);
}
