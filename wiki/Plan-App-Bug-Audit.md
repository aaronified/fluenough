# Plan: app bug audit

Source of truth: this wiki page.

Owner's order (2026-12-01): a whole-app bug audit and an elaborate fix plan. The audit fixes nothing: it reads the code on `main` (`72e2f0b4b`) and the decks on `decks-live`, and writes these pages. This page is the master plan; it is filled in as the stages finish.

## Stage status

A resumed run continues at the first stage marked "not done".

| Stage | Area | Page | Status |
|---|---|---|---|
| 1 | Core logic (`lib/core`) | [Audit-App-Core](Audit-App-Core) | done |
| 2 | App layer (`lib/app`) | [Audit-App-App-Layer](Audit-App-App-Layer) | done |
| 3 | UI (`lib/features`, `lib/ui`) | [Audit-App-UI](Audit-App-UI) | done (code read and scans; nothing drawn) |
| 4 | Tools and CI (`tools/`, `.github/`) | [Audit-App-Tools-CI](Audit-App-Tools-CI) | done (sampled) |
| 5 | Deck content integrity (sample) | [Audit-App-Decks](Audit-App-Decks) | done (structural sample of 28 languages) |
| 6 | Cross-cutting (security, performance, data loss, crashes) | [Audit-App-Cross-Cutting](Audit-App-Cross-Cutting) | not done |
| 7 | This master plan completed (table, work packages, release plan, questions) | this page | not done |

Finding ids are `APP-CORE-nnn`, `APP-LAYER-nnn`, `APP-UI-nnn`, `APP-TOOLS-nnn`, `APP-DECK-nnn` and `APP-CROSS-nnn`. Ids named in a page before their stage is done (for example APP-LAYER-006, APP-TOOLS-003, APP-TOOLS-007 and APP-DECK-006 in the core page) are reserved for the finding described there.

The findings table, the work packages, the CI and release plans, the risks and the owner's questions are written in stage 7.
