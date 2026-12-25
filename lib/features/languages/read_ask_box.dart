/// The question under a language just picked, when the learner was never
/// asked how well they read what would explain it (wiki/Plan-Language-
/// Selection.md): one language, how well; several, which.
library;

import 'package:flutter/material.dart';

import '../../core/languages/explaining.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import 'skill_sliders.dart' show levelName;

class ReadAskBox extends StatefulWidget {
  const ReadAskBox({
    super.key,
    required this.codes,
    required this.name,
    required this.onAnswer,
  });

  /// The languages to ask about.
  final List<String> codes;

  /// A language's name, from its code.
  final String Function(String code) name;

  /// Called with how well each of [codes] is read.
  final void Function(List<String> codes, int level) onAnswer;

  @override
  State<ReadAskBox> createState() => _ReadAskBoxState();
}

class _ReadAskBoxState extends State<ReadAskBox> {
  /// The one of several languages picked to say how well it is read.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tint = theme.extension<ModeColors>()!.pillLearn;
    final codes = widget.codes;
    if (codes.isEmpty) return const SizedBox.shrink();
    final name = widget.name;
    final one = codes.length == 1
        ? codes.first
        : codes.contains(_picked)
        ? _picked
        : null;
    void answer(List<String> codes, int level) {
      setState(() => _picked = null);
      widget.onAnswer(codes, level);
    }

    Widget chip(String key, String label, VoidCallback onPressed) => ActionChip(
      key: ValueKey<String>(key),
      label: Text(label, softWrap: true, maxLines: 3),
      color: WidgetStatePropertyAll<Color>(tint.container),
      side: BorderSide(color: tint.onContainer),
      labelStyle: theme.textTheme.labelLarge!.copyWith(color: tint.onContainer),
      onPressed: onPressed,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        liveRegion: true,
        child: Container(
          key: const ValueKey<String>('add-ask'),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 8),
          decoration: BoxDecoration(
            color: tint.container,
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                one != null
                    ? l10n.setupAskOne(name(one))
                    : l10n.setupAskMany(
                        codes.map(name).join(l10n.commonListSeparator),
                      ),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: tint.onContainer,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  if (one != null)
                    for (var level = 0; level <= ReadLevel.well; level++)
                      chip(
                        'ask-level-$level',
                        levelName(l10n, level),
                        () => answer(<String>[one], level),
                      )
                  else ...<Widget>[
                    for (final code in codes)
                      chip(
                        'ask-$code',
                        name(code),
                        () => setState(() => _picked = code),
                      ),
                    chip(
                      'ask-none',
                      l10n.setupAskNone,
                      () => answer(codes, ReadLevel.notYet),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
