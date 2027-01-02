part of 'app_state.dart';

/// What is due, building a session, placed cards, choices and recording.
extension AppStateSessions on AppState {
  // ---------------------------------------------------------------------------
  // Sessions

  /// The modes a session may use: skills the learner has switched on, whose
  /// drill is available, and which the scheduler knows.
  Set<DrillMode> get sessionModes => _modes(ignorePauses: false);

  Set<DrillMode> _modes({required bool ignorePauses}) => <DrillMode>{
    for (final skill in Skill.values)
      if (settings.isEnabled(skill) &&
          (ignorePauses || !settings.isPaused(skill, now())) &&
          features.isAvailable(skill.feature))
        ...skill.modes,
  };

  /// Whether lessons ask a card a mode: its language's switches and, for a
  /// letter deck, how well its letters are known ([LessonRules]). With
  /// [studying], a learner chose the cards, so a letter deck the course
  /// leaves out is asked all the same. Each deck's rules are read once.
  bool Function(Card card, DrillMode mode) _lessonsAsk({
    bool studying = false,
  }) {
    final decks = <String, bool Function(DrillMode mode)>{};
    return (card, mode) => decks.putIfAbsent(card.deckId, () {
      final entry = deckOf(card);
      if (entry == null) return (_) => true;
      final rules = lessonRulesOf(entry.language.code);
      final letters = letterScriptOf(entry);
      return (mode) => rules.allows(mode, letters: letters, studying: studying);
    })(mode);
  }

  /// Whether lessons ask a pair of one of [languages], whose units are not
  /// loaded: only the log says whether its card is a letter one.
  bool Function(ProgressKey key) _askedByLog(Set<String> languages) {
    final letters = <String>{};
    // A passage's question is kept with the letter decks and is no letter.
    final passages = <String>{};
    for (final event in progress.log) {
      if (!languages.contains(languageOfId(event.cardId))) continue;
      if (event.mode == DrillMode.reading) {
        passages.add(event.cardId);
      } else if (progress.skills.isScriptDeck(event.deckId)) {
        // Heard only, it is told by its deck, where that one is loaded.
        if (deckById(event.deckId)?.deck.kind == DeckKind.reading) {
          passages.add(event.cardId);
        } else {
          letters.add(event.cardId);
        }
      }
    }
    letters.removeAll(passages);
    final rules = <String, LessonRules>{
      for (final code in languages) code: lessonRulesOf(code),
    };
    return (key) =>
        rules[languageOfId(key.cardId)]?.allowsSome(
          key.mode,
          letters: letters.contains(key.cardId),
        ) ??
        false;
  }

  /// Whether a pair counts as due, as Today counts it: in the decks the
  /// profile learns, in the skills switched on and lessons ask, and not set
  /// aside.
  ///
  /// A language the catalog has not read (one language at a time, ADR-0062)
  /// counts by the log: a pair of a language the profile learns that is on
  /// the phone is due without a look at the language's cards, which are not
  /// loaded. It differs from the exact count only by a card a deck update
  /// removed, and is exact once the language is loaded. Only a count across
  /// languages ([onlyShown] false) reads this; the shown language is loaded.
  bool Function(ProgressKey key) _countsAsDue({bool onlyShown = true}) {
    final modes = _modes(ignorePauses: true);
    final learned = <String, Card>{};
    for (final entry
        in onlyShown ? profileDecks : _learnedDecks(onlyShown: false)) {
      for (final card in entry.cards) {
        learned.putIfAbsent(card.id, () => card);
      }
    }
    final asks = _lessonsAsk();
    final byLog = onlyShown ? const <String>{} : _learnedUnloadedLanguages();
    final logged = byLog.isEmpty ? null : _askedByLog(byLog);
    final leeches = progress.leechEffects;
    return (key) {
      final card = learned[key.cardId];
      return (card != null
              ? asks(card, key.mode)
              : logged?.call(key) ?? false) &&
          modes.contains(key.mode) &&
          !leeches.isSetAside(key) &&
          !_restsAsPlaced(key);
    };
  }

  /// The languages the profile learns that are on the phone and whose units
  /// are not loaded: the ones a count of due pairs takes from the log alone.
  /// None when the catalog is read whole.
  Set<String> _learnedUnloadedLanguages() {
    if (!_perLanguage) return const <String>{};
    final profile = currentProfile;
    final set = deckCatalog.catalogSet;
    return <String>{
      for (final language in languages)
        if (profile.learns(language.code) &&
            !set.loadOf(language.code).isLoaded)
          language.code,
    };
  }

  /// Whether [language] has a review due now, counted from the log alone:
  /// for a language whose unit is not loaded, such as the dot on the language
  /// bar or the next language a summary offers. The same pairs
  /// [dueForecast] counts, so the two agree.
  bool hasDueInLog(String language) {
    final modes = _modes(ignorePauses: true);
    final asked = _askedByLog(<String>{language});
    final leeches = progress.leechEffects;
    final due = progress.dueByDay(
      now(),
      days: 1,
      counts: (key) =>
          languageOfId(key.cardId) == language &&
          asked(key) &&
          modes.contains(key.mode) &&
          !leeches.isSetAside(key) &&
          !_restsAsPlaced(key),
    );
    return due.first > 0;
  }

  /// Whether [code] has something left in its own session: its queue, or for
  /// a language not read yet, a review due in the log (the cards are not
  /// loaded to ask).
  bool _hasTodayWork(String code) {
    final request = DrillRequest.today(language: code);
    return isSessionLoading(request)
        ? hasDueInLog(code)
        : buildSession(request).isNotEmpty;
  }

  /// Whether the language [request] draws on is on the phone and not read
  /// yet, so that [buildSession] has nothing to build from: the caller waits
  /// on [ensureRequestLoaded] and builds again. Never true when the catalog
  /// is read whole. A request that names no language takes the language the
  /// bar shows.
  bool isSessionLoading(DrillRequest request) {
    if (!_perLanguage) return false;
    final named = request.languages;
    final codes = named.isNotEmpty ? named : <String>{?shownLanguage};
    return codes.any((code) => !languageLoad(code).isLoaded && _onPhone(code));
  }

  bool _onPhone(String code) => summaryOf(code) != null;

  /// Reads the units [request] draws on that are not loaded, in a worker, so
  /// that [buildSession] and the lesson and daily builders have the cards.
  /// Does nothing when the catalog is read whole. Never throws: a language
  /// that cannot be read stays failed and its session is empty.
  Future<void> ensureRequestLoaded(DrillRequest request) async {
    if (!_perLanguage) return;
    final named = request.languages;
    final codes = named.isNotEmpty ? named : <String>{?shownLanguage};
    for (final code in codes) {
      if (_onPhone(code)) await ensureLoaded(code);
    }
  }

  /// What [skill]'s tile on Today counts and starts (#1009): every card
  /// waiting in the skill, whatever the day's time budget, and only what can
  /// be drilled now. The tile's number is this queue's length and tapping
  /// the tile drills this queue ([DrillRequest.tile]), so the two cannot
  /// differ. Empty while the skill is switched off.
  SessionQueue skillTile(Skill skill) => settings.isEnabled(skill)
      ? buildSession(DrillRequest.tile(skill))
      : SessionQueue.empty;

  SessionQueue _buildSession(
    DrillRequest request, {
    bool ignorePauses = false,
  }) {
    final ids = request.deckIds;
    final language = request.language;
    // A request that names a language takes its decks even while the bar
    // shows another, as the summary offers the next language (#528).
    final List<DeckEntry> decks;
    if (ids != null) {
      decks = <DeckEntry>[
        for (final entry in drillDecks)
          if (ids.contains(entry.id)) entry,
      ];
    } else if (language == null) {
      decks = profileDecks;
    } else {
      decks = _learnedDecks(onlyShown: false, language: language);
    }
    final scope = request.script;
    final tags = request.tags;
    List<Card> tagged(Iterable<Card> cards) => <Card>[
      for (final card in cards)
        if (tags.isEmpty || card.tags.any(tags.contains)) card,
    ];
    // The script decks' Recognition and Write are the Script tile's, apart
    // from the word skills' (owner, 2026-10-24).
    final split = ScriptSplit(progress.skills.scriptDecks);
    // A script not learned has no Script tile and nothing to practise (#1104).
    final cards = split.cardsFor(
      scope,
      tagged(<Card>[
        for (final entry in decks)
          if (scope != ScriptScope.only || !leavesOut(entry)) ...entry.cards,
      ]),
    );

    // A named skill is drilled even if switched off in Settings, as the
    // deck page offers it, but not while it is paused.
    final named = request.named;
    final modes = split.modesFor(
      scope,
      named == null
          ? _modes(ignorePauses: ignorePauses)
          : <DrillMode>{
              for (final skill in named)
                if (features.isAvailable(skill.feature) &&
                    (ignorePauses || !settings.isPaused(skill, now())))
                  ...skill.modes,
            },
    );

    // A new pair is a new skill of a word already taught: a word is new
    // once, in its lesson (ADR-0024). Only an untaught request takes those
    // of words not taught yet.
    final newLimit = request.revise ? 0 : cards.length;

    // A skill switched off for a language is not drilled in it (#89), and
    // nothing is heard while sound is off.
    // A request for [DrillRequest.drillableOnly] counts a voice or a
    // recogniser still being checked as missing (#1009).
    final strict = request.drillableOnly;
    final voiced = derived<Map<String, bool>>(
      ('voiced', strict),
      () => <String, bool>{
        for (final entry in drillDecks)
          entry.id:
              (strict
                  ? canSpeak(entry.language)
                  : _countsAsSpoken(entry.language)) &&
              !settings.isOffFor(Skill.listening, entry.language.code),
      },
    );
    final heard = derived<Map<String, bool>>(
      ('heard', strict),
      () => <String, bool>{
        for (final entry in drillDecks)
          entry.id:
              (strict
                  ? canHear(entry.language)
                  : _countsAsHeard(entry.language)) &&
              !settings.isOffFor(Skill.speaking, entry.language.code),
      },
    );
    final leeches = progress.leechEffects;
    final asks = _lessonsAsk(studying: ids != null || request.cardIds != null);
    final fromToday =
        ids == null &&
        request.cardIds == null &&
        !request.revise &&
        !request.lesson &&
        !request.numbers;
    // A tile of Today: one skill's share of the day. It holds the spot checks
    // the day picked and no others, and a placed word's skill never asked is
    // not waiting: the day introduces a few at a time (#2413).
    final tile = fromToday && (named != null || scope == ScriptScope.only);
    final daySpots = tile && _hasPlacedWords
        ? <(String, DrillMode)>{
            for (final item in buildSession(
              DrillRequest.today(language: language),
              ignorePauses: ignorePauses,
            ).due)
              (item.card.id, item.mode),
          }
        : null;
    SessionQueue queueOf(
      List<Card> cards, {
      required int newCardLimit,
      bool Function(Card card)? canIntroduce,
    }) => SessionQueue.build(
      cards: cards,
      stateOf: (card, mode) => progress.stateOf(card.id, mode),
      hasVoice: (card) => voiced[card.deckId] ?? false,
      canHear: (card) => heard[card.deckId] ?? false,
      now: now(),
      newCardLimit: newCardLimit,
      isSetAside: (card, mode) =>
          leeches.isSetAside((cardId: card.id, mode: mode)) ||
          split.leavesOut(scope, card, mode) ||
          !asks(card, mode),
      reviseAll: request.revise,
      // A session of new cards only offers a card's new pair even while
      // another of its pairs is due, so a deck with reviews due is not
      // taken for finished.
      newEvenIfDue: request.newOnly,
      // Today and a language's review show a few of a deck's known cards
      // for the deck (#680); a deck's own review, a lesson and revising
      // show them all.
      sampleKnown: fromToday,
      // A session of one skill samples a deck by what the deck had today in
      // every skill that is on, as Today's does: else a miss in another
      // skill makes Today ask more cards than the skill's tile then finds.
      sampleModes: fromToday ? _modes(ignorePauses: ignorePauses) : null,
      // What placement credited follows its course's choice (#761), but
      // only in Today: from a deck page the learner can revise or practise
      // placed words, whatever the choice.
      placedOf: fromToday ? placedReviewOf : null,
      spotChecked: fromToday && _hasPlacedWords
          ? (card, mode) => _wasSpotCheckedToday(card.id, mode)
          : null,
      daySpots: daySpots == null
          ? null
          : (card, mode) => daySpots.contains((card.id, mode)),
      modes: modes,
      canIntroduce: canIntroduce,
      siblingsOf: siblingsOf,
    );

    final queue = queueOf(
      cards,
      newCardLimit: newLimit,
      canIntroduce: request.untaught
          ? null
          : tile
          ? (card) => isTaught(card) && !_isPlacedCard(card)
          : isTaught,
    );
    return request.newOnly ? queue.withoutDue() : queue;
  }

  /// [compute]'s value for [key], worked out once and kept until progress,
  /// settings or this state changes. [key] must name what [compute] reads
  /// besides those.
  T derived<T>(Object key, T Function() compute) {
    if (_derived.containsKey(key)) return _derived[key] as T;
    final value = compute();
    _derived[key] = value;
    return value;
  }

  /// Whether the pair still stands as placement credited it: its one review
  /// is the credit, which the learner has not answered since.
  bool _isCredited(String cardId, DrillMode mode) {
    final moments = settings.placedAtOf(languageOfId(cardId));
    if (moments.isEmpty) return false;
    final state = progress.stateOf(cardId, mode);
    return state != null &&
        isPlacementOnly(state) &&
        moments.contains(momentOf(state.lastReviewAt));
  }

  /// Whether placement found [card] known: its deck is placed, or one of its
  /// skills still stands as credited.
  bool _isPlacedCard(Card card) {
    final entry = deckById(card.deckId);
    return (entry != null && isPlaced(entry)) ||
        DrillMode.drills.any((mode) => _isCredited(card.id, mode));
  }

  /// Whether a credited pair rests by its course's choice, so that no count
  /// of reviews to come takes it for one: never reviewed, or spot-checked a
  /// few a day ([kSpotChecksPerDay]).
  bool _restsAsPlaced(ProgressKey key) =>
      settings.placedReviewOf(languageOfId(key.cardId)) !=
          PlacedReview.keepReviewing &&
      _isCredited(key.cardId, key.mode);

  /// Whether any course has placed words.
  bool get _hasPlacedWords =>
      settings.placedDecks.isNotEmpty ||
      languages.any((l) => settings.placedAtOf(l.code).isNotEmpty);

  /// Whether answering [item] writes no review (#761): a pair placement
  /// credited in a course set to Set in stone, which the learner can still
  /// revise or practise from a deck page, as it counts as learnt already.
  bool keepsOutOfLog(SessionItem item) =>
      placedReviewOf(item.card, item.mode) == PlacedReview.setInStone;

  Set<String> _placedAcross() {
    final placed = settings.placedDecks;
    if (placed.isEmpty) return const <String>{};
    final out = <String>{...placed};
    // The same core's deck in each course: hi-en-market is hi-bn-market. Read
    // from the placed ids alone, so that it holds once the first is off the
    // phone (ADR-0064).
    final cores = <String>{for (final id in placed) ?coreIdOfDeck(id)};
    for (final entry in decks) {
      final course = '${entry.language.code}-${entry.deck.native.code}-';
      if (entry.id.startsWith(course) &&
          cores.contains(coreIdOfDeck(entry.id))) {
        out.add(entry.id);
      }
    }
    // A unit placed whole in one course is placed in each, decks its
    // native language alone has included: the courses read one path, so
    // their plans' units line up.
    final byLanguage = <String, List<CoursePath>>{};
    for (final path in _catalog.paths.values) {
      byLanguage.putIfAbsent(path.language, () => <CoursePath>[]).add(path);
    }
    for (final paths in byLanguage.values) {
      for (final from in paths) {
        for (final (i, unit) in from.plan.indexed) {
          if (unit.decks.isEmpty || !unit.decks.every(placed.contains)) {
            continue;
          }
          for (final to in paths) {
            if (i < to.plan.length) out.addAll(to.plan[i].decks);
          }
        }
      }
    }
    return out;
  }

  /// The units Today teaches new cards from: for each language the profile
  /// learns, the first unit of its course's path that is not finished and
  /// the one after it. The course is the one taught from [courseNative]
  /// ([courseUnits]). A course
  /// without a path is taught as if each deck were a unit, in catalog order,
  /// and a deck its path leaves out follows it as a unit of its own.
  List<List<DeckEntry>> get pendingUnits => _pendingUnits ??= _findPending();

  /// Whether [entry] is in one of the [pendingUnits].
  bool isPending(DeckEntry entry) =>
      pendingUnits.any((unit) => unit.any((e) => e.id == entry.id));

  List<List<DeckEntry>> _findPending() {
    // Every language learned, whichever is shown: where a course's path
    // has got to does not depend on the language menu.
    final languages = <String>{
      for (final entry in _learnedDecks(onlyShown: false)) entry.language.code,
    };
    return List<List<DeckEntry>>.unmodifiable(<List<DeckEntry>>[
      for (final code in languages)
        ...courseUnits(code).where((unit) => !unit.every(_isTaughtOut)).take(2),
    ]);
  }

  /// The cards a [ask] question about [card] takes its other options from
  /// (ADR-0024): its deck's other cards of the same kind, each showing a
  /// different option, or, when they show fewer than three, those of every
  /// deck of its course as well. A rules table's form, or its meaning, is
  /// chosen among its own row's alone ([formChoices], DECK-FORMAT.md, Rules
  /// decks).
  List<Card> choicePool(Card card, Ask ask) {
    final pool = _choicePool(card, ask, sameScript: _sameScriptAs(card, ask));
    if (!card.isSign || ask.choosesAmongForms) return pool;
    // A sign is chosen among sign pictures (ADR-0056): where the course has
    // three other signs to offer, nothing else is.
    final signs = <Card>[
      for (final other in pool)
        if (other.isSign) other,
    ];
    return signs.map(ask.optionOf).toSet().length >= 3 ? signs : pool;
  }

  List<Card> _choicePool(
    Card card,
    Ask ask, {
    bool Function(Card other)? sameScript,
  }) {
    final entry = deckOf(card);
    if (entry == null) return const <Card>[];
    // Never a second right answer: another card of the same meaning (#2391).
    final same = SameMeaning(card);
    if (ask.choosesAmongForms) {
      return <Card>[
        for (final c in formChoices(card, ask, entry.cards))
          if (!same.overlaps(c)) c,
      ];
    }
    final right = ask.optionOf(card);
    final cell = card.isGrammarCell;
    bool alike(Card c) =>
        c.id != card.id &&
        c is! QuestionCard &&
        !c.practiceOnly &&
        c.isGrammarCell == cell &&
        ask.optionOf(c) != right &&
        !same.overlaps(c) &&
        (sameScript?.call(c) ?? true);
    final own = entry.cards.where(alike).toList();
    if (own.map(ask.optionOf).toSet().length >= 3) return own;
    final pool = <Card>[
      ...own,
      for (final other in decksOf(entry.language.code))
        if (other.id != entry.id &&
            other.language.code == entry.language.code &&
            other.deck.native.code == entry.deck.native.code)
          ...other.cards.where(alike),
    ];
    // Too few words in the learner's script to choose among: any will do.
    return sameScript != null && pool.map(ask.optionOf).toSet().length < 3
        ? _choicePool(card, ask)
        : pool;
  }

  /// The other cards of [card]'s course whose word answers [card]'s meaning as
  /// well as its own does (#2391): cuántas for "how many".
  Iterable<Card> sameMeaningAs(Card card) sync* {
    final entry = deckOf(card);
    if (entry == null) return;
    final same = SameMeaning(card);
    for (final other in decksOf(entry.language.code)) {
      if (other.language.code != entry.language.code ||
          other.deck.native.code != entry.deck.native.code) {
        continue;
      }
      for (final c in other.cards) {
        if (c.id != card.id &&
            c is! QuestionCard &&
            !c.practiceOnly &&
            same.answeredBy(c)) {
          yield c;
        }
      }
    }
  }

  /// [card]'s minimal-pair partner (ADR-0034), as a deck of its language and
  /// native language lists it, or null.
  Card? pairOf(Card card) {
    final id = card.pair;
    return id == null ? null : cardInCourseOf(card, id);
  }

  /// The card [id], as a deck of [card]'s language and native language lists
  /// it, else as another of its course's decks does, or null where the learner
  /// has no such card in that course.
  Card? cardInCourseOf(Card card, String id) {
    final entry = deckOf(card);
    if (entry == null) return null;
    final decks = decksOf(entry.language.code);
    for (final other in decks) {
      if (other.language.code != entry.language.code ||
          other.deck.native.code != entry.deck.native.code) {
        continue;
      }
      for (final c in other.cards) {
        if (c.id == id) return c;
      }
    }
    // A unit explained in another language (ADR-0064).
    for (final other in courseDecksOf(entry.language.code, from: decks)) {
      for (final c in other.cards) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  bool _canChooseAmong(Card card, Ask ask) =>
      choicePool(card, ask).map(ask.optionOf).toSet().length >=
      (ask.choosesAmongForms ? 1 : 2);

  /// The items of the session for [request], each asked as a review asks it
  /// ([reviewAsks]): what a drill runs.
  List<SessionItem> sessionItems(DrillRequest request) =>
      _asked(_limited(buildSession(request).items, request.limit));

  /// [items], each asked as a review asks it ([reviewAsks]).
  List<SessionItem> _asked(List<SessionItem> items) => reviewAsks(
    items,
    canChoose: (item) => canChoose(
      item.card,
      item.ask == Ask.own ? Ask.chooseMeaning : item.ask,
    ),
    hearsForm: (item) => hearsForm(item.card),
    recallsFirst: (item) => recallsFirst(item.card, item.mode),
    typed: (item) => isTyped(item.card),
    siblingsOf: siblingsOf,
    canHear: (item) {
      final language = deckOf(item.card)?.language;
      return language != null && canSpeak(language);
    },
    canCloze: (item) => canCloze(item.card),
  );

  _AnswerTimes _timesIn(String? language, DateTime at) {
    final log = progress.log;
    // A replayed or replaced log is read again from its start.
    if (_timesRead > log.length ||
        (_timesRead > 0 && !identical(_timesFirst, log.first))) {
      _answerTimes.clear();
      _timesRead = 0;
    }
    if (_timesRead == 0 && log.isNotEmpty) _timesFirst = log.first;
    for (var i = _timesRead; i < log.length; i++) {
      final e = log[i];
      // Placement's credit took the learner no time, so it says nothing of
      // their pace.
      if (e.isView || e.hasCreditShape) continue;
      // Whole milliseconds, as the log is stored: the day must not lose a
      // minute when it is read again after a restart (#2404).
      final time = Duration(
        milliseconds: StudyHours.capped(e.elapsed).inMilliseconds,
      );
      final day = dateOnly(e.at);
      for (final key in <String?>{Abilities.languageOf(e.cardId), null}) {
        final tally = _answerTimes.putIfAbsent(key, _AnswerTimes.new);
        tally.seconds.add(time.inMilliseconds / 1000);
        tally.byDay[day] = (tally.byDay[day] ?? Duration.zero) + time;
      }
    }
    _timesRead = log.length;
    final tally = _answerTimes.putIfAbsent(language, _AnswerTimes.new);
    tally.day = at;
    return tally;
  }

  /// Seconds a card takes this learner in [language] (every language when
  /// null): their own median once they have answered 20 cards, else 17.5.
  double secondsPerCardIn(String? language) =>
      _timesIn(language, now()).secondsPerCard;

  /// The time spent on [language] today, or on the day of [on]: answers,
  /// teach cards and the session's clock.
  Duration dailySpent(String language, {DateTime? on}) {
    final at = on ?? now();
    return _timesIn(language, at).spent +
        settings.teachTimeOn(at, language: language) +
        settings.clockTimeOn(at, language: language);
  }

  /// How many reviews are due in [entries] together, decks of one language,
  /// every skill on: the words of them the day would ask, so that the Decks
  /// tab counts what Today does, a placed word by its course's choice
  /// (#2412). Nothing is due where no card of them has been drilled, so a
  /// deck or a unit never started builds no session at all; the path asks
  /// this for every unit of a course.
  int dueInDecks(List<DeckEntry> entries) {
    if (!entries.any((entry) => entry.cards.any(isTaught))) return 0;
    final language = entries.first.language.code;
    // Kept with the clock, as the day's queue is: what is due changes with no
    // answer given.
    final due = keptFor<Set<String>>(language, 'dueToday', () {
      final request = DrillRequest.today(language: language);
      return <String>{
        for (final item in buildSession(request).due) item.card.id,
      };
    });
    return <String>{
      for (final entry in entries)
        for (final card in entry.cards)
          if (due.contains(card.id)) card.id,
    }.length;
  }

  /// A deck's due reviews and cards learned, in every skill the learner has
  /// on.
  DeckCounts countsFor(DeckEntry deck) {
    return (
      due: dueInDecks(<DeckEntry>[deck]),
      learned: progress.learnedIn(deck.cards.map((card) => card.id)),
    );
  }

  /// Records [grade] for [item] the moment the answer is given, and returns
  /// the review. Minimal pairs have no mode and are not recorded. With
  /// "Adjust automatically" on, the review's skill is then refitted in the
  /// background if it has grown enough ([FsrsTuner.afterReview]).
  ///
  /// [script] is the script the learner learns that the card was shown, or
  /// the answer typed, in, null for transliteration, and [asked] how it was
  /// asked: what the script skills are worked out from (#653).
  ///
  /// A grade 5 with no [elapsed] time and no [answerGiven] has the shape of
  /// placement credit (`ReviewEvent.hasCreditShape`); this never writes it
  /// for a real answer (see below), and `creditPlacement` alone writes it.
  ///
  /// An [attempt] is an answer about an item not learned by it, given [at]:
  /// logged, and skipped by the scheduler (`ReviewEvent.attempt`).
  ReviewEvent record(
    SessionItem item,
    int grade, {
    Duration elapsed = Duration.zero,
    String? answerGiven,
    String? script,
    Ask? asked,
    bool attempt = false,
    DateTime? at,
  }) {
    _recordingLanguage = deckById(item.card.deckId)?.language.code;
    // A real answer is never written in the shape of placement credit
    // (grade 5, no time, no answer): see [realElapsed].
    elapsed = realElapsed(
      grade: grade,
      elapsed: elapsed,
      answerGiven: answerGiven,
      asked: asked,
    );
    final ReviewEvent event;
    try {
      event = progress.record(
        deckId: item.card.deckId,
        cardId: item.card.id,
        mode: item.mode,
        grade: grade,
        now: at ?? _batchAt ?? now(),
        elapsed: elapsed,
        answerGiven: answerGiven,
        script: script,
        asked: asked,
        attempt: attempt,
      );
    } finally {
      _recordingLanguage = null;
    }
    if (settings.autoAdjust) tuner.afterReview(event);
    return event;
  }

  /// Records [answers] together, as one moment: every review is written with
  /// the same time, in order, so that the two answers that made an item
  /// learned give it one first schedule (the learn rule).
  List<ReviewEvent> recordAll(List<AnswerRecord> answers) {
    _batchAt = now();
    try {
      // One review for each (card, mode) pair: where two answers of an attempt
      // fall in one pair, the later is the one written.
      final last = <(String, DrillMode), AnswerRecord>{
        for (final a in answers) (a.item.card.id, a.item.mode): a,
      };
      return <ReviewEvent>[
        for (final a in last.values)
          record(
            a.item,
            a.grade,
            elapsed: a.elapsed,
            answerGiven: a.answerGiven,
            script: a.script,
            asked: a.asked,
          ),
      ];
    } finally {
      _batchAt = null;
    }
  }
}

/// One answer to record: [AppStateSessions.recordAll].
typedef AnswerRecord = ({
  SessionItem item,
  int grade,
  Duration elapsed,
  String? answerGiven,
  String? script,
  Ask? asked,
});

/// A fact that names a card, and its text in the learner's languages (#546).
typedef CardFact = ({Fact fact, List<({String code, String text})> texts});

/// A language's fact for today, and its text in the learner's languages.
typedef TodayFact = ({
  LanguageInfo language,
  Fact fact,
  List<({String code, String text})> texts,
});

/// The time answers took in one language, as [AppState] caches it.
class _AnswerTimes {
  /// What each answer took, in seconds, each capped as hours spent caps it.
  final List<double> seconds = <double>[];

  /// The time answers took, by day.
  final Map<DateTime, Duration> byDay = <DateTime, Duration>{};

  /// The day [spent] asks about.
  DateTime day = DateTime.fromMillisecondsSinceEpoch(0);

  /// The time answers took on [day].
  Duration get spent => byDay[dateOnly(day)] ?? Duration.zero;

  double _perCard = DailyBudget.defaultSecondsPerCard;
  int _perCardAt = -1;

  /// The median answer time. Approximation: the median of a long log moves
  /// little with one answer, so it is worked out again only every 25
  /// answers once the learner has the 20 that count.
  double get secondsPerCard {
    if (_perCardAt < 0 ||
        seconds.length < DailyBudget.ownTimeAnswers + 25 ||
        seconds.length - _perCardAt >= 25) {
      _perCard = DailyBudget.secondsPerCard(seconds);
      _perCardAt = seconds.length;
    }
    return _perCard;
  }
}

/// One language's, or every language's, queues built for [AppState]
/// requests, with what they were built from.
class _SessionCache {
  _Stamp? stamp;
  final Map<Object, SessionQueue> queues = <Object, SessionQueue>{};
}
