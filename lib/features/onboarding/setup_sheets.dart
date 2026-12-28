/// The sheets of setup: what explains a course, and the frame the others
/// share. Opened from "What to learn" and from the summary.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/setup.dart';
import '../../core/languages/explaining.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/grouped_list.dart';
import '../languages/explaining_sheets.dart';
import '../languages/language_views.dart';

/// A sheet with [title] and a Close button, redrawn as the answers change.
Future<void> showSetupSheet(
  BuildContext context,
  SetupAnswers setup,
  String title,
  WidgetBuilder body,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => ListenableBuilder(
    listenable: setup,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 8),
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('sheet-close'),
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Builder(builder: body),
            ],
          ),
        ),
      );
    },
  ),
);

/// Which language the course [view] is explained in: the usual one, or one of
/// those it is made in.
Future<void> showSetupExplainSheet(
  BuildContext context,
  SetupAnswers setup,
  LanguageView view,
) {
  final l10n = AppLocalizations.of(context)!;
  final code = view.code;
  final title = l10n.explainSheetTitle(
    languageTitle(
      l10n,
      view.language,
      setup.courseStanding(view.language),
      view.nameIn(l10n),
    ),
  );
  String? readNote(String of) {
    if (of == setup.appLanguageCode) return null;
    return switch (setup.readLevelOf(of)) {
      ReadLevel.little => l10n.levelReadLittle,
      ReadLevel.notYet => l10n.levelReadNot,
      _ => null,
    };
  }

  return showSetupSheet(context, setup, title, (context) {
    final state = AppScope.of(context);
    final made = setup.made[code] ?? const <String>[];
    final own = setup.draft.natives[code];
    final usual = setup.usualExplaining;
    final follows = made.contains(usual);
    final chosen = own ?? (follows ? '' : setup.explaining(code, made));
    void choose(String value) {
      state.haptics.select();
      setup.chooseCourseNative(code, value.isEmpty ? null : value);
      Navigator.of(context).pop();
    }

    Widget row(String value, String name, [String? subtitle]) => GroupedTile(
      key: ValueKey<String>('setup-explain-in-$value'),
      title: name,
      subtitle: subtitle,
      onTap: () => choose(value),
      leading: Radio<String>(
        value: value,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: const VisualDensity(
          horizontal: VisualDensity.minimumDensity,
          vertical: VisualDensity.minimumDensity,
        ),
      ),
    );
    return RadioGroup<String>(
      groupValue: chosen,
      onChanged: (value) {
        if (value != null) choose(value);
      },
      child: GroupedList(
        children: <Widget>[
          if (follows) row('', explainerName(state, setup.all, usual)),
          for (final native in made)
            if (!follows || native != usual)
              row(
                native,
                explainerName(state, setup.all, native),
                readNote(native),
              ),
        ],
      ),
    );
  });
}
