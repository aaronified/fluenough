import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart' as intl;

import '../../app/app_scope.dart';
import '../../core/models/deck.dart';
import '../theme.dart';
import 'target_text.dart';

/// What a drill's feedback says about the answer, which sets its colour and
/// icon. Each is also said in words: the colour never stands alone.
enum FeedbackKind {
  /// Right: `primaryContainer`, a tick.
  correct,

  /// Right apart from the accent or the article: `tertiaryContainer`, a
  /// warning.
  close,

  /// A near miss the learner judges: `secondaryContainer`, a warning.
  nearMiss,

  /// Wrong, or "Don't know": `errorContainer`, a cross.
  wrong,

  /// A question gone back to: it was answered, and cannot be changed. Neutral
  /// on purpose, the `surfaceContainerHigh` of the card and a lock, never the
  /// green or the red of a verdict (#509, phase 0).
  locked,
}

/// A line the banner under this adds to its verdict: "Learned", when the
/// answer was the one that did it (#2456). Part of the banner, it covers
/// nothing and goes with its own card.
class FeedbackNote extends InheritedWidget {
  const FeedbackNote({super.key, required this.note, required super.child});

  final String? note;

  static String? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FeedbackNote>()?.note;

  @override
  bool updateShouldNotify(FeedbackNote old) => note != old.note;
}

/// The status panel at the foot of a drill once an answer is in: a bold
/// [title] ("Right, but mind the accent") and an optional [detail] ("You
/// typed “el nino”. Written: el niño").
///
/// A live region, so screen readers announce it as it appears. [detail]
/// often quotes deck content, so its direction is taken from its own text,
/// and each of [quotes] in the title or the detail is read in [language].
///
/// **The one place a verdict is felt** (Plan-Haptics): as the banner
/// appears, right gives `correct` (a quiet tap), close too, a near miss a
/// `warning`, wrong the `wrong` knock. A question gone back to is silent.
class FeedbackBanner extends StatefulWidget {
  const FeedbackBanner({
    super.key,
    required this.kind,
    required this.title,
    this.detail,
    this.quotes = const <String>[],
    this.language,
  });

  final FeedbackKind kind;
  final String title;
  final String? detail;

  /// The deck content the title and the detail quote: the answer, what was
  /// typed.
  final List<String> quotes;

  /// The language of [quotes], or null to mark none.
  final LanguageInfo? language;

  @override
  State<FeedbackBanner> createState() => _FeedbackBannerState();
}

class _FeedbackBannerState extends State<FeedbackBanner> {
  @override
  void initState() {
    super.initState();
    _feel();
  }

  @override
  void didUpdateWidget(FeedbackBanner old) {
    super.didUpdateWidget(old);
    // The same element showing another verdict is a new verdict.
    if (old.kind != widget.kind) _feel();
  }

  /// After the frame that draws the verdict, so the learner feels what they
  /// see.
  void _feel() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final haptics = AppScope.maybeRead(context)?.haptics;
      switch (widget.kind) {
        case FeedbackKind.correct || FeedbackKind.close:
          haptics?.correct();
        case FeedbackKind.nearMiss:
          haptics?.warning();
        case FeedbackKind.wrong:
          haptics?.wrong();
        case FeedbackKind.locked:
          break;
      }
    });
  }

  FeedbackKind get kind => widget.kind;
  String get title => widget.title;
  String? get detail => widget.detail;
  List<String> get quotes => widget.quotes;
  LanguageInfo? get language => widget.language;

  TextSpan _span(String text) {
    final language = this.language;
    return language == null
        ? TextSpan(text: text)
        : quotingTarget(text, quotes, language);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color bg, Color fg, IconData icon) = switch (kind) {
      FeedbackKind.correct => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check_circle_outline,
      ),
      FeedbackKind.close => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.error_outline,
      ),
      FeedbackKind.nearMiss => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.error_outline,
      ),
      FeedbackKind.wrong => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.highlight_off,
      ),
      FeedbackKind.locked => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        Icons.lock_outline,
      ),
    };
    final text = detail;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 2),
              child: Icon(icon, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text.rich(
                    _span(title),
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (text != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text.rich(
                      _span(text),
                      textDirection: intl.Bidi.detectRtlDirectionality(text)
                          ? TextDirection.rtl
                          : null,
                      style: theme.textTheme.bodyMedium!.copyWith(color: fg),
                    ),
                  ],
                  if (FeedbackNote._of(context) case final note?) ...<Widget>[
                    const SizedBox(height: 2),
                    Row(
                      children: <Widget>[
                        Icon(Icons.star, size: 16, color: fg),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            note,
                            style: theme.textTheme.labelLarge!.copyWith(
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
