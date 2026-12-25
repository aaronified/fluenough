import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/language_skills.dart';
import '../../core/data/spoken_languages.dart';
import '../../l10n/app_localizations.dart';
import 'language_page.dart';
import 'language_pick_list.dart';
import 'language_views.dart';

/// "Add a language" (#907): a search over every language, grouped by family
/// ([LanguagePickList]). Picking one opens its page; once the learner has
/// taken it up there, this page is left for the list.
class AddLanguagePage extends StatefulWidget {
  const AddLanguagePage({
    super.key,
    required this.spokenList,
    this.initialQuery,
  });

  final List<SpokenLanguage> spokenList;

  /// What the search holds on opening, such as a course's name (#918).
  final String? initialQuery;

  @override
  State<AddLanguagePage> createState() => _AddLanguagePageState();
}

class _AddLanguagePageState extends State<AddLanguagePage> {
  Future<void> _pick(LanguageView view) async {
    final state = AppScope.read(context);
    final added = state.listsLanguage(view.language);
    await showLanguagePage(context, widget.spokenList, view);
    if (!added && mounted && state.listsLanguage(view.language)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.languagesAddTitle)),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: state.settings,
          builder: (context, _) => LanguagePickList(
            views: languageViews(state, widget.spokenList),
            initialQuery: widget.initialQuery,
            isAdded: (v) => state.listsLanguage(v.language),
            onPick: _pick,
          ),
        ),
      ),
    );
  }
}
