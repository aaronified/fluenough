part of 'app_state.dart';

/// Lessons, the sounds course, the script guides and number practice.
extension AppStateLessons on AppState {
  /// The ability layer (ADR-0034), rebuilt when the log grows.
  Abilities get abilities {
    final log = progress.log;
    final skills = progress.skills;
    if (_abilities == null ||
        _abilitiesAt != log.length ||
        _abilitiesSkills != skills) {
      _abilities = Abilities.replay(
        <({String cardId, String deckId, DrillMode mode, int grade})>[
          for (final e in log.answered)
            (cardId: e.cardId, deckId: e.deckId, mode: e.mode, grade: e.grade),
        ],
        skills: skills,
      );
      _abilitiesAt = log.length;
      _abilitiesSkills = skills;
    }
    return _abilities!;
  }

  /// Whether hearing [card] asks for what was heard rather than what it
  /// means: a letter or a digit (`pos`), a card marked `hears: form`
  /// ([Card.hearsForm]), which is script practice (ADR-0034); a generated
  /// number is marked so.
  bool hearsForm(Card card) => card.hearsForm;

  /// At most [limit] of [items], one per word, picked at random: a quick
  /// revision (ADR-0029). All of them, in order, when [limit] is null.
  List<SessionItem> _limited(List<SessionItem> items, int? limit) {
    if (limit == null) return items;
    final shuffled = List<SessionItem>.of(items)..shuffle(random);
    final words = <String>{};
    return <SessionItem>[
      for (final item in shuffled)
        if (words.length < limit && words.add(item.card.id)) item,
    ];
  }

  /// How many words a revision of [skills] can pick from, or of every skill
  /// switched on when null.
  ///
  /// With [script], the script decks' share of it (Today's tiles).
  ///
  /// With [drillableOnly], only the words it can drill now
  /// ([DrillRequest.drillableOnly]).
  int revisableIn(
    Set<Skill>? skills, {
    ScriptScope script = ScriptScope.any,
    bool drillableOnly = false,
  }) => <String>{
    for (final item in buildSession(
      DrillRequest(
        revise: true,
        skills: skills,
        script: script,
        drillableOnly: drillableOnly,
      ),
    ).items)
      item.card.id,
  }.length;

  /// The learn attempt of [card] as a lesson would lay it out, or null where
  /// it cannot be learned yet.
  LearnAttempt? _learnAttemptOf(Card card) => lessonAttempt(
    card,
    modesOf: drillableModesNow(),
    canChoose: _canChooseInLesson,
    straightToQuestion: (card) => card.rule != null,
    typed: isTyped,
    siblingsOf: siblingsOf,
  );

  /// Whether [card] can be learned: two different questions can be asked of
  /// it now (the learn rule). A card that cannot stays viewable, is never
  /// taught, and never holds a unit back or fills a lesson (owner, 2026-11-16).
  /// A reading question is an exam item and is not learned.
  bool canLearn(Card card) {
    if (card is QuestionCard) return true;
    return derived<bool>(('canLearn', card.id, _catalog), () {
      learnChecks++;
      return _learnAttemptOf(card) != null;
    });
  }

  /// The cards a walkthrough of [decks] covers (#694): every card of every
  /// deck, in the order the decks come and each deck's own, a card once,
  /// whatever is taught (owner, 2026-10-31: taught status is information
  /// only). With [tags], only the cards carrying one of them. A reading
  /// deck has none: its passages' questions are not walked.
  List<({Card card, DeckEntry entry})> walkCards(
    Iterable<DeckEntry> decks, {
    Set<String> tags = const <String>{},
  }) {
    final seen = <String>{};
    return <({Card card, DeckEntry entry})>[
      for (final entry in decks)
        if (entry.deck.kind != DeckKind.reading)
          for (final card in entry.cards)
            if (card is! QuestionCard &&
                (tags.isEmpty || card.tags.any(tags.contains)) &&
                seen.add(card.id))
              (card: card, entry: entry),
    ];
  }

  /// How many of [cards] a walkthrough would teach: not taught yet and with
  /// a mode to drill. Zero is when the control reads Relearn.
  int newToWalk(Iterable<Card> cards) => cards
      .where((card) => !isTaught(card) && drillableModes(card).isNotEmpty)
      .length;

  /// The modes [card] can be drilled in now: those it takes, switched on
  /// and not paused, by ear only with a voice and sound on and by mouth
  /// only with a recogniser, each on for its language, and none set aside.
  Set<DrillMode> drillableModes(Card card) => drillableModesNow()(card);

  /// [drillableModes] for many cards: the skills switched on and the
  /// leeches set aside read once, not once a card.
  Set<DrillMode> Function(Card card) drillableModesNow() {
    final modes = _modes(ignorePauses: false);
    final leeches = progress.leechEffects;
    return (card) => _drillableModes(card, modes, leeches);
  }

  Set<DrillMode> _drillableModes(
    Card card,
    Set<DrillMode> modes,
    LeechEffects leeches,
  ) {
    final entry = deckOf(card);
    if (entry == null) return const <DrillMode>{};
    final language = entry.language;
    final rules = lessonRulesOf(language.code);
    final letters = letterScriptOf(entry);
    // A letter deck the course leaves out is still studied from its page.
    final studying = letters != null && leavesOut(entry);
    return <DrillMode>{
      for (final mode in card.modesIn(
        ttsAvailable:
            _countsAsSpoken(language) &&
            !settings.isOffFor(Skill.listening, language.code),
        speechAvailable:
            _countsAsHeard(language) &&
            !settings.isOffFor(Skill.speaking, language.code),
        siblings: siblingsOf(card),
      ))
        if (modes.contains(mode) &&
            !leeches.isSetAside((cardId: card.id, mode: mode)) &&
            rules.allows(mode, letters: letters, studying: studying))
          mode,
    };
  }

  /// Two reviews of cards of [language] already learned, other than
  /// [picked], to ask between the questions of a lesson's last new words.
  List<SessionItem> _reviewFillers(String language, List<Card> picked) {
    final ids = <String>{for (final card in picked) card.id};
    return <SessionItem>[
      for (final item in sessionItems(
        DrillRequest(revise: true, language: language),
      ))
        if (item.group.isEmpty && !ids.contains(item.card.id)) item,
    ].take(learnGap).toList();
  }

  /// The decks of the IPA course on the phone, rude cards and all as the
  /// files hold them. Read one language at a time, the `ipa` unit's: a
  /// dependency language, read when "The sounds of this word" opens
  /// ([ensureIpaReady]), and empty until then.
  List<DeckEntry> _ipaDecks() {
    if (_perLanguage) return allDecksOf(ipaLanguageCode);
    return <DeckEntry>[
      for (final entry in _catalog.decks)
        if (entry.language.isIpa) entry,
    ];
  }

  /// The items of the sounds session [request] asks for: each card taught,
  /// checked and practised as a lesson does (ADR-0024), in the course's
  /// order, every one of them, whatever it has been taught before.
  List<SessionItem> soundsItems(DrillRequest request) {
    final ids = request.cardIds ?? const <String>{};
    final byId = <String, Card>{};
    final ipaDecks = _perLanguage
        ? decksOf(ipaLanguageCode)
        : <DeckEntry>[
            for (final entry in decks)
              if (entry.language.isIpa) entry,
          ];
    final course = <String>{
      for (final e in courseDecksOf(ipaLanguageCode, from: ipaDecks)) e.id,
    };
    for (final entry in ipaDecks) {
      for (final card in entry.cards) {
        if (!ids.contains(card.id)) continue;
        // One card, as the course teaches it where it does.
        if (!byId.containsKey(card.id) || course.contains(entry.id)) {
          byId[card.id] = card;
        }
      }
    }
    final modesOf = drillableModesNow();
    return lessonPlan(
      <Card>[for (final id in ids) ?byId[id]],
      modesOf: modesOf,
      canChoose: canChoose,
      typed: isTyped,
      // A sound already learned is practised, its answers recorded as they
      // come; one not learned yet follows the learn rule.
      tracked: (card) => !isTaught(card),
    );
  }

  /// The sets of the courses [picked] is taught in.
  List<ResolvedSet> _lessonSets(List<Card> picked) {
    final courses = <(String, String)>{
      for (final card in picked)
        if (deckOf(card) case final entry?)
          (
            entry.language.code,
            borrowedFrom(entry) == null
                ? entry.deck.native.code
                : courseNative(entry.language.code)!,
          ),
    };
    return <ResolvedSet>[
      for (final (language, native) in courses) ...courseSets(language, native),
    ];
  }

  /// Whether [language]'s course has decks that need its alphabet, so that
  /// it can be learned without them.
  bool hasAlphabet(String language) =>
      summaryOf(language)?.hasAlphabet ?? false;

  /// Cards in [deck] not taught yet, that some skill the learner has on can
  /// drill (ADR-0024). None left means the deck is finished: its badge says
  /// Done when nothing is due, and it can be revised. A taught word's other
  /// skills come with its reviews.
  int notStudiedIn(DeckEntry deck) => keptFor<int>(deck.language.code, (
    'notStudiedIn',
    deck.id,
  ), () => _notStudied(deck).toSet().length);

  /// The ids of the cards [notStudiedIn] counts, each worked out only as it
  /// is asked for. [canLearn] lays out a card's learn attempt, which looks
  /// through its deck for options: asked of every cell of a rules table of
  /// thousands, that grows with the square of its size. So [isFinished], which
  /// the path asks of every deck of a course, and [hasNotStudied] stop at the
  /// first.
  Iterable<String> _notStudied(DeckEntry deck) {
    final queue = buildSession(
      DrillRequest.untaught(deck.id),
      ignorePauses: true,
    );
    return queue.fresh
        .where((item) => !isTaught(item.card) && canLearn(item.card))
        .map((item) => item.card.id);
  }

  /// Whether [notStudiedIn] counts any card of [deck], without working out
  /// the rest: what a deck's badge asks.
  bool hasNotStudied(DeckEntry deck) => keptFor<bool>(deck.language.code, (
    'hasNotStudied',
    deck.id,
  ), () => _notStudied(deck).isNotEmpty);

  /// [notStudiedIn] without the cards a lesson may not teach yet: a closed
  /// sentence, a cell of a word not known yet (ADR-0046). The path moves on
  /// from a unit when this is none, so that sentences waiting for their
  /// words do not hold the unit back.
  int notStudiedOpenIn(DeckEntry deck) {
    final gate = unlocksFor(deck.language.code);
    return <String>{
      for (final item in buildSession(
        DrillRequest.untaught(deck.id),
        ignorePauses: true,
      ).fresh)
        if (!isTaught(item.card) &&
            gate.isOpen(item.card) &&
            canLearn(item.card))
          item.card.id,
    }.length;
  }

  /// How numbers are spelled in [language], or null for a language with no
  /// number rules (#54).
  NumberRules? numberRulesFor(LanguageInfo language) =>
      _filesOf(language.code).numberRules[language.code];

  /// Whether [language] has number rules, which a button that offers number
  /// practice reads: read one language at a time, from the directory, so that
  /// the button is drawn without the unit.
  bool hasNumberRules(String language) => _perLanguage
      ? summaryOf(language)?.hasNumbers ?? false
      : _catalog.numberRules.containsKey(language);

  /// The script guide for a deck in [language] (#30, ADR-0016): the guide
  /// for the deck's own script ([LanguageInfo.script]), else the language's
  /// default guide, or null if it has neither, worded in the language that
  /// explains the course.
  ScriptGuide? scriptGuideFor(LanguageInfo language) => _filesOf(language.code)
      .scriptGuideFor(
        language.code,
        language.script,
        native: courseNative(language.code),
      );

  /// [language]'s sound contrasts (#89, ADR-0015), or null if it has no
  /// sounds file, worded in the language that explains the course.
  SoundContrasts? soundsFor(LanguageInfo language) =>
      _filesOf(language.code)
          .soundsFor(language.code, native: courseNative(language.code));

  /// How [language] is romanised (#47), or null if it has no romanisation
  /// file.
  Romanisation? romanisationFor(LanguageInfo language) =>
      _filesOf(language.code).romanisations[language.code];

  /// A card in [language] whose target is [text], as the grader compares
  /// them, for saying what a word heard instead means. Null if no deck has
  /// one.
  Card? cardSaying(LanguageInfo language, String text) {
    final wanted = normaliseForContrast(text);
    if (wanted.isEmpty) return null;
    for (final entry in decksOf(language.code)) {
      if (entry.language.code != language.code) continue;
      for (final card in entry.cards) {
        if (normaliseForContrast(card.target) == wanted) return card;
      }
    }
    return null;
  }

  /// Generated numbers to practise in [deck]'s language, in the skills the
  /// learner has on, by ear only with a voice and sound on. Never recorded
  /// (ADR-0011).
  List<SessionItem> numberPracticeFor(DeckEntry deck, {Random? random}) {
    final rules = numberRulesFor(deck.language);
    if (rules == null) return const <SessionItem>[];
    return numberPractice(
      rules,
      deckId: deck.id,
      modes: <DrillMode>{
        for (final mode in sessionModes)
          if (mode != DrillMode.listening || canSpeak(deck.language)) mode,
      },
      random: random ?? Random(),
    );
  }
}
