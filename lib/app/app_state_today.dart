part of 'app_state.dart';

/// Today: what it remembers, the new words of the day and the daily plan.
extension AppStateToday on AppState {
  // ---------------------------------------------------------------------------
  // Today's saved summary (#875)

  /// What a saved summary was worked out for: see [TodaySummaries.stamp].
  String get _todayStamp => TodaySummaries.stamp(
    languages: <String>[
      ...<String>{...settings.learningLanguages, ...?currentProfile.languages},
    ],
    enabled: <Skill>[
      for (final skill in Skill.values)
        if (settings.isEnabled(skill)) skill,
    ],
    day: now(),
  );

  /// The language a summary is kept under: the one shown, or `*`. Worked
  /// out from the languages learned alone, never the catalog: a summary is
  /// read while the catalog loads, when [shownLanguage] has no language
  /// yet, so it must be filed under the same name before and after.
  String get _todayScope =>
      LanguageChoice.shown(settings.languageChoice, <String>[
        ...<String>{
          ...settings.learningLanguages,
          ...?currentProfile.languages,
        },
      ]) ??
      '*';

  /// The skill-tile numbers Today last showed for the language shown, read
  /// from the small summary saved with the settings, so that Today can draw
  /// its tiles while the catalog loads. Null when none was saved, or when it
  /// is stale: written by another app version, for other languages or with
  /// other skills switched on, or on another day.
  TodaySummary? get savedToday => TodaySummaries.read(
    saved: settings.todaySummary,
    stamp: _todayStamp,
    language: _todayScope,
  );

  /// Keeps [summary], Today's live numbers for the language shown, for the
  /// next launch. Debounced: the latest of those given by the end of the
  /// frame is written, and nothing is written if it is what is saved
  /// already. It waits for the frame's end, not for an idle slot, because
  /// an idle task leaves a timer pending when the screen is closed.
  void rememberToday(TodaySummary summary) {
    if (_disposed) return;
    _todayPending = summary;
    // The stamp and the scope are read when it is written, so that a
    // change of language in between is not filed under the old one.
    _todayLanguage = _todayScope;
    if (_todayScheduled) return;
    _todayScheduled = true;
    try {
      SchedulerBinding.instance.addPostFrameCallback((_) => flushToday());
    } catch (_) {
      // Without a scheduler there is nothing to wait for.
      flushToday();
    }
  }

  /// Whether [deckId] is a script deck with something of the script to teach:
  /// a passage deck listed with the letters holds none.
  bool _isScriptTaught(String deckId) =>
      progress.skills.isScriptDeck(deckId) &&
      deckById(deckId)?.deck.kind != DeckKind.reading;

  /// Words first drilled today, counted from the log once and then from
  /// the answers added since, so an answer costs one event and not the
  /// whole log. A word placement credited today was not taught, so it is not
  /// one of them (#2411). [now] is the clock.
  int newWordsToday(DateTime now) {
    final today = dateOnly(now);
    final log = progress.log;
    var at = _newWordsAt;
    if (at == null || at.day != today || log.length < at.read) {
      at = _newWordsAt = _NewWords(today);
    }
    for (var i = at.read; i < log.length; i++) {
      final e = log[i];
      // A word tried and not learned yet is no new word (Plan-Learned-Rule).
      if (e.attempt) continue;
      final pair = (e.cardId, e.mode);
      if (e.hasCreditShape) {
        at.creditedPairs[pair] = momentOf(e.at);
      } else if (e.at.isBefore(today)) {
        at.answeredEarlier.add(pair);
      } else if (isSameDay(e.at, now)) {
        at.answeredToday.add(pair);
      }
      if (e.at.isBefore(today)) {
        at.earlier.add(e.cardId);
        at.earlierPairs.add((e.cardId, e.mode));
      } else if (isSameDay(e.at, now)) {
        (e.hasCreditShape ? at.credited : at.todays).add(e.cardId);
        at.todaysPairs.putIfAbsent((
          e.cardId,
          e.mode,
        ), () => e.at.millisecondsSinceEpoch ~/ 1000);
        if (e.mode != DrillMode.reading && _isScriptTaught(e.deckId)) {
          at.todaysScript.putIfAbsent(
            e.cardId,
            () => e.at.millisecondsSinceEpoch ~/ 1000,
          );
        }
      }
    }
    at.read = log.length;
    return at.todays
        .where((id) => !at!.earlier.contains(id) && !at.credited.contains(id))
        .length;
  }

  /// Of [newWordsToday], the letters: the cards of script decks, which Today
  /// counts apart from words (#2480).
  int newLettersToday(DateTime now) {
    newWordsToday(now);
    final at = _newWordsAt!;
    return at.todaysScript.keys
        .where((id) => !at.earlier.contains(id) && !at.credited.contains(id))
        .length;
  }

  /// Script words first drilled today (a card of a script deck), for the
  /// day's [DailyBudget.catchUpScriptWords]. Letters placement credited
  /// today are not taught by the day's session, so they do not count.
  int scriptWordsToday(DateTime now) {
    newWordsToday(now);
    final at = _newWordsAt!;
    var count = 0;
    for (final MapEntry(key: id, value: seconds) in at.todaysScript.entries) {
      if (at.earlier.contains(id)) continue;
      if (settings.placedAtOf(Abilities.languageOf(id)).contains(seconds)) {
        continue;
      }
      count++;
    }
    return count;
  }

  /// New skills first answered today in [language], of words taught before
  /// today or credited by placement today (never the words a lesson taught
  /// today: their skills come with the lesson). What the day's
  /// [DailyBudget.newPairsPerDay] is spent on, so that on the day of
  /// placement none is offered.
  int newPairsToday(DateTime now, String language) {
    newWordsToday(now);
    final at = _newWordsAt!;
    final placed = settings.placedAtOf(language);
    var count = 0;
    for (final MapEntry(key: pair, value: seconds) in at.todaysPairs.entries) {
      if (at.earlierPairs.contains(pair) ||
          Abilities.languageOf(pair.$1) != language) {
        continue;
      }
      if (at.earlier.contains(pair.$1) || placed.contains(seconds)) count++;
    }
    return count;
  }

  /// Whether today's answer to the pair was the spot check of its credit: the
  /// first answer since placement credited it. Read from the log, as the
  /// pair's state no longer says so once it is answered (#2414).
  bool _wasSpotCheckedToday(String cardId, DrillMode mode) {
    newWordsToday(now());
    final at = _newWordsAt!;
    final pair = (cardId, mode);
    final credited = at.creditedPairs[pair];
    return credited != null &&
        at.answeredToday.contains(pair) &&
        !at.answeredEarlier.contains(pair) &&
        settings.placedAtOf(languageOfId(cardId)).contains(credited);
  }

  /// Whether [language]'s course has anything to teach this learner: a
  /// sign language learned without SignWriting has no unit at all (#2406).
  bool hasLessons(String language) =>
      courseUnits(language).any((unit) => unit.any((e) => e.cards.isNotEmpty));

  /// What the daily planner is given for [language], and plans: the same
  /// for Today ([dailyPlanFor]) and for the session ([nextDailyRound]), so
  /// that Today's numbers are the session's (#886, #885).
  DailyRound _planDaily(
    String language, {
    required Duration left,
    required int due,
    required int backlog,
    required int closest,
    required int fresh,
    required DateTime at,
    int paced = 0,
    int scriptFresh = 0,
    int taught = 0,
    bool whole = false,
    int cap = DailyPlanner.newCap,
  }) {
    final times = _timesIn(language, at);
    final teach = settings.teachTimeTotal(language: language);
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: times.secondsPerCard,
    );
    final plan = whole ? DailyPlanner.whole : DailyPlanner.next;
    // [due] is the reviews really due, of which [backlog] can pile up; [paced]
    // are the new skills of taught words the day introduces (they are
    // reviewed like the rest but never counted as waiting).
    return plan(
      left: left,
      due: due + paced,
      newAvailable: fresh,
      closest: closest,
      secondsPerReview: times.secondsPerCard,
      secondsPerTeach: DailyBudget.secondsPerTeach(teach.time, teach.cards),
      taughtSoFar: taught,
      catchingUp: DailyBudget.isCatchingUp(backlog, dayCards),
      catchUpNew: scriptFresh,
      cap: cap,
    );
  }

  /// The cards a daily round draws on in [language], none of them in
  /// [asked]: those due, the most forgotten first, and those not due, the
  /// closest to due first.
  ///
  /// [due] holds only the pairs really due (a state that is due): the new
  /// skills of a taught word, never asked, are [fresh], and no backlog
  /// (wiki, Plan-Today-Backlog).
  ///
  /// A card already reviewed today is never one of the closest: the session
  /// would not ask it again, so Today must not promise it either (#1007).
  /// Both read their pools from here, so what Today offers is what a
  /// session serves.
  ///
  /// With [keepGoing] (#1010), the closest are only those Keep going may pull
  /// forward ([DailyBudget.canPullForward]): due within a couple of days and
  /// not so fresh that the review is wasted. Today's own numbers never ask
  /// for it, so Keep going moves neither the tiles nor the chips.
  _DailyPools _dailyPools(
    String language,
    DateTime at,
    Set<String> asked, {
    bool keepGoing = false,
  }) {
    final queue = buildSession(DrillRequest.today(language: language));
    final due = <SessionItem>[
      for (final item in DailyBudget.mostForgottenFirst(queue.due, at))
        if (!asked.contains(item.card.id)) item,
    ];
    final fresh = _inPathOrder(language, <SessionItem>[
      for (final item in queue.fresh)
        if (!asked.contains(item.card.id)) item,
    ]);
    final today = dateOnly(at);
    final closest = <SessionItem>[
      for (final item in buildSession(
        DrillRequest(revise: true, language: language),
      ).items)
        if (item.state != null &&
            !item.state!.isDue(at) &&
            item.state!.lastReviewAt.isBefore(today) &&
            // A placed word is never a filler: it is never reviewed, or
            // spot-checked a few a day (#2414).
            placedReviewOf(item.card, item.mode) == null &&
            (!keepGoing ||
                DailyBudget.canPullForward(
                  item.state!,
                  at,
                  parameters: progress.parameters.forPair((
                    cardId: item.card.id,
                    mode: item.mode,
                  )),
                )) &&
            !asked.contains(item.card.id))
          item,
    ]..sort((a, b) => a.state!.dueAt.compareTo(b.state!.dueAt));
    return _DailyPools(
      due: due,
      closest: closest,
      fresh: fresh,
      // Spot checks are no backlog, however many a day has (#2414).
      backlog: due.where((item) => !_isSpotCheck(item)).length,
    );
  }

  /// Whether [item] is due only as a spot check of a placed word.
  bool _isSpotCheck(SessionItem item) =>
      placedReviewOf(item.card, item.mode) == PlacedReview.spotCheck &&
      isPlacedKnown(item.state!);

  /// [items] in the course's path order (the unit their deck is in), then
  /// in the order given: so that the first deck listed does not take every
  /// new skill of the day while later units wait (wiki, Plan-Today-Backlog).
  List<SessionItem> _inPathOrder(String language, List<SessionItem> items) {
    if (items.length < 2) return items;
    final unitOf = <String, int>{
      for (final (i, unit) in courseUnits(language).indexed)
        for (final entry in unit) entry.id: i,
    };
    int rank(SessionItem item) => unitOf[item.card.deckId] ?? 1 << 20;
    final ranked = <(SessionItem, int)>[
      for (final (i, item) in items.indexed) (item, i),
    ];
    ranked.sort((a, b) {
      final byUnit = rank(a.$1).compareTo(rank(b.$1));
      return byUnit != 0 ? byUnit : a.$2.compareTo(b.$2);
    });
    return <SessionItem>[for (final r in ranked) r.$1];
  }

  /// The new skills of taught words that [language]'s day introduces from
  /// [fresh], in path order: the day's [DailyBudget.newPairsPerDay] less
  /// those already introduced today, and none while the [due] reviews are a
  /// backlog (wiki, Plan-Today-Backlog).
  List<SessionItem> _pacedPairs(
    String language,
    DateTime at,
    List<SessionItem> fresh, {
    required int due,
    required int spent,
  }) {
    if (fresh.isEmpty) return const <SessionItem>[];
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: _timesIn(language, at).secondsPerCard,
    );
    if (DailyBudget.isCatchingUp(due, dayCards)) return const <SessionItem>[];
    final room = DailyBudget.newPairsPerDay(dayCards) - spent;
    // A reading passage's questions are never split.
    return room <= 0
        ? const <SessionItem>[]
        : SessionQueue.takeWhole(fresh, room);
  }

  /// How many of [fresh] script words may be taught while catching up, when
  /// [spent] were taught today: five a day in all (wiki, Plan-Today-Backlog).
  int _scriptRoom(int fresh, int spent) =>
      min(fresh, max(0, DailyBudget.catchUpScriptWords - spent));

  /// The cards of [language]'s script decks not taught yet: the script the
  /// learner has yet to read, which a backlog of reviews never holds back
  /// (wiki, Plan-Today-Backlog). A script deck of a script the learner does
  /// not learn is not in the course, so only the script being learned is
  /// here.
  List<Card> scriptUntaughtCards(String language) => <Card>[
    for (final card in untaughtCards(language))
      if (_isScriptTaught(card.deckId)) card,
  ];

  /// The day's session in [language], run on a clock (#886): the time left
  /// today, which is the day's minutes less what is spent, or a step of
  /// minutes once it is all spent ("Keep going"). Null for a language the
  /// learner has no decks of.
  ///
  /// With [keepGoing] (#1010), or once the minutes are all spent, it is a
  /// Keep going stretch: a five minute clock shown as the time taken, and
  /// the rule of [nextDailyRound] for it.
  DailyRun? startDaily(String language, {bool keepGoing = false}) {
    final info = <LanguageInfo>[
      for (final entry in decksOf(language)) entry.language,
    ].firstOrNull;
    if (info == null) return null;
    final plan = dailyPlanFor(info);
    final left = Duration(minutes: plan.minutes) - plan.spent;
    // The budget is spent, or Keep going was asked for: this stretch is
    // shown as the time taken (#1009).
    final going = keepGoing || plan.finished || left <= Duration.zero;
    if (!going) settings.noteDayOpened(language, now(), plan.minutes);
    return DailyRun(
      language: language,
      clock: DailyCountdown(
        budget: going ? const Duration(minutes: DailyBudget.stepMinutes) : left,
        now: now(),
        countsUp: going,
      ),
      spentAtStart: plan.spent,
      dayMinutes: plan.minutes,
      keepGoing: going,
      taughtBefore: newWordsToday(now()),
      pairsBefore: newPairsToday(now(), language),
      scriptBefore: scriptWordsToday(now()),
    );
  }

  /// The next round of [run]'s session, built only when the last is done
  /// (#886, owner, 2026-10-29 and 2026-10-30): empty when the time is used
  /// up or nothing is left to ask.
  ///
  /// The round's size follows the time left ([DailyPlanner.next]). While
  /// reviews are due they come most forgotten first, with new words
  /// between. With none due, new words are taught, up to 15 in all, and
  /// asked twice with older reviews mixed in; the rest of the time is
  /// filled with reviews of the cards closest to due.
  List<SessionItem> nextDailyRound(DailyRun run) {
    final at = now();
    final language = run.language;
    final going = run.keepGoing;
    final pools = _dailyPools(language, at, run.asked, keepGoing: going);
    final due = pools.due;
    final closest = pools.closest;
    var fresh = untaughtCards(language).length;
    final scriptSpent = max(
      scriptWordsToday(at),
      run.scriptBefore + run.scriptTaught,
    );
    var scriptFresh = _scriptRoom(
      scriptUntaughtCards(language).length,
      scriptSpent,
    );
    final paced = _pacedPairs(
      language,
      at,
      pools.fresh,
      due: pools.backlog,
      spent: max(newPairsToday(at, language), run.pairsBefore + run.pairs),
    );
    // Keep going teaches against the whole day's taught total, not just this
    // stretch's, under a cap a little over the day's (#1010).
    final dayCards = DailyBudget.cardsFor(
      settings.dailyMinutesFor(language),
      secondsPerCard: _timesIn(language, at).secondsPerCard,
    );
    final cap = going
        ? DailyBudget.keepGoingNewCap(due: pools.backlog, dayCards: dayCards)
        : DailyPlanner.newCap;
    final taughtSoFar = going
        ? max(newWordsToday(at), run.taughtBefore + run.taught)
        : run.taught;
    for (var attempt = 0; attempt < 2; attempt++) {
      final round = _planDaily(
        language,
        left: run.clock.remainingAt(at),
        due: due.length,
        backlog: pools.backlog,
        closest: closest.length,
        fresh: fresh,
        at: at,
        paced: paced.length,
        scriptFresh: scriptFresh,
        taught: taughtSoFar,
        cap: cap,
      );
      if (round.isEmpty) return const <SessionItem>[];
      // Some new skills are kept a place even when the due reviews would
      // fill the round, so that they never wait for ever.
      final reserve = min(
        min(paced.length, DailyBudget.newPairsMinPerDay(dayCards)),
        round.reviews,
      );
      final head = due.take(round.reviews - reserve).toList();
      final picked = round.reviews > 0
          ? <SessionItem>[...head, ...paced.take(round.reviews - head.length)]
          : closest.take(round.fillers).toList();
      final servedPairs = picked.where(paced.contains).length;
      final older = _asked(picked);
      var learning = const <SessionItem>[];
      if (round.newWords > 0) {
        learning = lessonFor(
          DrillRequest.lesson(language: language),
          words: round.newWords,
          beyondRoom: true,
          fillers: older,
          exclude: run.asked,
          // Catching up, only the script yet to be read is taught.
          scriptOnly: DailyBudget.isCatchingUp(pools.backlog, dayCards),
        );
        if (learning.isEmpty) {
          // Nothing to teach after all: plan again without new words.
          fresh = 0;
          scriptFresh = 0;
          continue;
        }
      }
      // The new words are laid out by the learn rule, a question of an older
      // review between theirs where it needs one; the other reviews come
      // before and after them, never inside.
      final spare = older.where((o) => !learning.any((l) => identical(l, o)));
      final rest = spare.toList();
      final before = (rest.length / 2).round();
      final items = <SessionItem>[
        ...rest.take(before),
        ...learning,
        ...rest.skip(before),
      ];
      if (items.isEmpty) return items;
      final shown = <SessionItem>[
        for (final item in learning)
          if (item.ask.onlyShows) item,
      ];
      final taughtIds = <String>{};
      final scriptIds = <String>{};
      for (final item in shown.isEmpty ? learning : shown) {
        final members = item.group.isEmpty ? <SessionItem>[item] : item.group;
        taughtIds.addAll(members.map((member) => member.card.id));
        scriptIds.addAll(
          members
              .where((member) => _isScriptTaught(member.card.deckId))
              .map((member) => member.card.id),
        );
      }
      run.taught += taughtIds.length;
      run.pairs += servedPairs;
      run.scriptTaught += scriptIds.length;
      for (final item in items) {
        run.asked.add(item.card.id);
        for (final member in item.group) {
          run.asked.add(member.card.id);
        }
      }
      return items;
    }
    return const <SessionItem>[];
  }
}

/// What a daily round draws on ([AppStateToday._dailyPools]).
class _DailyPools {
  const _DailyPools({
    required this.due,
    required this.closest,
    required this.fresh,
    required this.backlog,
  });

  /// Pairs really due, the most forgotten first.
  final List<SessionItem> due;

  /// How many of [due] can be a backlog: all but the spot checks of placed
  /// words.
  final int backlog;

  /// Pairs not due, the closest to due first.
  final List<SessionItem> closest;

  /// The new skills of taught words, never asked: no backlog.
  final List<SessionItem> fresh;
}

/// The words first drilled today, counted as far as [read] answers of the
/// log.
class _NewWords {
  _NewWords(this.day);
  final DateTime day;
  int read = 0;
  final Set<String> earlier = <String>{};
  final Set<String> todays = <String>{};

  /// The words placement credited today.
  final Set<String> credited = <String>{};

  /// The `(card, skill)` pairs answered before today and those answered
  /// today, for [AppStateToday.newPairsToday].
  final Set<(String, DrillMode)> earlierPairs = <(String, DrillMode)>{};
  final Map<(String, DrillMode), int> todaysPairs =
      <(String, DrillMode), int>{};

  /// The pairs placement credited, each with the second it did, and those
  /// answered by the learner before today and today, for the day's spot
  /// checks.
  final Map<(String, DrillMode), int> creditedPairs =
      <(String, DrillMode), int>{};
  final Set<(String, DrillMode)> answeredEarlier = <(String, DrillMode)>{};
  final Set<(String, DrillMode)> answeredToday = <(String, DrillMode)>{};

  /// The cards of script decks answered today.
  final Map<String, int> todaysScript = <String, int>{};
}

/// What Today's numbers were worked out from ([AppState.memoToday]).
typedef _TodayStamp = (_Stamp, Object, int, Object?, String?, CatalogStatus);
