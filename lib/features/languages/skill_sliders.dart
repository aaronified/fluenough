/// The skill cards of the mockup `skills-practise`, design B: a [HeaderCard]
/// for Understand with Speak, one for Sign, and one for the letters of each
/// script. A card has one knob a skill on a track of four stops, the first
/// above and the second below; each level has its colour and icon
/// ([LevelLook]). A course's cards also have the switches of what lessons
/// practise. A locked skill, one of the app's own language, is drawn greyed
/// at Know it and does not move.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/browser_words.dart';
import '../../app/language_skills.dart';
import '../../app/skill.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/snack.dart';
import 'language_names.dart';
import 'language_views.dart';
import 'level_look.dart';
import 'skill_widgets.dart';

/// Whether [shape] has more than one script, so that a skill of one of them
/// says which.
bool hasSeveralScripts(List<SkillKey> shape) =>
    <String>{for (final key in shape) ?key.script}.length > 1;

/// The activity in Settings that asks what [kind] practises; null where
/// Settings has none. Read's is Passages, which is not all that Read asks.
Skill? _activityOf(SkillKind kind) => switch (kind) {
  SkillKind.hear => Skill.listening,
  SkillKind.speak => Skill.speaking,
  SkillKind.read => Skill.reading,
  SkillKind.write => Skill.production,
  SkillKind.gesture => null,
};

/// The name of [key]'s slider as its card writes it.
String _rowName(AppLocalizations l10n, SkillKey key) => switch (key.kind) {
  SkillKind.hear => l10n.skillUnderstandSpoken,
  SkillKind.speak => l10n.skillSpeakIt,
  SkillKind.gesture => l10n.skillSignIt,
  SkillKind.read => l10n.skillReadLetters,
  SkillKind.write => l10n.skillWriteLetters,
};

/// What [key]'s slider is called away from its card, to a screen reader or in
/// a message: its name there, or "Read Devanagari" where [language] has more
/// than one script to read.
String skillSliderName(
  AppLocalizations l10n,
  SkillKey key, {
  required List<SkillKey> shape,
  required String language,
  bool notation = false,
}) {
  final script = key.script;
  final several = notation || shape.where((k) => k.kind == key.kind).length > 1;
  if (script == null || !several) return _rowName(l10n, key);
  final named = l10n.scriptNameOr(script, language);
  return key.kind == SkillKind.write
      ? l10n.skillWriteScriptIn(named)
      : l10n.skillReadScriptIn(named);
}

/// The name of level [stop] on the track of a [course], or of a language only
/// known.
String stopName(AppLocalizations l10n, int stop, {required bool course}) {
  final names = <String>[
    if (course) ...<String>[
      l10n.levelNew,
      l10n.levelLittle,
      l10n.levelGetBy,
      l10n.levelKnowIt,
    ] else ...<String>[
      l10n.levelNotYet,
      l10n.levelLittle,
      l10n.levelGetBy,
      l10n.levelWell,
    ],
  ];
  return names[stop];
}

/// The name of a kept level, 0 to 3.
String levelName(AppLocalizations l10n, int level) =>
    stopName(l10n, level, course: false);

/// A script's letters are on a course's track, New to Know it, for a language
/// only known too: they are learnt either way.
bool _courseScale(SkillKey key, bool course) => course || key.kind.isScript;

/// What the cards of one language say besides its levels.
class SkillFacts {
  const SkillFacts({
    this.locked = const <SkillKey>{},
    this.untaught = const <SkillKey>{},
    this.held = const <SkillKey>{},
    this.off = const <Skill>{},
    this.english = false,
    this.taught = const <String, bool?>{},
  });

  /// [language]'s, with the app in [app] (setup's choice; null: its own).
  factory SkillFacts.of(
    AppState state,
    SpokenLanguage language, {
    String? app,
  }) => SkillFacts(
    locked: state.lockedKeys(language, app: app),
    untaught: state.untaughtKeys(language, app: app),
    held: state.heldKeys(language, app: app),
    off: <Skill>{
      for (final kind in SkillKind.values)
        if (_activityOf(kind) case final skill?
            when !state.settings.isEnabled(skill))
          skill,
    },
    english: language.code == englishCode,
    taught: <String, bool?>{
      for (final script in language.scripts)
        script: state.teachesLetters(language, script),
    },
  );

  /// The skills drawn greyed at Know it, with no way to move them.
  final Set<SkillKey> locked;

  /// The skills never practised, the app's own language in its own script:
  /// they have no switch.
  final Set<SkillKey> untaught;

  /// The switches that cannot be turned off before their letters are known.
  final Set<SkillKey> held;

  /// The activities off in Settings, for every language.
  final Set<Skill> off;

  /// Whether the language is English, whose letters are the alphabet its
  /// lessons start with.
  final bool english;

  /// Whether the course has letter lessons, by script; null or missing where
  /// it is not known.
  final Map<String, bool?> taught;
}

/// Turns [skill] on in Settings, for every language, as "Turn on" asks, and
/// says so. Spoken words asks for the microphone as Settings does.
Future<void> turnActivityOn(BuildContext context, Skill skill) async {
  final state = AppScope.read(context);
  final l10n = AppLocalizations.of(context)!;
  String? why;
  if (skill == Skill.speaking) {
    why = switch (await state.setSpeaking(true)) {
      SpeechSetup.ready => null,
      SpeechSetup.refused => l10n.settingsSpeakingRefused,
      SpeechSetup.noRecogniser => speakingNoRecogniserText(l10n),
    };
  } else {
    state.settings.setSkillEnabled(skill, true);
  }
  if (!context.mounted) return;
  why == null ? state.haptics.toggle(true) : state.haptics.error();
  showAppSnackBar(context, why ?? l10n.skillTurnedOn(skill.name));
}

/// The cards of [standing], one a track. [onSet] is called with a skill and
/// the stop its knob was put on, never for a locked skill; [onFlip] with the
/// skill whose switch was tapped, and where it is null no switch is drawn.
class SkillSliders extends StatelessWidget {
  const SkillSliders({
    super.key,
    required this.standing,
    required this.shape,
    required this.course,
    required this.language,
    required this.onSet,
    this.onFlip,
    this.notation = false,
    this.facts = const SkillFacts(),
  });

  final LanguageStanding standing;
  final List<SkillKey> shape;

  /// A language learned: its sliders are a course's, and it has switches.
  final bool course;

  /// The language's name, for a script with none.
  final String language;
  final bool notation;
  final SkillFacts facts;

  final void Function(SkillKey key, int stop) onSet;
  final void Function(SkillKey key)? onFlip;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: <Widget>[
      for (final pair in skillPairs(shape))
        _SkillCard(
          key: ValueKey<String>('skill-card-${pair.first.id}'),
          pair: pair,
          cards: this,
        ),
    ],
  );
}

/// One track's card: Understand with Speak, Sign, or a script's letters.
class _SkillCard extends StatelessWidget {
  const _SkillCard({super.key, required this.pair, required this.cards});

  final List<SkillKey> pair;
  final SkillSliders cards;

  SkillFacts get _facts => cards.facts;

  bool get _letters => pair.first.kind.isScript;

  /// Whether the card has switches: a course's, for skills lessons can take.
  bool get _switches =>
      cards.course &&
      cards.onFlip != null &&
      !pair.every(_facts.untaught.contains);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final script = _letters ? pair.first.script : null;
    final named = script == null
        ? ''
        : l10n.scriptNameOr(script, cards.language);
    return HeaderCard(
      badge: script == null
          ? CardBadge(icon: pair.first.kind.icon)
          : _MarkBadge(script: script, name: named),
      title: Text(
        script == null
            ? <String>[for (final key in pair) shortSkillName(l10n, key.kind)]
                  .join(' · ')
            : l10n.skillLettersTitle(named),
      ),
      subtitle: script == null ? null : Text(_line(l10n, script)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8),
            child: _Track(
              pair: pair,
              standing: cards.standing,
              shape: cards.shape,
              course: _courseScale(pair.first, cards.course),
              names: <String>[
                for (final key in pair)
                  skillSliderName(
                    l10n,
                    key,
                    shape: cards.shape,
                    language: cards.language,
                    notation: cards.notation,
                  ),
              ],
              locked: _facts.locked,
              onSet: cards.onSet,
              above: _head(context, pair.first),
              below: pair.length == 2 ? _head(context, pair.last) : null,
            ),
          ),
          if (_letters && _switches) ..._practise(context),
        ],
      ),
    );
  }

  /// The line under a letters card's title.
  String _line(AppLocalizations l10n, String script) {
    if (pair.every(_facts.locked.contains)) {
      return l10n.lettersLocked(l10n.localeOwnName);
    }
    final known = pair.every(
      (key) => cards.standing.level(key) == SkillLevel.well,
    );
    // Only a course starts with the alphabet.
    if (_facts.english && cards.course) {
      return known ? l10n.lettersAlphabetKnown : l10n.lettersAlphabet;
    }
    if (known) return l10n.lettersKnown;
    return _facts.taught[script] ?? true
        ? l10n.lettersTaught
        : l10n.lettersNone(cards.language);
  }

  /// A skill's name over or under the track, with its lock or, on the
  /// Understand and Speak card, its switch and the line under it.
  Widget _head(BuildContext context, SkillKey key) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locked = _facts.locked.contains(key);
    final ink = locked ? scheme.onSurfaceVariant : scheme.onSurface;
    final script = key.script;
    final activity = _activityOf(key.kind);
    final off = activity != null && _facts.off.contains(activity);
    final name = _rowName(l10n, key);
    final row = Row(
      spacing: 8,
      children: <Widget>[
        Expanded(
          // The slider says the name to a screen reader.
          child: ExcludeSemantics(
            child: Row(
              spacing: 8,
              children: <Widget>[
                Icon(key.kind.icon, size: 18, color: ink),
                if (script != null && hasSeveralScripts(cards.shape))
                  ScriptMark(
                    script: script,
                    name: l10n.scriptNameOr(script, cards.language),
                    style: theme.textTheme.titleSmall!.copyWith(color: ink),
                  ),
                Flexible(
                  child: Text(
                    name,
                    style: theme.textTheme.titleSmall!.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (locked)
          Icon(Icons.lock, size: 18, color: ink)
        else if (!_letters && _switches)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              MergeSemantics(
                child: Semantics(
                  label: _switchSaid(l10n, name, dead: off),
                  child: _PractiseSwitch(
                    skill: key,
                    value: cards.standing.practises(key),
                    dead: off,
                    onFlip: () => cards.onFlip!(key),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  l10n.skillPractise,
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 8,
              vertical: 2,
            ),
            child: row,
          ),
        ),
        if (off && !_letters && _switches && !locked)
          _offLine(context, key, activity),
      ],
    );
  }

  String _switchSaid(
    AppLocalizations l10n,
    String name, {
    required bool dead,
  }) => <String>[
    l10n.skillPractiseSemantics(name),
    if (dead) l10n.skillOffInSettings,
  ].join(l10n.commonListSeparator);

  /// That an activity is off in Settings, with "Turn on".
  Widget _offLine(BuildContext context, SkillKey key, Skill skill) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
      child: Row(
        spacing: 8,
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.skillOffLine(skill.name),
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            key: ValueKey<String>('turn-on-${key.id}'),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              textStyle: theme.textTheme.labelLarge!.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => unawaited(turnActivityOn(context, skill)),
            child: Text(l10n.skillTurnOn),
          ),
        ],
      ),
    );
  }

  /// The switches of a letters card: whether lessons use the language's words
  /// written in the script, to be read and to be written.
  List<Widget> _practise(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final script = pair.first.script!;
    final several = hasSeveralScripts(cards.shape);
    final named = l10n.scriptNameOr(script, cards.language);
    final rows = <Widget>[];
    for (final key in pair) {
      final write = key.kind == SkillKind.write;
      final name = switch (several) {
        true when write => l10n.skillWriteLanguageIn(cards.language, named),
        true => l10n.skillReadLanguageIn(cards.language, named),
        false when write => l10n.skillWriteLanguage(cards.language),
        false => l10n.skillReadLanguage(cards.language),
      };
      final activity = _activityOf(key.kind)!;
      final off = _facts.off.contains(activity);
      // Passages are only some of what Read asks, so its switch still works.
      final dead = off && write;
      final held =
          _facts.held.contains(key) &&
          cards.standing.practises(key) &&
          cards.standing.level(key) < SkillLevel.well;
      final flip = dead || held ? null : () => cards.onFlip!(key);
      rows.add(
        MergeSemantics(
          // hint-ok: shows text
          child: InkWell(
            onTap: flip,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                child: Row(
                  spacing: 8,
                  children: <Widget>[
                    Icon(key.kind.icon, size: 18),
                    Expanded(
                      child: Text(
                        name,
                        semanticsLabel: _switchSaid(l10n, name, dead: dead),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    ExcludeFocus(
                      child: _PractiseSwitch(
                        skill: key,
                        value: cards.standing.practises(key),
                        dead: dead,
                        onFlip: flip,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      if (off) {
        rows.add(
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: _offLine(context, key, activity),
          ),
        );
      }
    }
    return <Widget>[
      const Padding(
        padding: EdgeInsetsDirectional.only(top: 6),
        child: Divider(height: 1),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
        child: Semantics(
          header: true,
          child: Text(l10n.skillPractise, style: theme.textTheme.labelLarge),
        ),
      ),
      ...rows,
      const SizedBox(height: 8),
    ];
  }
}

/// A script card's badge: the script's letter on a `primary` square, as a
/// [CardBadge] draws an icon.
class _MarkBadge extends StatelessWidget {
  const _MarkBadge({required this.script, required this.name});

  final String script;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox.square(
      dimension: CardBadge.size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Center(
          child: MediaQuery.withNoTextScaling(
            child: ScriptMark(
              script: script,
              name: name,
              style: theme.textTheme.titleLarge!.copyWith(
                color: scheme.onPrimary,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether lessons practise a skill. [dead] draws it faint and does nothing,
/// as its activity is off in Settings; with no [onFlip] it cannot be turned.
class _PractiseSwitch extends StatelessWidget {
  const _PractiseSwitch({
    required this.skill,
    required this.value,
    required this.dead,
    required this.onFlip,
  });

  final SkillKey skill;
  final bool value;
  final bool dead;
  final VoidCallback? onFlip;

  @override
  Widget build(BuildContext context) {
    final key = ValueKey<String>('practise-${skill.id}');
    if (!dead) {
      return Switch(
        key: key,
        value: value,
        onChanged: onFlip == null ? null : (_) => onFlip!(),
      );
    }
    // Drawn as it stands, faint: a disabled switch of the theme would hide
    // whether it is on.
    final scheme = Theme.of(context).colorScheme;
    WidgetStateProperty<Color> drawn(Color on, Color off) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? on : off,
        );
    return Opacity(
      opacity: 0.4,
      child: Switch(
        key: key,
        value: value,
        onChanged: null,
        thumbColor: drawn(scheme.onPrimary, scheme.outline),
        trackColor: drawn(scheme.primary, scheme.surfaceContainerHighest),
        trackOutlineColor: drawn(Colors.transparent, scheme.outline),
      ),
    );
  }
}

/// One track: its skills' rows over and under, its rail of stops and its
/// knobs.
class _Track extends StatefulWidget {
  const _Track({
    required this.pair,
    required this.standing,
    required this.shape,
    required this.course,
    required this.names,
    required this.locked,
    required this.onSet,
    required this.above,
    required this.below,
  });

  final List<SkillKey> pair;
  final LanguageStanding standing;
  final List<SkillKey> shape;

  /// Whether its stops are a course's, New to Know it.
  final bool course;

  /// What a screen reader calls each knob.
  final List<String> names;
  final Set<SkillKey> locked;
  final void Function(SkillKey key, int stop) onSet;

  /// The row of the first skill, over the track.
  final Widget above;

  /// The row of the second, under it.
  final Widget? below;

  @override
  State<_Track> createState() => _TrackState();
}

class _TrackState extends State<_Track> {
  /// How much of a level's colour a stop has with no knob on it.
  static const double _tint = 0.3;

  /// The knob under the finger and where it is, while it is dragged.
  (SkillKey, int)? _drag;

  static const int _stops = levelStops;

  bool _locked(SkillKey key) => widget.locked.contains(key);

  /// Whether the whole track is locked, and so drawn with no colour.
  bool get _greyed => widget.pair.every(_locked);

  /// What the track shows: the standing, or what it would be with the dragged
  /// knob let go, so that its partner is pushed or pulled before the
  /// learner's eyes.
  LanguageStanding get _shown => switch (_drag) {
    (final key, final stop) => widget.standing.withLevel(
      key,
      stop,
      shape: widget.shape,
    ),
    null => widget.standing,
  };

  /// Where [key]'s knob is: on the last stop, "Know it" or "Well", where it is
  /// locked.
  int _stopOf(SkillKey key) => _locked(key)
      ? _stops - 1
      : _drag?.$1 == key
      ? _drag!.$2
      : _shown.level(key);

  /// The stop of [key]'s knob at [x].
  int _stopAt(SkillKey key, double x, double width) {
    final stop = (x / (width / _stops)).floor().clamp(0, _stops - 1);
    final from = Directionality.of(context) == TextDirection.rtl
        ? _stops - 1 - stop
        : stop;
    return from;
  }

  void _set(SkillKey key, int stop) {
    setState(() => _drag = null);
    widget.onSet(key, stop.clamp(0, _stops - 1));
  }

  @override
  Widget build(BuildContext context) {
    final two = widget.pair.length == 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        widget.above,
        SizedBox(
          height: two ? 112 : 72,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final segment = width / _stops;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  PositionedDirectional(
                    top: 40,
                    start: 0,
                    end: 0,
                    height: 32,
                    child: ExcludeSemantics(child: _rail(context, segment)),
                  ),
                  for (final (i, key) in widget.pair.indexed)
                    PositionedDirectional(
                      top: i == 0 ? 2 : 72,
                      start: (_stopOf(key) + 0.5) * segment - 16,
                      width: 32,
                      height: 38,
                      child: ExcludeSemantics(
                        child: _Pin(
                          icon: key.kind.icon,
                          stop: _stopOf(key),
                          course: widget.course,
                          pointsDown: i == 0,
                          locked: _locked(key),
                        ),
                      ),
                    ),
                  for (final (i, key) in widget.pair.indexed)
                    Positioned(
                      top: i == 0 ? 0 : 56,
                      left: 0,
                      right: 0,
                      height: two ? 56 : 72,
                      child: _control(context, i, key, width),
                    ),
                ],
              );
            },
          ),
        ),
        ?widget.below,
      ],
    );
  }

  /// The part of the track that moves [key]'s knob, and what a screen reader
  /// reads and does of it.
  Widget _control(BuildContext context, int i, SkillKey key, double width) {
    final l10n = AppLocalizations.of(context)!;
    final stop = _stopOf(key);
    String value(int at) => stopName(l10n, at, course: widget.course);

    if (_locked(key)) {
      // A slider a screen reader reads and cannot move.
      return Semantics(
        container: true,
        slider: true,
        enabled: false,
        label: widget.names[i],
        value: <String>[
          value(stop),
          l10n.skillLockedState,
        ].join(l10n.commonListSeparator),
        child: SizedBox.expand(key: ValueKey<String>('slider-${key.id}')),
      );
    }

    final less = stop > 0 ? () => _set(key, stop - 1) : null;
    final more = stop < _stops - 1 ? () => _set(key, stop + 1) : null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      slider: true,
      label: widget.names[i],
      value: value(stop),
      increasedValue: more == null ? null : value(stop + 1),
      decreasedValue: less == null ? null : value(stop - 1),
      onIncrease: more,
      onDecrease: less,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          final step = switch (event.logicalKey) {
            LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
            LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
            _ => 0,
          };
          if (step == 0) return KeyEventResult.ignored;
          _set(key, stop + step);
          return KeyEventResult.handled;
        },
        child: Builder(
          builder: (context) => DecoratedBox(
            decoration: BoxDecoration(
              border: Focus.of(context).hasPrimaryFocus
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: GestureDetector(
              key: ValueKey<String>('slider-${key.id}'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) =>
                  _set(key, _stopAt(key, details.localPosition.dx, width)),
              onHorizontalDragStart: (details) => setState(
                () => _drag = (
                  key,
                  _stopAt(key, details.localPosition.dx, width),
                ),
              ),
              onHorizontalDragUpdate: (details) {
                final at = _stopAt(key, details.localPosition.dx, width);
                if (_drag?.$2 != at) setState(() => _drag = (key, at));
              },
              onHorizontalDragEnd: (_) {
                if (_drag case (_, final at)) _set(key, at);
              },
              onHorizontalDragCancel: () => setState(() => _drag = null),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  /// The stops, their names inside them under their level's icon. A level
  /// has its colour, full where a knob stands and soft elsewhere. Narrow
  /// stops scale every name of the row down together, never wrapping one.
  Widget _rail(BuildContext context, double segment) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall!.copyWith(
      fontSize: 10.5,
      fontWeight: FontWeight.w600,
      height: 1,
    );
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (var i = 0; i < _stops; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: stopName(l10n, i, course: widget.course),
          style: style,
        ),
        textScaler: scaler,
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final fit = widest <= segment - 6 ? 1.0 : (segment - 6) / widest;
    final chosen = <int>{for (final key in widget.pair) _stopOf(key)};
    return Row(
      children: <Widget>[
        for (var i = 0; i < _stops; i++)
          Expanded(
            child: _stop(
              context,
              i,
              selected: chosen.contains(i),
              style: style.copyWith(fontSize: 10.5 * fit),
            ),
          ),
      ],
    );
  }

  Widget _stop(
    BuildContext context,
    int i, {
    required bool selected,
    required TextStyle style,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final modes = ModeColors.of(context);
    final look = LevelLook.of(i, course: widget.course);
    final colors = look?.colours(modes);
    final (Color fill, Color ink) = switch (colors) {
      _ when _greyed && selected => (_lockedFill(scheme), scheme.onSurface),
      _ when _greyed => (
        Color.alphaBlend(
          scheme.onSurface.withValues(alpha: 0.08),
          scheme.surfaceContainerLow,
        ),
        scheme.onSurfaceVariant,
      ),
      final level? when selected => (level.container, level.onContainer),
      final level? => (
        level.container.withValues(alpha: _tint),
        scheme.onSurface,
      ),
      null when selected => (scheme.primary, scheme.onPrimary),
      null => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    const round = Radius.circular(AppRadii.control);
    final radius = BorderRadiusDirectional.horizontal(
      start: i == 0 ? round : Radius.zero,
      end: i == _stops - 1 ? round : Radius.zero,
    ).resolve(Directionality.of(context));
    return Container(
      key: ValueKey<String>('stop-${widget.pair.first.id}-$i'),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, borderRadius: radius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (look != null) Icon(look.icon, size: 13, color: ink),
          Text(
            stopName(l10n, i, course: widget.course),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: style.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

/// The grey of a locked knob and the stop it is on.
Color _lockedFill(ColorScheme scheme) => Color.alphaBlend(
  scheme.onSurface.withValues(alpha: 0.26),
  scheme.surfaceContainerLow,
);

/// A knob: the skill's icon in a drop whose tip is on its stop, in the colour
/// of the level there, or grey where it is locked.
class _Pin extends StatelessWidget {
  const _Pin({
    required this.icon,
    required this.stop,
    required this.course,
    required this.pointsDown,
    required this.locked,
  });

  final IconData icon;
  final int stop;
  final bool course;
  final bool pointsDown;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = LevelLook.of(
      stop,
      course: course,
    )?.colours(ModeColors.of(context));
    final (Color fill, Color ink) = switch (colors) {
      _ when locked => (_lockedFill(scheme), scheme.onSurface),
      final level? => (level.container, level.onContainer),
      null => (scheme.primary, scheme.onPrimary),
    };
    // The icon sits in the drop's circle, which is as deep as it is wide.
    return CustomPaint(
      painter: _Drop(fill, down: pointsDown),
      child: Padding(
        padding: EdgeInsets.only(
          top: pointsDown ? 0 : 6,
          bottom: pointsDown ? 6 : 0,
        ),
        child: Center(child: Icon(icon, size: 19, color: ink)),
      ),
    );
  }
}

/// A circle whose two sides run on, as its tangents, to a tip below it (or
/// above it): one outline, with its shadow.
class _Drop extends CustomPainter {
  _Drop(this.color, {required this.down});

  final Color color;
  final bool down;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final centre = Offset(radius, down ? radius : size.height - radius);
    // Half the angle the circle leaves to the tip: from the line to the tip
    // to where a side leaves the circle.
    final half = math.acos(radius / (size.height - radius));
    final toTip = down ? math.pi / 2 : -math.pi / 2;
    final path = Path()
      ..moveTo(radius, down ? size.height : 0)
      ..arcTo(
        Rect.fromCircle(center: centre, radius: radius),
        toTip + half,
        2 * math.pi - 2 * half,
        false,
      )
      ..close();
    canvas.drawPath(
      path.shift(const Offset(0, 1)),
      const BoxShadow(color: Color(0x66000000), blurRadius: 3).toPaint(),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Drop old) => old.color != color || old.down != down;
}

/// Says to a screen reader which other skills moved with [moved].
void announceLinked(
  BuildContext context,
  List<SkillKey> moved, {
  required LanguageStanding standing,
  required List<SkillKey> shape,
  required bool course,
  required String language,
  bool notation = false,
}) {
  if (moved.isEmpty) return;
  final l10n = AppLocalizations.of(context)!;
  SemanticsService.sendAnnouncement(
    View.of(context),
    l10n.levelLinked(
      <String>[
        for (final key in moved)
          '${skillSliderName(l10n, key, shape: shape, language: language, notation: notation)}: '
              '${stopName(l10n, standing.level(key), course: _courseScale(key, course))}',
      ].join(' · '),
    ),
    Directionality.of(context),
  );
}
