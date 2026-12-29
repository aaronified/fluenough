#!/usr/bin/env python3
"""Turn report mails from the app into GitHub issues (#160, ADR-0021).

Run every 15 minutes by `.github/workflows/feedback-mail.yml`, when GitHub
keeps to its schedule (it may delay scheduled runs by hours; the owner can
run the workflow by hand). Filing needs only the standard library.

It reads the Fluenough Gmail over IMAP with an app password and takes only
mails whose subject starts with `[Fluenough]`, as the app writes it. Any
other mail stays in the inbox, untouched. For each report mail not filed
before, it opens one issue and gives the mail the Gmail label
`fluenough-filed`, so that it is never filed twice. It reads mails without
marking them read.

Bug reports and feedback become issues. Support mails stay private: a mail
is skipped, and left in the inbox untouched, when its subject says
`[Fluenough] Support: …` or its body's `Kind:` line says `Support`, so
that a reporter who edits one of the two still is not made public. Both
are read loosely, failing closed: in any case, with or without the colon,
and with the CRLF line ends that mail arrives with. Mails from older
versions of the app, `Feature: …` and `Suggestion: …`, are filed as
feedback.

The issue is text only: the subject, as `Bug: …`, and the mail's text. A
screenshot or the app log stays in the mail, and the issue says one came.
The issue is public, so [scrub] cleans the text and the subject first: the
signature is cut (from a line of `-- `, and trailing `Sent from my …` and
`Get Outlook for …` lines), and every mail address in them, bare or as
`Name <address>`, also in an `On … wrote:` line, becomes `[address
removed]`. The app's own `Kind:`, `Screen:` and `Showing:` lines are left as
they are. The sender's address, from the `From` header, is never read into
the issue. `@mentions` are broken, so that an issue notifies no one.

Review mails (docs/plans/deck-browser.md, "Review in the app, by mail")
carry one JSON file per deck reviewed, each with the rater code, the
language, the deck id, the app version and when it was made. One issue is
opened per mail, saying only who sent something: the rater code and the
languages, read from the files, since the reviewer may have edited the
subject. No deck, no count, no suggestion text: the owner reads the mail.
When the subject is missing or disagrees with the files, the issue goes by
the files and is marked "subject changed"; when the files carry different
codes, or none, or a code whose check symbol fails, it is marked "check
the files".

The sender check (deck-browser.md, "The sender check lives in the Fluenough
Gmail"): a code is public, so the first review mail with a code ties it to
the address it came from. The tool keeps one private record per rater code
in the Gmail label `fluenough/raters`, which it creates: a mail it puts
there itself with IMAP APPEND (nothing is sent), its subject the code, its
body the address. Addresses are compared with case ignored, and for
gmail.com and googlemail.com with the dots of the local part and anything
from `+` ignored. A later review from another address is filed marked
"sender does not match", for the owner to decide; the issue still names
only the code and the languages. The records are read afresh on every run,
so a record the owner deletes in Gmail is tied again by the code's next
mail, and one the owner adds or replaces is what counts from then on: a
sender matching any record of its code passes. A record's address is
read from the first line of its body, bare or as `Name <address>`; a
record whose subject is not a code or whose first line is not one address
is passed over, and the log counts those. When the label cannot be read
or a record cannot be written, or the mail has no single sender, the mail
is filed marked "sender not checked", never dropped. When the connection
drops while a record is written, the run stops before filing that mail,
which stays in the inbox for the next run: filing it unchecked would leave
it unlabelled, and filed again on the next run. No address and no
record's body is ever printed: the job's log is public, so it says counts only.

Signed reviewer keys (ADR-0058, W7; `tools/reviewer_binding.py`): a keyed
reviewer's review files carry the key as `reviewer_key`, a secret proof.
Once the sender check has passed, the first mail with a good key binds the
key id to its rater code, in a private record in the Gmail label
`fluenough/keys` (never in an issue, a PR or a deck: a public tier would
make Verified codes easy to pick out). A mail with a key that is forged,
revoked (`assets/reviewer/denylist.txt`), bound to another code, or used too
often is marked "held for the owner" and never proposed; the issue says only
that, never why. The key is taken out of the files whatever comes of it and
is never logged. While no real public key is committed
(`assets/reviewer/public_keys.json`), keys are ignored.

A review's issue also counts the changes it suggests, those to base words
by kind (added, changed, removed; #476), and the proposals it accepts and
rejects, and names each rejected proposal by id and card,
marked "proposal rejected": a rejection only flags the change to the owner
(ADR-0038).

The answers to the daily questions (#519) travel in the review mail itself
(owner, 2026-10-30: "Send all pending review in that same mail"): one
`fluenough-questions` file per language beside the `fluenough-review` files,
under the same subject, `[Fluenough review] CODE (langs)`; the files carry the
code and language, so the subject may be changed. The issue then also counts
the answers. A mail of only questions files, under the earlier subject
`[Fluenough questions]` or the review one, is filed the same way: the rater
code and the languages, from the files, and counts of answers (never a card
or a word), with the same marks. The bot tallies the answers in
`review-answers/`: two agreeing Yes settle a data point, and the first No
opens a pull request that the next answer merges or closes; the mail then
gets the label `fluenough-answered`.

The review bot (`tools/review_bot.py`, ADR-0038) runs after the filing,
once its GitHub App is set up: each filed review mail whose sender passed
becomes a PR of proposals, and the mail gets the Gmail label
`fluenough-proposed` once that PR is merged or closed; then the proposals
agreed on `main` are applied. A mail with no single good code, or from
another sender, is labelled and left to the owner. The bot needs PyYAML;
filing does not.

The issue of a review or questions mail ends with a hidden line naming the
mail's key (`<!-- fluenough-mail: KEY -->`, the key the bot's branches
carry). After the proposals, `tools/close_review_issues.py` closes each such
issue, as completed, once all of its mail's PRs are merged or closed (owner,
2026-11-26); a mail left to the owner is never closed.

Environment:
    FEEDBACK_GMAIL_ADDRESS, FEEDBACK_GMAIL_APP_PASSWORD  the inbox. Without
        them it does nothing and says so: the inbox is not set up yet.
    GITHUB_TOKEN, GITHUB_REPOSITORY  where issues go.
    DECKS_REPOSITORY, DECKS_BRANCH  where the decks are, and so where the
        bot's PRs are written and read; see tools/review_bot.py. Unset,
        `decks-live` of GITHUB_REPOSITORY. Issues never move with them.
    FLUENOUGH_BOT_TOKEN, REVIEW_AGREEMENTS_NEEDED  the review bot's; see
        tools/review_bot.py. Without the token there is no bot, and the
        log says so.
"""

from __future__ import annotations

import email
import email.header
import email.message
import email.policy
import email.utils
import hashlib
import imaplib
import json
import os
import re
import sys
import urllib.error
import urllib.request
from typing import Callable

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from rater_codes import CROCKFORD, check_symbol, rater_code  # noqa: E402,F401
import close_review_issues  # noqa: E402
import reviewer_binding  # noqa: E402
import reviewer_keys  # noqa: E402
import review_quorum  # noqa: E402

PREFIX = "[Fluenough]"
FILED = "fluenough-filed"
FROM_APP = "from-app"
# Each kind's label. Feature and Suggestion are older versions' kinds, which
# feedback has taken in.
KINDS = {
    "Bug": "bug",
    "Feedback": "feedback",
    "Content": "content",
    "Feature": "feedback",
    "Suggestion": "feedback",
}
# Never filed: support mails stay private in the inbox. Matched as the start
# of a kind's first word, in any case, so that `support`, `SUPPORT` and
# `Support -` are private too.
PRIVATE = "support"
# Mail comes with CRLF line ends, which [text_of] makes LF; the `\r` here
# is for text that did not come through it.
KIND_LINE = re.compile(r"^Kind:[ \t]*(\S+)[ \t\r]*$", re.M | re.I)
MAX_BODY = 60_000
SCREENSHOT_NOTE = ("_A screenshot came with this report. It is in the "
                   "Fluenough inbox, not here._")
LOG_NOTE = ("_The app log came with this report. It is in the Fluenough "
            "inbox, not here._")
FOOTER = "<sub>Sent from the app by mail (#160).</sub>"

# Review mails (deck-browser.md): the subject the app writes, and what a
# review file says it is.
REVIEW_PREFIX = "[Fluenough review]"
REVIEW_FORMAT = "fluenough-review"
REVIEW = "review"
SUBJECT_CHANGED = "subject changed"
CHECK_FILES = "check the files"
REVIEW_SUBJECT = re.compile(
    r"^\[Fluenough review\]\s*([^\s(]+)?\s*(?:\(([^)]*)\))?", re.I)
LANGUAGE = re.compile(r"^[a-z]{2,3}$")
# The sender check: the Gmail label holding one record per rater code, and
# the marks of a review whose sender differs or could not be compared.
RATERS = "fluenough/raters"
SENDER_DIFFERS = "sender does not match"
SENDER_UNCHECKED = "sender not checked"
# A review whose reviewer key (ADR-0058, W7) or its binding needs the owner:
# the mark says only that. Why is never public: a public reason would show
# which rater codes carry a key.
HELD = "held for the owner"
# Gmail ignores dots in an address's local part and anything from `+`.
GMAIL = ("gmail.com", "googlemail.com")
# The review bot (ADR-0038): the label a review mail gets once its
# proposals are in the decks, or once it is left to the owner, and the mark
# of a review that rejects a proposal.
PROPOSED = "fluenough-proposed"
REJECTED = "proposal rejected"
# Daily-question mails (#519): the subject the app writes, what the files say
# they are, the issue's label, and the label a mail gets once the bot has
# counted its answers.
QUESTIONS_PREFIX = "[Fluenough questions]"
QUESTIONS_FORMAT = "fluenough-questions"
QUESTIONS = "questions"
ANSWERED = "fluenough-answered"
QUESTIONS_SUBJECT = re.compile(
    r"^\[Fluenough questions\]\s*([^\s(]+)?\s*(?:\(([^)]*)\))?", re.I)
# The Gmail searches that find report mails, one term each and unioned by
# [find_mail]: the subject the app writes, or the review or questions files'
# names, in case the subject was deleted. Plain terms, not a `{a b c}` group,
# so that one search Gmail reads oddly cannot hide every mail.
SEARCH_TERMS = ("subject:Fluenough", "filename:fluenough-review",
                "filename:fluenough-questions")
# Where a report mail may be besides the inbox, for the log's counts only.
OUTSIDE_INBOX = (("All Mail", "[Gmail]/All Mail",
                  "-in:inbox -in:spam -in:trash -in:sent -in:drafts"),
                 ("Spam", "[Gmail]/Spam", ""))
SETUP_PAGE = "wiki/Review-Bot-Setup.md"
REVIEW_FOOTER = ("<sub>Opened by the mail workflow. The reviews stay "
                 "in the mail: no suggestion text, no mail address.</sub>")


def quiet(text: str) -> str:
    """[text] with every @mention broken, so that it notifies no one."""
    return re.sub(r"@(?=[A-Za-z0-9])", "@​", text)


# What [scrub] takes out. A signature starts at a line of `--` (with or
# without the trailing space); a mail app's advert line is cut from the end.
SIGNATURE_LINE = re.compile(r"^--[ \t]*$")
ADVERT_LINE = re.compile(
    r"^\s*(?:sent (?:from|via|with) |get outlook for |get \[?outlook)", re.I)
ADDRESS = re.compile(
    r"<?[^\s<>@\"(),;:\[\]\\]+@[\w\-]+(?:\.[\w\-]+)+>?", re.UNICODE)
ADDRESS_REMOVED = "[address removed]"


def scrub(text: str) -> str:
    """[text] fit for a public issue: the signature cut, and every mail
    address replaced by `[address removed]`. The app's own `Kind:`,
    `Screen:` and `Showing:` lines are kept, but their addresses go too."""
    lines = text.replace("\r\n", "\n").replace("\r", "\n").split("\n")
    for index, line in enumerate(lines):
        if SIGNATURE_LINE.match(line):
            lines = lines[:index]
            break
    while lines and (not lines[-1].strip() or ADVERT_LINE.match(lines[-1])):
        lines.pop()
    # A reviewer key is a secret (ADR-0058, W7): one that strays into a text
    # that will be public is cut out like an address.
    return reviewer_keys.strip_keys("\n".join(
        ADDRESS.sub(ADDRESS_REMOVED, line) for line in lines).strip())


def subject_of(message: email.message.Message) -> str:
    raw = message.get("Subject", "")
    return str(email.header.make_header(email.header.decode_header(raw))).strip()


def text_of(message: email.message.Message) -> str:
    """The mail's first plain-text part that is not an attachment, with
    LF line ends: mail, over SMTP and IMAP, has CRLF."""
    for part in message.walk():
        if (part.get_content_type() == "text/plain"
                and part.get_content_disposition() != "attachment"):
            payload = part.get_payload(decode=True) or b""
            charset = part.get_content_charset() or "utf-8"
            text = payload.decode(charset, errors="replace")
            return text.replace("\r\n", "\n").replace("\r", "\n").strip()
    return ""


def has_image(message: email.message.Message) -> bool:
    return any(part.get_content_maintype() == "image" for part in message.walk())


def has_log(message: email.message.Message) -> bool:
    """Whether a text file came attached, as the app log does."""
    return any(
        part.get_content_maintype() == "text"
        and part.get_content_disposition() == "attachment"
        for part in message.walk()
    )


def is_support(word: str) -> bool:
    """Whether [word], a kind, says support, loosely: a near miss is
    private, not public."""
    return word.strip().casefold().startswith(PRIVATE)


def is_private(rest: str, text: str) -> bool:
    """Whether a mail is for support, by the first word of its subject
    after the prefix, [rest], or its [text]'s `Kind:` line, either of which
    the reporter may have edited."""
    first = rest.split(maxsplit=1)[0] if rest.split() else ""
    return is_support(first) or any(
        is_support(found) for found in KIND_LINE.findall(text))


def issue_from(message: email.message.Message) -> dict | None:
    """The issue a report mail becomes, or None for a mail not from the app
    or a support mail, which stays private. Nothing of the sender's goes
    into it."""
    subject = subject_of(message)
    if not subject.startswith(PREFIX):
        return None
    rest = subject[len(PREFIX):].strip()
    kind, colon, title = rest.partition(":")
    text = text_of(message)
    if is_private(rest, text):
        return None
    label = KINDS.get(kind.strip().capitalize()) if colon else None
    labels = [label, FROM_APP] if label and title.strip() else [FROM_APP]
    body = [quiet(scrub(text))[:MAX_BODY] or "_No details given._"]
    if has_image(message):
        body.append(SCREENSHOT_NOTE)
    if has_log(message):
        body.append(LOG_NOTE)
    body.append(FOOTER)
    return {
        "title": quiet(scrub(rest))[:250] or "Report from the app",
        "body": "\n\n".join(body),
        "labels": labels,
    }


def review_files(message: email.message.Message,
                 fmt: str | None = None) -> list[dict]:
    """The review files attached to [message]: JSON that says it is one. With
    [fmt], files of that format instead (the questions files)."""
    fmt = fmt or REVIEW_FORMAT
    files = []
    for part in message.walk():
        if part.get_content_disposition() != "attachment":
            continue
        name = (part.get_filename() or "").lower()
        if not (name.endswith(".json")
                or part.get_content_type() == "application/json"):
            continue
        payload = part.get_payload(decode=True) or b""
        try:
            data = json.loads(payload.decode("utf-8"))
        except (UnicodeDecodeError, ValueError):
            continue
        if isinstance(data, dict) and data.get("format") == fmt:
            files.append(data)
    return files


def questions_files(message: email.message.Message) -> list[dict]:
    """The daily-question files attached to [message] (#519)."""
    return review_files(message, QUESTIONS_FORMAT)


def _unique(items: list[str]) -> list[str]:
    return list(dict.fromkeys(items))


def review_counts(files: list[dict]) -> tuple[int, int, list[tuple[str, str]]]:
    """How many changes [files] suggest and accept, and the proposals they
    reject, (proposal id, card id) each. No text."""
    suggested = accepted = 0
    rejected: list[tuple[str, str]] = []
    for f in files:
        cards = f.get("cards") if isinstance(f.get("cards"), list) else []
        for c in cards:
            if not isinstance(c, dict):
                continue
            if isinstance(c.get("suggestion"), dict):
                suggested += 1
            if isinstance(c.get("suggestions"), list):
                suggested += sum(isinstance(s, dict) for s in c["suggestions"])
            answers = c.get("proposals") if isinstance(c.get("proposals"), list) else []
            for a in answers:
                if not isinstance(a, dict):
                    continue
                if a.get("answer") == "accept":
                    accepted += 1
                elif a.get("answer") == "reject" and isinstance(a.get("id"), str) \
                        and re.fullmatch(r"[0-9a-f]{10}", a["id"]) \
                        and isinstance(c.get("card"), str) \
                        and re.fullmatch(r"[a-z]{2,3}-[0-9]{4,}", c["card"]):
                    rejected.append((a["id"], c["card"]))
    return suggested, accepted, rejected


def base_counts(files: list[dict]) -> tuple[int, int, int]:
    """How many of the changes [files] suggest add, change and remove a
    base word (#476). A change from before #476, to a base's meaning only,
    has no `action` and counts as a change. No text."""
    counts = {"add": 0, "edit": 0, "remove": 0}
    for f in files:
        cards = f.get("cards") if isinstance(f.get("cards"), list) else []
        for c in cards:
            if not isinstance(c, dict):
                continue
            many = c.get("suggestions") if isinstance(c.get("suggestions"), list) else []
            for s in [c.get("suggestion"), *many]:
                if isinstance(s, dict) and s.get("part") == "base":
                    action = s.get("action", "edit")
                    if action in counts:
                        counts[action] += 1
    return counts["add"], counts["edit"], counts["remove"]


def review_issue_from(
        message: email.message.Message,
        check: Callable[[str], str | None] | None = None) -> dict | None:
    """The issue a review mail becomes, or None for a mail that is not one:
    neither its subject nor any file says so. Only the rater code and the
    languages go into it, from the files.

    When the files carry one good code, [check] is asked about it and
    returns a mark for the sender, or None when the sender passes."""
    subject = subject_of(message)
    reviews = review_files(message)
    # The answers to the daily questions travel in the same mail (#519,
    # owner, 2026-10-30): their files carry the code and language too.
    answered = questions_files(message)
    files = reviews + answered
    said = REVIEW_SUBJECT.match(subject)
    if not reviews and not said:
        # Answers alone under their own subject are questions_issue_from's.
        return None
    subject_code = rater_code(said.group(1)) if said else None
    subject_languages = _unique([
        code.strip().lower()
        for code in ((said.group(2) or "") if said else "").split(",")
        if LANGUAGE.match(code.strip().lower())
    ])
    file_codes = [rater_code(f.get("rater_code")) for f in files]
    codes = _unique([c for c in file_codes if c])
    languages = _unique([
        f["language"] for f in files
        if isinstance(f.get("language"), str) and LANGUAGE.match(f["language"])
    ])
    marks = []
    if not files or None in file_codes or len(codes) != 1:
        marks.append(CHECK_FILES)
    if files and (subject_code not in codes
                  or set(subject_languages) != set(languages)):
        marks.append(SUBJECT_CHANGED)
    if check is not None and CHECK_FILES not in marks:
        mark = check(codes[0])
        if mark:
            marks.append(mark)
    if not files:
        # Nothing to go by but the subject; the owner checks the mail.
        codes = [subject_code] if subject_code else []
        languages = subject_languages
    shown = ", ".join(codes) or "no code"
    title = f"Review: {shown}"
    if languages:
        title += f" ({', '.join(languages)})"
    body = [
        "A review came by mail.",
        f"- Rater code{'s' if len(codes) > 1 else ''}: {shown}\n"
        f"- Language{'s' if len(languages) > 1 else ''}: "
        f"{', '.join(languages) or 'none given'}",
    ]
    suggested, accepted, rejected = review_counts(reviews)
    if suggested or accepted or rejected:
        body.append(f"- Changes suggested: {suggested}\n"
                    f"- Proposals accepted: {accepted}\n"
                    f"- Proposals rejected: {len(rejected)}")
    total, yes, other = question_counts(answered)
    if total:
        body.append(f"- Question answers: {total} ({yes} yes, "
                    f"{other} no or flagged)")
    added, changed, removed = base_counts(reviews)
    if added or changed or removed:
        body.append(f"- Base words: {added} added, {changed} changed, "
                    f"{removed} removed")
    if rejected:
        marks.append(REJECTED)
        body.append("**Proposals rejected:** "
                    + ", ".join(f"`{pid}` on `{card}`" for pid, card in rejected)
                    + ". A rejection does not stop a proposal; the owner "
                      "decides.")
    if SUBJECT_CHANGED in marks:
        body.append("**Subject changed:** the mail's subject is missing or "
                    "does not match the files. This issue goes by the "
                    "files.")
    if CHECK_FILES in marks:
        body.append("**Check the files:** the files carry different rater "
                    "codes, or none, or one that fails its check.")
    if SENDER_DIFFERS in marks:
        body.append("**Sender does not match:** this code's first review "
                    "came from another mail address. The owner decides.")
    if HELD in marks:
        body.append("**Held for the owner:** nothing is proposed from this "
                    "review until the owner has looked at the mail.")
    if SENDER_UNCHECKED in marks:
        body.append("**Sender not checked:** the rater records in the "
                    "Fluenough Gmail could not be read or written, or the "
                    "mail had no single sender, so it was not compared.")
    body.append(REVIEW_FOOTER)
    return {
        "title": title,
        "body": "\n\n".join(body),
        "labels": [REVIEW, FROM_APP,
                   *(f"lang: {code}" for code in languages), *marks],
    }


def questions_issue_from(
        message: email.message.Message,
        check: Callable[[str], str | None] | None = None) -> dict | None:
    """The issue a daily-questions mail becomes (#519), or None for a mail
    that is not one. As a review's: only the rater code and the languages,
    from the files, and counts of answers, never a card, a word or the
    reviewer's own text. The same marks: "subject changed", "check the
    files", and the sender check's."""
    files = questions_files(message)
    said = QUESTIONS_SUBJECT.match(subject_of(message))
    if not files and not said:
        return None
    subject_code = rater_code(said.group(1)) if said else None
    subject_languages = _unique([
        code.strip().lower()
        for code in ((said.group(2) or "") if said else "").split(",")
        if LANGUAGE.match(code.strip().lower())
    ])
    file_codes = [rater_code(f.get("rater_code")) for f in files]
    codes = _unique([c for c in file_codes if c])
    languages = _unique([
        f["language"] for f in files
        if isinstance(f.get("language"), str) and LANGUAGE.match(f["language"])
    ])
    marks = []
    if not files or None in file_codes or len(codes) != 1:
        marks.append(CHECK_FILES)
    if files and (subject_code not in codes
                  or set(subject_languages) != set(languages)):
        marks.append(SUBJECT_CHANGED)
    if check is not None and CHECK_FILES not in marks:
        mark = check(codes[0])
        if mark:
            marks.append(mark)
    if not files:
        codes = [subject_code] if subject_code else []
        languages = subject_languages
    shown = ", ".join(codes) or "no code"
    title = f"Questions: {shown}"
    if languages:
        title += f" ({', '.join(languages)})"
    body = [
        "Answers to the daily questions came by mail.",
        f"- Rater code{'s' if len(codes) > 1 else ''}: {shown}\n"
        f"- Language{'s' if len(languages) > 1 else ''}: "
        f"{', '.join(languages) or 'none given'}",
    ]
    total, yes, other = question_counts(files)
    if total:
        body.append(f"- Answers: {total}\n- Yes: {yes}\n"
                    f"- No or flagged: {other}")
    if SUBJECT_CHANGED in marks:
        body.append("**Subject changed:** the mail's subject is missing or "
                    "does not match the files. This issue goes by the "
                    "files.")
    if CHECK_FILES in marks:
        body.append("**Check the files:** the files carry different rater "
                    "codes, or none, or one that fails its check.")
    if SENDER_DIFFERS in marks:
        body.append("**Sender does not match:** this code's first mail "
                    "came from another mail address. The owner decides.")
    if SENDER_UNCHECKED in marks:
        body.append("**Sender not checked:** the rater records in the "
                    "Fluenough Gmail could not be read or written, or the "
                    "mail had no single sender, so it was not compared.")
    body.append(REVIEW_FOOTER)
    return {
        "title": title,
        "body": "\n\n".join(body),
        "labels": [QUESTIONS, FROM_APP,
                   *(f"lang: {code}" for code in languages), *marks],
    }


def question_counts(files: list[dict]) -> tuple[int, int, int]:
    """How many answers [files] hold, and how many say Yes and how many No
    or flag. No text."""
    total = yes = other = 0
    for f in files:
        items = f.get("answers") if isinstance(f.get("answers"), list) else []
        for a in items:
            if not isinstance(a, dict):
                continue
            total += 1
            if a.get("answer") == "yes":
                yes += 1
            elif a.get("answer") in ("no", "flag"):
                other += 1
    return total, yes, other


def normal_address(address: str) -> str:
    """[address] as it is compared: lower case and, for Gmail, without the
    dots of its local part or anything from `+`, which Gmail ignores."""
    address = address.strip().lower()
    local, at, domain = address.rpartition("@")
    if not at:
        return address
    if domain in GMAIL:
        local = local.split("+", 1)[0].replace(".", "")
    return f"{local}@{domain}"


def address_in(text: str) -> str:
    """The one mail address [text] holds, bare or as `Name <address>` and
    with any full stop or comma after it, or "" when it holds none or
    several."""
    _, address = email.utils.parseaddr(text.strip().rstrip(".,;"))
    return address if "@" in address else ""


def sender_of(message: email.message.Message) -> str:
    """The address [message] came from, or "" when it has none, or
    several."""
    return address_in(str(message.get("From", "")))


class Raters:
    """The rater records in the Gmail label [RATERS]: one mail per rater
    code, its subject the code and its body the address the code's first
    review came from. Read once per run, before the inbox is selected.

    Nothing here prints an address or a record's body; only the counts are
    for the log."""

    def __init__(self, imap: imaplib.IMAP4) -> None:
        self.imap = imap
        # Each code's addresses, compared normalised; None when the label
        # could not be read.
        self.known: dict[str, set[str]] | None = None
        self.records = self.passed_over = self.tied = self.matched = 0
        self.differed = self.unchecked = 0

    def load(self) -> None:
        """Reads every record, creating the label first if it is not there.
        A record whose subject is not a code or whose body's first line is
        not one address is passed over, as if deleted, and counted.

        A dropped connection is read as None, like any failure here: the
        inbox cannot be selected after it either, so the run stops before
        filing anything, and no mail is filed twice."""
        try:
            # NO when the label is there already, which is fine.
            self.imap.create(RATERS)
            status, _ = self.imap.select(RATERS, readonly=True)
            if status != "OK":
                return
            status, found = self.imap.search(None, "ALL")
            if status != "OK":
                return
            known: dict[str, set[str]] = {}
            for number in (found[0] or b"").split():
                status, data = self.imap.fetch(number, "(BODY.PEEK[])")
                if status != "OK":
                    return
                raw = next(part[1] for part in data if isinstance(part, tuple))
                record = email.message_from_bytes(
                    raw, policy=email.policy.default)
                code = rater_code(subject_of(record))
                address = address_in(text_of(record).split("\n", 1)[0])
                if code and address:
                    known.setdefault(code, set()).add(normal_address(address))
                    self.records += 1
                else:
                    self.passed_over += 1
            self.known = known
        except (imaplib.IMAP4.error, OSError, StopIteration):
            self.known = None

    def _tie(self, code: str, sender: str) -> bool:
        """Writes the record tying [code] to [sender], by APPEND: no mail is
        sent. Whether it was written.

        A dropped connection is raised, not answered False: the mail could
        be filed but not labelled over it, and would be filed again by the
        next run. Raised, the mail is neither, and the next run files it."""
        record = email.message.EmailMessage()
        record["Subject"] = code
        record.set_content(sender)
        try:
            status, _ = self.imap.append(RATERS, "(\\Seen)", None,
                                         record.as_bytes())
        except (imaplib.IMAP4.abort, OSError):
            raise
        except imaplib.IMAP4.error:
            # A BAD answer: the connection is still good.
            return False
        if status != "OK":
            return False
        assert self.known is not None
        self.known.setdefault(code, set()).add(normal_address(sender))
        return True

    def check(self, code: str, sender: str) -> str | None:
        """The mark for a review with [code] from [sender]: None when the
        sender passes, the code's first mail tying it to [sender]."""
        if self.known is None or not sender:
            self.unchecked += 1
            return SENDER_UNCHECKED
        tied = self.known.get(code)
        if not tied:
            if not self._tie(code, sender):
                self.unchecked += 1
                return SENDER_UNCHECKED
            self.tied += 1
            return None
        if normal_address(sender) in tied:
            self.matched += 1
            return None
        self.differed += 1
        return SENDER_DIFFERS


def post_issue(repo: str, token: str, issue: dict) -> None:
    """Opens [issue] on [repo]; again without labels if GitHub refuses them."""
    def post(payload: dict) -> None:
        request = urllib.request.Request(
            f"https://api.github.com/repos/{repo}/issues",
            data=json.dumps(payload).encode("utf-8"),
            method="POST",
            headers={
                "Authorization": f"Bearer {token}",
                "Accept": "application/vnd.github+json",
                "Content-Type": "application/json",
                "X-GitHub-Api-Version": "2022-11-28",
            },
        )
        with urllib.request.urlopen(request, timeout=30):
            pass

    try:
        post(issue)
    except urllib.error.HTTPError as error:
        if error.code != 422:
            raise
        post({k: v for k, v in issue.items() if k != "labels"})


def mail_key(message: email.message.Message) -> str:
    """A name for [message] that stays the same from run to run: from its
    Message-ID, or from the whole mail when it has none."""
    ident = str(message.get("Message-ID", "")).strip()
    raw = ident.encode("utf-8") if ident else message.as_bytes()
    return hashlib.sha256(raw).hexdigest()[:12]


def make_gate(imap: imaplib.IMAP4) -> "reviewer_binding.KeyGate | None":
    """The gate for signed reviewer keys (ADR-0058, W7), or None while the
    owner has committed no real public key (`assets/reviewer/`): then keys
    are ignored and stripped. The private bindings are records in the Gmail
    label `fluenough/keys`; when that cannot be read, keys are ignored too,
    never half honoured. The log says counts only."""
    keyring = reviewer_keys.load_keyring()
    if not keyring.enabled:
        print("::notice::No reviewer public key is committed "
              "(assets/reviewer/public_keys.json): reviewer keys are off.")
        return None
    bindings = reviewer_binding.GmailBindings(imap)
    bindings.load()
    if not bindings.ready:
        print(f"::warning::The key bindings ({reviewer_binding.KEYS}) could "
              f"not be read: reviewer keys are ignored this run.")
    else:
        print(f"Read {len(bindings.bound)} key binding(s).")
    return reviewer_binding.KeyGate(keyring, bindings)


def make_bot(env: dict[str, str]):
    """The review bot, or None when its App is not set up."""
    token = env.get("FLUENOUGH_BOT_TOKEN", "")
    if not token:
        return None
    import tempfile
    from pathlib import Path

    import review_bot
    decks = review_bot.decks_of(env)
    root = Path(__file__).resolve().parent.parent
    work = Path(env.get("RUNNER_TEMP") or tempfile.gettempdir()) / "review-bot"
    work.mkdir(parents=True, exist_ok=True)
    return review_bot.Bot(
        review_bot.LocalGit(root, token, work, decks.branch, decks.url),
        review_bot.RestGitHub(decks.repository, token,
                              decks.reader(token, env.get("GITHUB_TOKEN", "")),
                              decks.branch),
        review_bot.agreements_needed(env), branch=decks.branch,
        issues_in=decks.issues_in)


def make_closer(env: dict[str, str]):
    """What closes the issues of finished review mails, with the workflow's
    own token, or None without one. Their PRs are read from the decks'
    repository, with the App's token when that is another one."""
    token, repo = env.get("GITHUB_TOKEN", ""), env.get("GITHUB_REPOSITORY", "")
    if not token or not repo:
        return None
    import review_bot
    decks = review_bot.decks_of(env)
    return close_review_issues.RestIssues(
        repo, token, decks.repository,
        decks.reader(env.get("FLUENOUGH_BOT_TOKEN", ""), token))


def key_held(gate: "reviewer_binding.KeyGate | None", files: list[dict],
             code: str, mail: str, count: bool = True) -> bool:
    """Whether the reviewer key in [files] holds the mail for the owner. The
    key is taken out of [files] in every case, with no [gate] too."""
    if gate is None:
        reviewer_binding.KeyGate.proof_of(files)
        return False
    return gate.check(files, code, mail, count).status == reviewer_binding.HELD


def propose_mails(imap: imaplib.IMAP4, raters: Raters, bot,
                  gate: "reviewer_binding.KeyGate | None" = None,
                  outcomes: dict[str, dict[str, str]] | None = None
                  ) -> dict[str, int]:
    """Makes the proposals of every review mail filed and not yet proposed,
    each through a PR of its own (ADR-0038). A mail is labelled
    [PROPOSED] once its PR is merged, or closed, or there was nothing to
    propose; until then it is tried again each run. A mail whose files
    carry no single good code, or whose sender does not match, is left to
    the owner: labelled, and not proposed. One whose sender could not be
    checked waits for the next run.

    The reviewer key a mail carries (ADR-0058, W7) is checked by [gate], and
    taken out of the files whatever comes of it; a mail held for its key is
    left to the owner. It is not counted again here: its use was counted when
    it was filed.

    Each mail's outcome is also recorded in [outcomes], by mail key, for
    [close_review_issues] to close its issue."""
    import review_bot
    counts: dict[str, int] = {}
    _, found = imap.search(
        None, "X-GM-RAW",
        f'"filename:fluenough-review label:{FILED} -label:{PROPOSED}"')
    for number in (found[0] or b"").split():
        _, data = imap.fetch(number, "(BODY.PEEK[])")
        raw = next(part[1] for part in data if isinstance(part, tuple))
        message = email.message_from_bytes(raw, policy=email.policy.default)
        files = review_files(message)
        if not files and questions_files(message):
            # The answers to daily questions are counted by answer_mails.
            continue
        file_codes = [rater_code(f.get("rater_code")) for f in files]
        codes = _unique([c for c in file_codes if c])
        if not files or None in file_codes or len(codes) != 1:
            outcome = "left to the owner"
        else:
            mark = raters.check(codes[0], sender_of(message))
            if mark == SENDER_UNCHECKED:
                outcome = "waiting for the sender check"
            elif mark == SENDER_DIFFERS:
                outcome = "left to the owner"
            elif key_held(gate, files, codes[0], mail_key(message), False):
                outcome = "left to the owner"
            else:
                review = review_bot.read_review(files, codes[0])
                try:
                    outcome = bot.review(mail_key(message), codes[0], review)
                except Exception as error:  # noqa: BLE001 - logged, next run retries
                    print(f"::warning::The proposals of a review by "
                          f"{codes[0]} failed: {type(error).__name__}: {error}")
                    outcome = "failed"
        if outcome in ("merged", "closed", "nothing", "invalid",
                       "left to the owner"):
            imap.store(number, "+X-GM-LABELS", PROPOSED)
        if outcomes is not None:
            outcomes.setdefault(mail_key(message), {})["review"] = outcome
        counts[outcome] = counts.get(outcome, 0) + 1
    return counts


def answer_mails(imap: imaplib.IMAP4, raters: Raters, bot,
                 outcomes: dict[str, dict[str, str]] | None = None
                 ) -> dict[str, int]:
    """Counts the answers of every daily-questions mail filed and not yet
    counted, each through a PR of its own (#519), as [propose_mails] does for
    reviews: the mail is labelled [ANSWERED] once its PR is merged or closed,
    or there was nothing to count, and a mail from another sender, or with no
    single good code, is left to the owner. Outcomes go in [outcomes], as
    [propose_mails] does."""
    import question_answers
    counts: dict[str, int] = {}
    _, found = imap.search(
        None, "X-GM-RAW",
        f'"filename:fluenough-questions label:{FILED} -label:{ANSWERED}"')
    for number in (found[0] or b"").split():
        _, data = imap.fetch(number, "(BODY.PEEK[])")
        raw = next(part[1] for part in data if isinstance(part, tuple))
        message = email.message_from_bytes(raw, policy=email.policy.default)
        files = questions_files(message)
        if not files:
            continue
        file_codes = [rater_code(f.get("rater_code")) for f in files]
        codes = _unique([c for c in file_codes if c])
        if None in file_codes or len(codes) != 1:
            outcome = "left to the owner"
        else:
            mark = raters.check(codes[0], sender_of(message))
            if mark == SENDER_UNCHECKED:
                outcome = "waiting for the sender check"
            elif mark == SENDER_DIFFERS:
                outcome = "left to the owner"
            else:
                batch = question_answers.read_questions(files, codes[0])
                try:
                    outcome = bot.questions(mail_key(message), codes[0], batch)
                except Exception as error:  # noqa: BLE001 - logged, next run retries
                    print(f"::warning::The answers of a mail by {codes[0]} "
                          f"failed: {type(error).__name__}: {error}")
                    outcome = "failed"
        if outcome in ("merged", "closed", "nothing", "invalid",
                       "left to the owner"):
            imap.store(number, "+X-GM-LABELS", ANSWERED)
        if outcomes is not None:
            outcomes.setdefault(mail_key(message), {})["questions"] = outcome
        counts[outcome] = counts.get(outcome, 0) + 1
    return counts


def run(env: dict[str, str],
        connect: Callable[[str], imaplib.IMAP4] = imaplib.IMAP4_SSL,
        file_issue: Callable[[dict], None] | None = None,
        bot=None, closer=None) -> int:
    """Files every bug report, feedback and review mail not filed yet, and
    leaves support mails as they are. With the review bot, then makes the
    proposals of review mails, and applies the proposals agreed on `main`.
    Then closes the issue of each review mail whose PRs are all merged or
    closed ([close_review_issues]), with [closer], made from [env] only when
    the bot is too. Returns how many mails were filed."""
    if bot is None:
        bot = make_bot(env)
        if closer is None and bot is not None:
            closer = make_closer(env)
    if bot is None:
        print("::notice::The review bot's GitHub App is not set up "
              "(FLUENOUGH_BOT_APP_ID, FLUENOUGH_BOT_PRIVATE_KEY): review "
              "mails are filed as issues and wait to become proposals, and "
              f"nothing is merged. Owner steps: {SETUP_PAGE}.")
    else:
        print(f"Review bot: {bot.threshold} other reviewer(s) must accept a "
              f"proposal.")
    outcomes: dict[str, dict[str, str]] = {}
    filed = file_mails(env, connect, file_issue, bot, outcomes)
    if bot is not None:
        try:
            counts = bot.sweep()
            print(f"Agreed proposals: {counts['applied']} merged, "
                  f"{counts['waiting']} waiting; {counts['outdated']} outdated.")
        except Exception as error:  # noqa: BLE001 - logged, next run retries
            print(f"::warning::The agreement sweep failed: "
                  f"{type(error).__name__}: {error}")
        try:
            counts = bot.sweep_flags()
            print(f"Flagged question points: {counts['open']} waiting for a "
                  f"second answer, {counts['merged']} merged, "
                  f"{counts['closed']} closed.")
        except Exception as error:  # noqa: BLE001 - logged, next run retries
            print(f"::warning::The flag sweep failed: "
                  f"{type(error).__name__}: {error}")
    if closer is not None:
        try:
            counts = close_review_issues.close_settled(closer, outcomes)
            print(f"Review issues: {counts['closed']} closed, "
                  f"{counts['waiting']} waiting for their PRs, "
                  f"{counts['owner']} left to the owner.")
        except Exception as error:  # noqa: BLE001 - logged, next run retries
            print(f"::warning::Closing the review issues failed: "
                  f"{type(error).__name__}: {error}")
    return filed


def find_mail(imap: imaplib.IMAP4, filed: bool = False,
              extra: str = "") -> list[bytes]:
    """The numbers, in the selected mailbox, of the report mails not filed
    yet (or, with [filed], those already filed), found by each of
    [SEARCH_TERMS] and joined without repeats. [extra] narrows the Gmail
    search further."""
    numbers: dict[bytes, None] = {}
    label = f"label:{FILED}" if filed else f"-label:{FILED}"
    for term in SEARCH_TERMS:
        query = " ".join(part for part in (term, label, extra) if part)
        _, found = imap.search(None, "X-GM-RAW", f'"{query}"')
        for number in (found[0] or b"").split():
            numbers[number] = None
    return sorted(numbers, key=int)


def waiting_reviews(imap: imaplib.IMAP4) -> int:
    """How many review mails in the selected mailbox are filed and not yet
    proposed: those a review bot, once set up, will take up."""
    _, found = imap.search(
        None, "X-GM-RAW",
        f'"filename:fluenough-review label:{FILED} -label:{PROPOSED}"')
    return len((found[0] or b"").split())


def count_outside_inbox(imap: imaplib.IMAP4) -> dict[str, int]:
    """How many report mails not filed yet sit outside the inbox, by place:
    in All Mail (archived by a Gmail filter) or in Spam. A name that cannot
    be selected is left out. Counts only, and the tool files nothing from
    there. Run last: it changes the selected mailbox."""
    counts: dict[str, int] = {}
    for name, box, extra in OUTSIDE_INBOX:
        try:
            status, _ = imap.select(f'"{box}"', readonly=True)
            if status != "OK":
                continue
            counts[name] = len(find_mail(imap, extra=extra))
        except (imaplib.IMAP4.error, OSError):
            continue
    return counts


def file_mails(env: dict[str, str],
               connect: Callable[[str], imaplib.IMAP4],
               file_issue: Callable[[dict], None] | None,
               bot,
               outcomes: dict[str, dict[str, str]] | None = None) -> int:
    address = env.get("FEEDBACK_GMAIL_ADDRESS", "")
    password = env.get("FEEDBACK_GMAIL_APP_PASSWORD", "")
    if not address or not password:
        print("::notice::The feedback inbox is not set up yet (#160); "
              "nothing to do.")
        return 0
    if file_issue is None:
        repo, token = env["GITHUB_REPOSITORY"], env["GITHUB_TOKEN"]
        file_issue = lambda issue: post_issue(repo, token, issue)  # noqa: E731
    imap = connect("imap.gmail.com")
    imap.login(address, password)
    try:
        # Before the inbox: selecting the label afterwards would lose the
        # inbox's message numbers.
        raters = Raters(imap)
        raters.load()
        gate = make_gate(imap)
        if bot is not None:
            # Revoked codes count for nothing, and with the bindings unreadable
            # nothing is applied (ADR-0058, W8).
            bot.set_revoked(gate.revoked() if gate is not None else frozenset())
        if raters.known is None:
            print(f"::warning::The rater records ({RATERS}) could not be "
                  f"read; review mails are filed as {SENDER_UNCHECKED!r}.")
        else:
            print(f"Read {raters.records} rater record(s), "
                  f"{raters.passed_over} passed over.")
        status, selected = imap.select("INBOX")
        # Gmail's own search, so that filed mail is left out by its label.
        # A review mail is found by its files too, in case its subject was
        # deleted.
        numbers = find_mail(imap)
        try:
            in_inbox = int((selected[0] or b"0").split()[0])
        except (ValueError, IndexError, AttributeError):
            in_inbox = 0
        print(f"Inbox {status}: {in_inbox} mail(s), {len(numbers)} Fluenough "
              f"mail(s) not filed yet.")
        filed = skipped = 0
        for number in numbers:
            _, data = imap.fetch(number, "(BODY.PEEK[])")
            raw = next(part[1] for part in data if isinstance(part, tuple))
            message = email.message_from_bytes(raw, policy=email.policy.default)
            sender = sender_of(message)
            def check(code: str, sender: str = sender,
                      message: email.message.Message = message) -> str | None:
                mark = raters.check(code, sender)
                if mark:
                    return mark
                # The sender passed: only now may a key bind to the code.
                if key_held(gate, review_files(message), code,
                            mail_key(message)):
                    return HELD
                return None
            issue = (review_issue_from(message, check)
                     or questions_issue_from(message, check)
                     or issue_from(message))
            if issue is None:
                skipped += 1
                continue
            if (issue.get("labels") or [""])[0] in close_review_issues.LABELS:
                # Ties the issue to its mail, for closing it once the mail's
                # PRs are done; hidden, and no more than a branch name says.
                issue = {**issue, "body": issue["body"] + "\n\n"
                         + close_review_issues.marker(mail_key(message))}
            file_issue(issue)
            imap.store(number, "+X-GM-LABELS", FILED)
            if gate is not None and gate.held(mail_key(message)):
                # Left to the owner: the proposals never take it up.
                imap.store(number, "+X-GM-LABELS", PROPOSED)
            filed += 1
        print(f"Filed {filed} report(s); {skipped} left alone (support mail, "
              f"or a subject that is not a report's).")
        print(f"Review senders: {raters.tied} tied, {raters.matched} "
              f"matched, {raters.differed} did not match, "
              f"{raters.unchecked} not checked.")
        if gate is not None:
            print("Reviewer keys: " + (", ".join(
                f"{n} {what}" for what, n in sorted(gate.counts.items()))
                or "none seen") + ".")
            review_quorum.set_tiers(gate.tiers())
        if bot is None:
            waiting = waiting_reviews(imap)
            print(f"::notice::No review bot: {waiting} review mail(s) filed "
                  f"as issues are left for the bot, nothing is proposed. "
                  f"Owner steps: {SETUP_PAGE}.")
        if bot is not None:
            counts = propose_mails(imap, raters, bot, gate, outcomes)
            print("Review mails proposed: " + (", ".join(
                f"{n} {outcome}" for outcome, n in sorted(counts.items()))
                or "none waiting") + ".")
            counts = answer_mails(imap, raters, bot, outcomes)
            print("Question mails counted: " + (", ".join(
                f"{n} {outcome}" for outcome, n in sorted(counts.items()))
                or "none waiting") + ".")
        outside = count_outside_inbox(imap)
        if any(outside.values()):
            print("::warning::Report mails not filed yet are outside the "
                  "inbox: " + ", ".join(
                      f"{n} in {where}" for where, n in outside.items() if n)
                  + ". A Gmail filter may skip the inbox, or Spam took them; "
                  "the tool files only from the inbox.")
        return filed
    finally:
        imap.logout()


if __name__ == "__main__":
    run(dict(os.environ))
    sys.exit(0)
