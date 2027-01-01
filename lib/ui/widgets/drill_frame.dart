import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/skill.dart';
import '../../core/feedback/content_report.dart';
import '../../core/scheduling/daily_timer.dart';
import '../../l10n/app_localizations.dart';
import '../skill_visuals.dart';
import '../theme.dart';
import 'content_report.dart';
import 'feedback_banner.dart';
import 'header_card.dart';
import 'teach_swipe.dart';
import 'wave_progress.dart';
import 'whole_words.dart';

/// A button the drill's page puts in every drill's header, beside the bug
/// icon: the sounds of the card's word, which each kind of drill would
/// otherwise have to build (ADR-0041).
class DrillHeaderScope extends InheritedWidget {
  const DrillHeaderScope({
    super.key,
    required this.action,
    required super.child,
  });

  final Widget? action;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DrillHeaderScope>()?.action;

  @override
  bool updateShouldNotify(DrillHeaderScope old) => true;
}

/// The clock of the day's timed session (#886), which the drill's page puts
/// above every drill: the header then shows a ticking countdown of the time
/// left instead of the card counter, and the wave fills with the time used
/// (owner, 2026-10-30: "Just replace the cards with a ticking countdown,
/// that pauses if a screen is on for more than 30 seconds").
class DrillClockScope extends InheritedWidget {
  const DrillClockScope({
    super.key,
    required this.clock,
    required this.now,
    required super.child,
  });

  final DailyCountdown clock;

  /// The time, from the app's clock.
  final DateTime Function() now;

  static DrillClockScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DrillClockScope>();

  @override
  bool updateShouldNotify(DrillClockScope old) => true;
}

/// "4:32": [time] as minutes and seconds, the seconds rounded up so that
/// the clock reads 0:00 only when it is out.
String clockText(Duration time) {
  final seconds = (time.inMilliseconds / 1000).ceil();
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// The ticking countdown and the wave that fills as it runs down.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.scope});

  final DrillClockScope scope;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final clock = widget.scope.clock;
    final at = widget.scope.now();
    // A Keep going stretch shows the time taken, counting up, and a full
    // bar (#1009); a normal session the time left, and the bar filling.
    final text = clockText(
      clock.countsUp ? clock.usedAt(at) : clock.remainingAt(at),
    );
    return Row(
      children: <Widget>[
        Expanded(
          child: WaveProgress(
            value: clock.countsUp ? 1.0 : clock.fractionAt(at),
            semanticsLabel: l10n.drillProgressLabel,
            semanticsValue: clock.countsUp
                ? l10n.drillTimeTaken(text)
                : l10n.drillTimeLeft(text),
          ),
        ),
        const SizedBox(width: 12),
        if (clock.pausedAt(at))
          Tooltip(
            message: l10n.drillTimePaused,
            child: Icon(
              Icons.pause_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ExcludeSemantics(
          child: Text(
            text,
            style: theme.textTheme.labelLarge!.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

/// A drill's 64 px header, from the design: the close button, the progress
/// wave, "3/8", whatever the page puts in the header (the sounds of the
/// card's word, [DrillHeaderScope]) and the content report's bug icon. Every
/// drill has it, through [DrillFrame]; the teach card, which fills the screen
/// with no body to scroll, uses it on its own.
class DrillHeader extends StatelessWidget {
  const DrillHeader({
    super.key,
    required this.progress,
    required this.position,
    required this.total,
    required this.onClose,
    this.report,
    this.positionLabel,
  });

  /// How far through the session the wave shows, 0–1.
  final double progress;

  /// What the header says in place of "3/8", for a session with no total:
  /// placement's "Question 4", which ends as soon as it knows where to start.
  final String? positionLabel;

  /// The current card, 1-based, and how many the session has.
  final int position;
  final int total;

  /// Closes the session; null for a screen with nothing to end, which has no
  /// close button.
  final VoidCallback? onClose;

  /// What the bug icon reports: the card and its deck. Null for a screen
  /// that shows no card, which has no bug icon.
  final ContentTarget? report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final clock = DrillClockScope.maybeOf(context);
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
        child: Row(
          children: <Widget>[
            if (onClose != null)
              IconButton(
                onPressed: onClose,
                tooltip: l10n.drillEndSession,
                icon: const Icon(Icons.close),
              )
            else
              const SizedBox(width: 12),
            const SizedBox(width: 8),
            if (clock != null)
              Expanded(child: _Countdown(scope: clock))
            else ...<Widget>[
              Expanded(
                child: WaveProgress(
                  value: progress,
                  semanticsLabel: l10n.drillProgressLabel,
                  semanticsValue:
                      positionLabel ?? l10n.drillPosition(position, total),
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Text(
                  positionLabel ?? l10n.drillPositionShort(position, total),
                  style: theme.textTheme.labelLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
            // What the page puts in the header, such as the sounds of the
            // card's word (ADR-0041).
            ?DrillHeaderScope.of(context),
            if (report != null)
              ContentReportButton(target: report!)
            else
              // With no icon after it, the counter keeps clear of the edge
              // as the icons do.
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

/// How a screen goes on and back (#509, phase 0; owner, 2026-10-31: "Swipe
/// is going to be universal"): there is no Continue button. A swipe toward
/// the end edge, or the chevron there, runs [onNext]; one toward the start
/// edge, or the chevron there, runs [onBack] where there is one.
class DrillGoing {
  const DrillGoing({
    required this.onNext,
    this.onBack,
    this.nextOn = true,
    this.pinned = false,
  });

  /// Goes on.
  final VoidCallback onNext;

  /// Goes back; null where there is nothing to go back to, and then there is
  /// no back chevron.
  final VoidCallback? onBack;

  /// Whether going on is live. The swipe is always in the tree, so that the
  /// card keeps its state as the answer comes in; off, nothing moves it and
  /// no chevron shows.
  final bool nextOn;

  /// Whether the chevrons stay in view instead of showing for a second as
  /// the card is swiped (owner, 2026-10-31, doubt 15: with the buttons
  /// gone, the end-edge chevron is visible on every answered question and
  /// set).
  final bool pinned;
}

/// The layout every drill shares, from the design's drill screen:
///
/// 1. A 64 px header: close button, the progress wave, "3/8", and the
///    bug icon (ADR-0021).
/// 2. A scrolling body: the [card], a two-tone header card as tall as its
///    content, whose band ([DrillBand]) has the skill's badge, what the card
///    is and the deck's name; then [belowCard], where the answer field and
///    keyboard hint go. The body scrolls only when the header, card and foot
///    do not fit the screen together (#482).
/// 3. A fixed foot: [feedback] above [actions]. Where both are empty (a
///    teach card, a set, a question answered with nothing left to grade) the
///    foot is not there and the card takes its space.
///
/// Recognition, production and listening (B1) and grammar and minimal pairs
/// (B4) each fill the slots; nothing here knows about a mode's rules.
///
/// The card's content is centred and should be a list of widgets; the frame
/// spaces them 12 apart.
///
/// While the keyboard is open ([keyboardOpen]) the frame is compact, so that
/// the card stays in view above the answer field: the card has less padding
/// and the gaps are smaller. A drill with a typed
/// answer does its part, building a smaller card and leaving out what can
/// wait until the keyboard closes.
class DrillFrame extends StatefulWidget {
  const DrillFrame({
    super.key,
    this.skill,
    required this.deckName,
    required this.position,
    required this.total,
    this.onClose,
    required this.card,
    this.progress,
    this.belowCard,
    this.feedback,
    this.wrong = false,
    this.actions = const <Widget>[],
    this.report,
    this.needsSound = false,
    this.going,
    this.bandLabel,
    this.choicesBelow = false,
    this.fade = false,
    this.snugCard = false,
    this.positionLabel,
    this.aboveCard,
  });

  /// A line above the card: a course with no voice, said once.
  final Widget? aboveCard;

  /// A card with less padding and gap, for a result that adds rows under it
  /// (the answered Say screen).
  final bool snugCard;

  /// Goes on, and back, by swipe and chevron ([DrillGoing]): the review's
  /// answer page records Good, a question answered goes to the next. Null
  /// for a screen with no such swipe.
  final DrillGoing? going;

  /// What the card's band says in place of the skill's name, "New word" or
  /// "Rule", for a card taught: the badge is in the colour of the skill it
  /// leads into (owner, 2026-10-31, doubt 4), and a screen reader still hears
  /// the skill, "New word · Recognition".
  final String? bandLabel;

  /// Whether [belowCard] lists answers to choose from: the card's band then
  /// goes slim where the text is large, so that more of them are in view.
  final bool choicesBelow;

  /// Whether the soft fade at the foot of the body is all that says there is
  /// more below, as on a teach card. Otherwise an arrow stands in it, so that
  /// answers under the edge of the screen are not missed (#2453).
  final bool fade;

  /// What the header says in place of "3/8" ([DrillHeader.positionLabel]).
  final String? positionLabel;

  /// What a report from this drill is about: the card's id and deck, and
  /// whether the drill lists options to choose from.
  final ContentTarget? report;

  /// Whether the question cannot be answered without hearing it: a
  /// listening card or a minimal pair. While the phone's volume is at zero
  /// and sound is on, its card is greyed out and asks for the volume to be
  /// raised, on the card itself (ADR-0026).
  final bool needsSound;

  /// The skill in the card's band; none for a screen that is no question.
  final Skill? skill;

  /// The deck's name, from the deck file.
  final String deckName;

  /// The current card, 1-based, and how many the session has.
  final int position;
  final int total;

  /// How far through the session the wave shows, 0–1. Defaults to the cards
  /// finished, `(position - 1) / total`; the design adds half a card once the
  /// current one is answered.
  final double? progress;

  final VoidCallback? onClose;

  /// What goes on the card, top to bottom.
  final List<Widget> card;

  /// Under the card: the answer field, the input choice, the keyboard hint.
  final List<Widget>? belowCard;

  /// A `FeedbackBanner`, once the answer is in.
  final Widget? feedback;

  /// Whether [feedback] marks the answer wrong, where it is not itself a
  /// `FeedbackBanner` that says so.
  final bool wrong;

  /// The buttons at the foot, stacked 10 apart: "Show answer", the rating
  /// row, "Don't know" and "Check", "Continue".
  final List<Widget> actions;

  @override
  State<DrillFrame> createState() => _DrillFrameState();
}

class _DrillFrameState extends State<DrillFrame> {
  /// [DrillFrame.belowCard], where the answers are.
  final GlobalKey _answers = GlobalKey();

  bool get _isWrong {
    final feedback = widget.feedback;
    return widget.wrong ||
        (feedback is FeedbackBanner && feedback.kind == FeedbackKind.wrong);
  }

  @override
  void didUpdateWidget(DrillFrame old) {
    super.didUpdateWidget(old);
    // Marked wrong, the card grows with what its lesson showed, which would
    // push the marked answers under the foot: they are brought back into
    // view, together (#2455).
    if (old.feedback == null && widget.feedback != null && _isWrong) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showAnswers());
    }
  }

  void _showAnswers() {
    final answers = _answers.currentContext;
    if (!mounted || answers == null) return;
    final view = Scrollable.maybeOf(answers)?.context.size?.height;
    final height = answers.size?.height;
    Scrollable.ensureVisible(
      answers,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      // Answers taller than the view show from their top.
      alignmentPolicy: view != null && height != null && height > view
          ? ScrollPositionAlignmentPolicy.explicit
          : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DrillFrame(
      :skill,
      :deckName,
      :position,
      :total,
      :going,
      :feedback,
      :actions,
      :belowCard,
    ) = widget;
    final done = total == 0 ? 0.0 : (position - 1) / total;
    final compact = keyboardOpen(context);
    final gap = compact ? 8.0 : 16.0;
    // The band gives way where its room is wanted: for the words while they
    // are typed, and for the answers to choose from at large text.
    final slim = compact || (widget.choicesBelow && _largeText(context));
    final band = skill == null && deckName.isEmpty
        ? null
        : DrillBand(
            skill: skill,
            label: widget.bandLabel,
            deckName: deckName,
            slim: slim,
          );

    final hasFoot = feedback != null || actions.isNotEmpty;
    // Tabs that stay stand at the foot, beside what is in it, or in a strip
    // of their own under the card where there is nothing (#2457): they never
    // cover an answer or a note.
    final tabs = going != null && going.pinned && going.nextOn;
    // Tabs that come and go stand there too on a card with no foot, over the
    // room left under its content.
    final low = tabs || !hasFoot;
    // The room under the content: the chevrons' strip, or the page's gap.
    final under = going != null && !tabs && !hasFoot
        ? TeachSwipe.tabStrip
        : 16.0;
    final scroll = SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(16, 4, 16, under),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.aboveCard case final above?) ...<Widget>[
            above,
            SizedBox(height: gap),
          ],
          // Always this one widget, so that the card's own
          // widgets, such as a speaker that played as it
          // appeared, keep their state as needsSound changes.
          _NeedsSound(
            card: widget.card,
            band: band,
            active: widget.needsSound,
            compact: compact,
            snug: widget.snugCard,
          ),
          if (belowCard != null && belowCard.isNotEmpty) ...<Widget>[
            SizedBox(height: gap),
            // One column for all of them, so that a keyed answer field stays
            // in it, with its focus and text, as what is above it comes and
            // goes with the keyboard.
            Column(
              key: _answers,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final (i, below) in belowCard.indexed) ...<Widget>[
                  if (i > 0) SizedBox(height: gap),
                  below,
                ],
              ],
            ),
          ],
        ],
      ),
    );
    final buttons = actions.isEmpty
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: actions,
          );
    final bodyAndFoot = <Widget>[
      Expanded(
        // A question whose answers start under the screen says so.
        child: TeachSlide(
          child: _MoreBelow(
            sign: !widget.fade && !compact,
            padding: under,
            child: scroll,
          ),
        ),
      ),
      if (hasFoot)
        Padding(
          padding: compact
              ? const EdgeInsets.symmetric(vertical: 8)
              : const EdgeInsets.only(top: 12, bottom: 20),
          // Tabs that stay are as tall as the banner, or, with none, the
          // buttons (owner, 2026-12-26).
          child: TeachFoot(
            below: feedback == null ? null : buttons,
            child: feedback ?? buttons!,
          ),
        )
      else if (tabs)
        const SizedBox(height: TeachSwipe.tabStrip),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DrillHeader(
              progress: widget.progress ?? done,
              position: position,
              total: total,
              onClose: widget.onClose,
              report: widget.report,
              positionLabel: widget.positionLabel,
            ),
            if (going == null)
              ...bodyAndFoot
            else
              Expanded(
                child: TeachSwipe(
                  enabled: going.nextOn,
                  onNext: going.onNext,
                  onBack: going.onBack,
                  pinned: tabs,
                  beside: tabs && hasFoot,
                  atFoot: low,
                  // Over a foot with its own buttons the tabs show only
                  // while the card is swiped.
                  intro: low,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: bodyAndFoot,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A soft fade at the foot of [child] while there is more to scroll below,
/// the teach card's cue that it goes on (#691).
class _MoreBelow extends StatefulWidget {
  const _MoreBelow({required this.child, this.sign = false, this.padding = 16});

  final Widget child;

  /// The empty room under the body's content, which is not more to see.
  final double padding;

  /// Whether an arrow says there is more, besides the fade.
  final bool sign;

  @override
  State<_MoreBelow> createState() => _MoreBelowState();
}

class _MoreBelowState extends State<_MoreBelow> {
  bool _more = false;

  bool _update(ScrollMetrics metrics) {
    // The body's own bottom padding is not more to see.
    final more = metrics.extentAfter > widget.padding;
    if (more != _more && mounted) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _update(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _update(n.metrics),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            widget.child,
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              height: 28,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _more ? 1 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[surface.withValues(alpha: 0), surface],
                      ),
                    ),
                    child: widget.sign
                        ? Center(
                            child: Icon(
                              Icons.keyboard_double_arrow_down,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The text size from which a card gives up padding, and a band over answers
/// its second line.
bool _largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 12.5;

/// The band across the top of the drill's card, as on every header card
/// (owner, 2026-12-26: "I will go with A. Looks cleaner."): the skill's badge
/// in its [ModeColors], [label] ("New word", "Rule") or else the skill's
/// name, and the deck's name under it. A screen reader hears the skill with a
/// [label], "New word · Recognition", and then the deck's name. [slim], it is
/// one low line with a small badge.
class DrillBand extends StatelessWidget {
  const DrillBand({
    super.key,
    this.skill,
    this.label,
    required this.deckName,
    this.slim = false,
  });

  final Skill? skill;
  final String? label;
  final String deckName;
  final bool slim;

  /// The badge's width and height on a [slim] band.
  static const double slimBadge = 28;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = scheme.onSecondaryContainer;
    final skill = this.skill;
    final label = this.label;
    final name = skill?.label(l10n);
    // The deck's name is the title on a card of no skill.
    final title = label ?? name ?? deckName;
    final under = label == null && name == null ? '' : deckName;
    final titleStyle =
        (slim ? theme.textTheme.titleSmall! : theme.textTheme.titleMedium!)
            .copyWith(color: ink);
    final heard = label != null && name != null
        ? l10n.shellPillLabel(label, name)
        : null;
    final small = theme.textTheme.bodySmall!.copyWith(color: ink);
    final size = slim ? slimBadge : CardBadge.size;
    return ColoredBox(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: slim ? 6 : 12,
        ),
        child: ConstrainedBox(
          // With the padding, at least 64 tall, or 40 slim.
          constraints: BoxConstraints(minHeight: slim ? slimBadge : 40),
          child: Row(
            children: <Widget>[
              if (skill != null) ...<Widget>[
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: ModeColors.of(context).forSkill(skill).container,
                    borderRadius: BorderRadius.circular(
                      slim ? AppRadii.control : AppRadii.field,
                    ),
                  ),
                  child: Icon(
                    skill.icon,
                    size: slim ? 18 : 24,
                    color: ModeColors.of(context).forSkill(skill).onContainer,
                  ),
                ),
                SizedBox(width: slim ? 8 : 12),
              ],
              Expanded(
                child: slim
                    // The deck follows on the same line, which breaks
                    // between words where there is not the room.
                    ? WholeWords(
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: title,
                                semanticsLabel: heard,
                                style: titleStyle,
                              ),
                              if (under.isNotEmpty)
                                TextSpan(
                                  text: l10n.pathMetaJoin('', under),
                                  // Heard as on the tall band, with no "·".
                                  semanticsLabel: '\n$under',
                                  style: small,
                                ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          WholeWords(
                            child: Text(
                              title,
                              semanticsLabel: heard,
                              style: titleStyle,
                            ),
                          ),
                          if (under.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            WholeWords(child: Text(under, style: small)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The drill's card, a header card: `surfaceContainerLow` in a 1 px
/// `outlineVariant` outline with [AppRadii.card] corners, [band] across its
/// top and under it its children, centred and 12 apart; [compact], while the
/// keyboard is open, with less padding and 8 apart. [DrillFrame] puts one in;
/// use it on its own only in a preview.
class DrillCard extends StatelessWidget {
  const DrillCard({
    super.key,
    required this.children,
    this.band,
    this.compact = false,
    this.snug = false,
  });

  final List<Widget> children;

  /// A [DrillBand], across the top of the card; none without it.
  final Widget? band;
  final bool compact;

  /// Less padding and gap: the card over a result.
  final bool snug;

  @override
  Widget build(BuildContext context) => _card(
    context,
    // At the largest text the room goes to the words and the answers.
    snug: snug || _largeText(context),
  );

  Widget _card(BuildContext context, {required bool snug}) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: AppCards.shape(scheme),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?band,
          Padding(
            padding: compact
                ? const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12)
                : snug
                ? const EdgeInsetsDirectional.all(16)
                : const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (var i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) SizedBox(height: compact || snug ? 8 : 12),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether the soft keyboard is open over the screen: a typed answer is
/// being typed. Read it above a `Scaffold`, which takes the keyboard out of
/// its body's `MediaQuery`: in a drill's own build, not inside [DrillFrame]'s
/// slots.
bool keyboardOpen(BuildContext context) =>
    MediaQuery.viewInsetsOf(context).bottom > 0;

/// The drill's card. One that needs sound ([active]) is greyed out with a
/// line asking for the volume to be raised while the phone is at zero, and
/// is as usual once it is not.
class _NeedsSound extends StatelessWidget {
  const _NeedsSound({
    required this.card,
    required this.band,
    required this.active,
    required this.compact,
    this.snug = false,
  });

  final Widget? band;

  final bool snug;

  final List<Widget> card;
  final bool active;

  /// The card as it is while a typed answer is typed: see [DrillCard].
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[state.volume, state.settings]),
      builder: (context, _) {
        if (!active || !state.needsVolume) {
          return DrillCard(
            band: band,
            compact: compact,
            snug: snug,
            children: card,
          );
        }
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        return DrillCard(
          band: band,
          compact: compact,
          snug: snug,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.volume_off, color: theme.colorScheme.error),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.drillRaiseVolume,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final widget in card)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Opacity(opacity: 0.38, child: widget),
                ),
              ),
          ],
        );
      },
    );
  }
}
