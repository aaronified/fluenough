import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/catalog_set.dart' show LoadPhase;
import '../../l10n/app_localizations.dart';
import 'page_parts.dart';

/// Reads the unit of [language] when a page of it opens, and draws a spinner
/// in the page's place until it is there (ADR-0062,
/// Plan-Lazy-Language-Loading, P-C4): culture, topics, situations and what
/// lists a language's facts read that one language's files, and the learner
/// may open them for a language the bar is not on.
///
/// Draws [child] at once when the catalog is read whole, when the language is
/// not on the phone and when its unit is read. A unit that failed says so and
/// offers Try again, which reads it again (APP-UI-002); the page is never
/// drawn as a language with nothing in it.
class LanguageUnitLoader extends StatefulWidget {
  const LanguageUnitLoader({
    super.key,
    required this.language,
    required this.child,
  });

  final String language;
  final Widget child;

  @override
  State<LanguageUnitLoader> createState() => _LanguageUnitLoaderState();
}

class _LanguageUnitLoaderState extends State<LanguageUnitLoader> {
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    if (state.isLanguageReading(widget.language)) {
      unawaited(state.ensureLoaded(widget.language));
    }
  }

  Future<void> _retry() async {
    final state = AppScope.read(context);
    setState(() => _retrying = true);
    await state.ensureLoaded(widget.language);
    if (!mounted) return;
    setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    if (_retrying || state.isLanguageReading(widget.language)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n.commonLoadingDecks,
          ),
        ),
      );
    }
    if (state.languageLoad(widget.language).phase == LoadPhase.failed) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.error_outline,
          title: l10n.commonDecksFailed,
          body: l10n.commonLanguageFailedBody,
          action: FilledButton(
            onPressed: _retry,
            child: Text(l10n.commonRetry),
          ),
        ),
      );
    }
    return widget.child;
  }
}
