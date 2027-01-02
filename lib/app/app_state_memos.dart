part of 'app_state.dart';

/// The kept answers of Today and of a course, and the stamps they go by.
extension AppStateMemos on AppState {
  /// Times [body] as the span [what] when marks are kept.
  Future<T> _span<T>(
    String what,
    FutureOr<T> Function() body, {
    Map<String, Object?> extra = const <String, Object?>{},
  }) {
    final m = marks;
    return m == null ? Future<T>.sync(body) : m.span(what, body, extra: extra);
  }

  /// Tells the screens once the calendar day has changed, for an app left
  /// open past midnight or opened again the next day: the date, the ring,
  /// the streak and what is due are the new day's (#2408). Nothing happens
  /// while it is still the same day.
  void checkDay() {
    final today = dateOnly(now());
    if (_disposed || today == _day) return;
    _day = today;
    _derived.clear();
    _notifyKeepingStructure();
  }

  /// [compute]'s value for [language]'s course path, worked out once for what
  /// it reads (that language's progress, the settings, its decks, the voices
  /// and the clock's half minute) and kept until one changes, so that the
  /// Decks tab rebuilding for the search bar, a folded level or another
  /// notification does not walk every unit of the course again (device log,
  /// 0.13.2: 2.5 to 4 s each time).
  T memoCourse<T>(String language, T Function() compute) {
    final stamp = (_stampOf(language), _voiceChanges);
    final kept = _courseMemo[language];
    if (kept != null && kept.$1 == stamp) return kept.$2 as T;
    final value = compute();
    courseMemoComputed++;
    _courseMemo[language] = (stamp, value);
    return value;
  }

  /// Logs how long Today's numbers took to work out, for the first few
  /// builds only: the first ready frame's share of the start (#1699).
  void noteTodayNumbers(int ms) {
    if (_todayNumbersLogged >= 3) return;
    _todayNumbersLogged++;
    marks?.record(
      'TodayNumbers.of',
      ms,
      extra: <String, Object?>{'build': _todayNumbersLogged},
    );
  }

  /// The English synonym sets, [SynonymSets.empty] until [warmSynonyms] has
  /// read them: an answer given before then is graded without them.
  SynonymSets get synonyms => _synonyms;

  /// Starts reading the synonym sets, once. Never throws: a file that cannot
  /// be read is no sets.
  void warmSynonyms() {
    final load = _synonymLoader;
    if (load == null) return;
    _synonymsLoading ??= () async {
      try {
        _synonyms = await load();
      } catch (_) {
        _synonyms = SynonymSets.empty;
      }
    }();
  }

  /// Where cards' recordings and images are on the phone: those downloaded
  /// with their decks, unless one was given.
  CardMedia get media => _media ?? deckDownloads?.files ?? const NoCardMedia();

  /// What the queues read from the voices and the recogniser, as the counts
  /// see it (#857): for each language the decks teach, whether it counts as
  /// spoken and as heard.
  List<bool> _queueInputs() {
    final seen = <String>{};
    final inputs = <bool>[];
    for (final entry in decks) {
      final language = entry.language;
      if (!seen.add('${language.code}/${language.ttsTag}/${language.script}')) {
        continue;
      }
      inputs
        ..add(_countsAsSpoken(language))
        ..add(_countsAsHeard(language));
    }
    return inputs;
  }

  /// Notifies about a change to the voices or the recogniser. It is a
  /// structural change only if what the queues read from them changed since
  /// [before]; returns what they read now.
  List<bool> _notifyVoiceChange(List<bool> before) {
    // What was worked out from the old answers must not be read again.
    _derived.clear();
    _voiceChanges++;
    final now = _queueInputs();
    var same = now.length == before.length;
    for (var i = 0; same && i < now.length; i++) {
      same = now[i] == before[i];
    }
    if (same) {
      _notifyKeepingStructure();
    } else {
      _notifyStructural('voices');
    }
    return now;
  }

  /// What a value kept for language [scope] ('*' for all) was worked out
  /// from. Approximation: the clock counts in 30 second steps, so a card
  /// that falls due shows up to 30 seconds late in a kept value.
  _Stamp _stampOf(String scope) => (
    answers: scope == '*' ? _anyProgressVersion : progress.versionOf(scope),
    progress: _otherProgressVersion,
    settings: _settingsVersion,
    structure: _structureVersion,
    clock: now().millisecondsSinceEpoch ~/ 30000,
    unit: _unitStamp(scope),
  );

  /// What the loaded units were read as, for a value kept about [scope]
  /// ('*' for all): reading another language's unit leaves a language's kept
  /// values as they were, and reading its own drops them (ADR-0062). Always 0
  /// when the catalog is read whole.
  int _unitStamp(String scope) {
    if (!_perLanguage) return 0;
    final set = deckCatalog.catalogSet;
    return scope == '*' ? set.versionSum : set.versionOf(scope);
  }

  /// [compute]'s value for [kind] of language [code], the one worked out
  /// for the current stamp, or when [first] (one of the first languages)
  /// worked out now. Otherwise the last value, or null when there is none
  /// yet, and a refresh is queued.
  T? lazyFor<T>(
    String kind,
    String code,
    T Function() compute, {
    required bool first,
  }) {
    final key = '$kind/$code';
    final stamp = _stampOf(code);
    final kept = _lazy[key];
    if (kept != null && kept.$1 == stamp) return kept.$2 as T?;
    if (first || _lazyOff) {
      final value = compute();
      _lazy[key] = (stamp, value);
      _lazyPending.remove(key);
      return value;
    }
    _lazyPending[key] = () => _lazy[key] = (_stampOf(code), compute());
    _scheduleLazy();
    return kept?.$2 as T?;
  }

  void _scheduleLazy() {
    if (_lazyScheduled || _disposed) return;
    _lazyScheduled = true;
    try {
      SchedulerBinding.instance.scheduleTask<void>(_runLazy, Priority.idle);
    } catch (_) {
      _lazyScheduled = false;
      _lazyOffNow();
    }
  }

  /// Without a scheduler there is nothing to wait for: work the queue out.
  void _lazyOffNow() {
    while (_lazyPending.isNotEmpty) {
      _lazyPending.remove(_lazyPending.keys.first)!();
    }
  }
}

/// What a kept value was worked out from ([AppStateMemos._stampOf]).
typedef _Stamp = ({
  int answers,
  int progress,
  int settings,
  int structure,
  int clock,
  int unit,
});

/// Values kept for one language, with what they were worked out from.
class _Kept {
  _Stamp? stamp;
  final Map<Object, Object?> values = <Object, Object?>{};
}
