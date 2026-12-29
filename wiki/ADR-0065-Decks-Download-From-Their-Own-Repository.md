# ADR-0065: Decks download from their own repository

Source of truth: this wiki page.

- **Status:** Accepted (owner, 2026-12-27: "yes, use aaronified/fluenough-decks"; the plan approved 2026-12-29: "start. ask"). Cut over on 2026-12-29, release 0.21.0.
- **Date:** 2026-12-29
- **Amends:** [ADR-0037](ADR-0037-Decks-Download-From-Main): replaces the address decks download from, `main` of this repository and then `decks-live` ([Plan-Decks-Branch](Plan-Decks-Branch)). The index, the hashes and the daily check are unchanged.

## Context

Decks had been on the branch `decks-live` of the app's repository since 2026-11-06. Licences then became a reason to part them: the owner left non-commercial content out for now and asked for a place where it could come back as whole NC languages (2026-11-21: "Ok. Leave out nc for now. We will move decks-live to a separate public repo, fluenough decks, soon. The NC decks will be there as complete NC decks. Like this language is SA, this is NC."). NC courses are not part of the move ([Later: NC courses](Plan-Decks-Repo-Split#later-nc-courses)).

Released apps have the address built in and read no other, so whatever they read has to stay where it is.

## Decision

- **The address.** The app downloads decks and dictionaries from `https://raw.githubusercontent.com/aaronified/fluenough-decks/main/`. Folder names and file paths do not change.
- **Changes are made there.** Deck and dictionary pull requests target its `main`, and its workflows write the indexes and the review queue. Review bot pull requests open there; their issues stay in this repository.
- **The tools stay here.** The validator, the index tools and the bots are not copied: deck CI checks out this repository and puts the decks into it (`.github/actions/compose-decks`), and a person or agent lays the tools over a decks checkout with `tools/lay_tools.py`.
- **`decks-live` is a mirror.** An hourly workflow copies the decks to it until 2027-03-31 (`.github/workflows/decks-mirror.yml`), for releases 0.9.0 to 0.20.0. Then it is frozen with a notice ([After the freeze](Plan-Decks-Repo-Split#after-the-freeze-on-a-released-app)). It is never deleted.
- **`main`'s `decks/` stays frozen** here, for releases 0.4.0 to 0.8.6.
- **The new name is permanent.** The new repository is never renamed, deleted or made private.

## Consequences

- A phone that updates downloads nothing again: no address is stored on it and files are compared by SHA-256.
- Releases 0.9.0 to 0.20.0 get no new decks once the mirror stops, and nothing in them says why beyond the notice the freeze leaves.
- Deck work needs both repositories: the decks to write, this one for the tools and the wiki.
- `validate_decks.py --next-id` is right only in a decks checkout with the tools laid over it. In a code checkout it reads the frozen `decks/` and hands out ids already used, and CI does not catch the reuse of a deleted card's id.
- Every code pull request's live downloads test, and the web app, now depend on the other repository answering.
- A change to a tool or to the composite action on `main` here changes deck CI at once.

## Alternatives considered

- **Stay on `decks-live`.** A second repository had been rejected as more to run for one owner ([Plan-Decks-Branch](Plan-Decks-Branch), option B); the licence question outweighs that.
- **A git submodule, or the tools as a package.** Every validator change would need a pin bump, or there would be more to run.
- **A field in the index that names a new address.** Released apps ignore it, new apps do not read the old address, and it would let a downloaded file redirect the app.

See also: [Plan-Decks-Repo-Split](Plan-Decks-Repo-Split) · [ADR-Index](ADR-Index) · [Home](Home)
