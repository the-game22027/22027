"""Which PLAYER entities are footballers, known for football (07 §4.2). Pure apart from the loaders.

The ingest already asks for Wikidata occupation P106 = association football player (Q937857), but Wikidata gives that
occupation to people famous for something else who once kicked a ball: Julio Iglesias (singer, Real Madrid youth
goalkeeper), Jason Statham (actor). Their English description says what they are known for, so:

- a description that names another occupation and no football word drops the player (`DESCRIBED_AS_OTHER`);
- a description with a football word and another occupation keeps him, listed for review (`ALSO_KNOWN_FOR_OTHER`);
- a description with neither (often vandalism or another language) keeps him, listed for review (`UNCLEAR`);
- no English description keeps him (missing data is not evidence), listed for review (`NO_DESCRIPTION`).

A reviewer settles what a rule cannot in `kb_overrides/football_people.csv` (`KEEP` George Weah, "President of
Liberia"; `DROP` Charles Scott Sherrington, "footballer, neurophysiologist and Nobel Prize recipient"). Players of
`kb_overrides/famous_players.csv` are always kept.
"""

import csv
import re
from collections.abc import Collection, Iterable, Mapping
from dataclasses import dataclass
from pathlib import Path

from kb.ingest import split_into_batches
from kb.wikidata import WikidataClient, external_ref_from_qid, qid_from_uri, values_block

FOOTBALL_PEOPLE_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "football_people.csv"
KEEP = "KEEP"
DROP = "DROP"

# Football words of a description, with the typos and other languages Wikidata descriptions carry
# ("associaton fooball player", "footbal player", "futbolista", "fotbalista", "voetbalspeler", "balompié").
_FOOTBALL_WORDS = re.compile(
    r"fo+t?ba+l|fu(ß|ss)ball|f[uú]tbol|futebol|fotbal|voetbal|balompi|calcio|soccer|"
    r"goalkeeper|goalie|striker|defender|midfielder|winger|wing-?back|forward|full-?back|cent(re|er)-?back",
    re.IGNORECASE,
)
# Occupations that make someone famous for something other than football.
_OTHER_OCCUPATION_WORDS = re.compile(
    r"\b(singer|actor|actress|comedian|musician|rapper|composer|songwriter|presenter|film producer|"
    r"writer|novelist|poet|painter|sculptor|photographer|model|scientist|physicist|physician|physiologist|"
    r"neurologist|chemist|biologist|mathematician|nobel|cricket(er)?|umpire|rugby|boxer|wrestler|tennis|"
    r"sprinter|cyclist|racecar|racing driver|basketball|baseball|hockey|handball|volleyball|water polo|"
    r"businessman|businessperson|bishop|priest|monarch|president|prime minister|minister|senator|politician)\b",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class FootballPersonCheck:
    """The verdict on one player: dropped or kept, and why (empty reason: a plain footballer)."""

    external_ref: str
    description: str | None
    is_dropped: bool
    reason: str


def is_described_as_football_person(description: str) -> bool:
    return _FOOTBALL_WORDS.search(description) is not None


def is_described_with_another_occupation(description: str) -> bool:
    return _OTHER_OCCUPATION_WORDS.search(description) is not None


def check_football_person(
    external_ref: str,
    description: str | None,
    *,
    reviewed_verdicts: Mapping[str, str],
    always_kept: Collection[str],
) -> FootballPersonCheck:
    """The reviewed verdict first, then `always_kept`, then the description rules of the module docstring."""
    verdict = reviewed_verdicts.get(external_ref)
    if verdict == DROP:
        return FootballPersonCheck(external_ref, description, True, "REVIEWED_DROP")
    if verdict == KEEP or external_ref in always_kept:
        return FootballPersonCheck(external_ref, description, False, "")
    if description is None:
        return FootballPersonCheck(external_ref, None, False, "NO_DESCRIPTION")
    has_football = is_described_as_football_person(description)
    has_other = is_described_with_another_occupation(description)
    if has_other and not has_football:
        return FootballPersonCheck(external_ref, description, True, "DESCRIBED_AS_OTHER")
    if has_other:
        return FootballPersonCheck(external_ref, description, False, "ALSO_KNOWN_FOR_OTHER")
    if not has_football:
        return FootballPersonCheck(external_ref, description, False, "UNCLEAR")
    return FootballPersonCheck(external_ref, description, False, "")


def check_football_people(
    descriptions: Mapping[str, str],
    player_refs: Iterable[str],
    *,
    reviewed_verdicts: Mapping[str, str],
    always_kept: Collection[str],
) -> list[FootballPersonCheck]:
    return [
        check_football_person(
            ref, descriptions.get(ref), reviewed_verdicts=reviewed_verdicts, always_kept=always_kept
        )
        for ref in player_refs
    ]


def fetch_english_descriptions(client: WikidataClient, player_refs: list[str]) -> dict[str, str]:
    """English Wikidata description (schema:description) of each player that has one (cached SPARQL)."""
    descriptions: dict[str, str] = {}
    qids = sorted(ref.removeprefix("wikidata:") for ref in player_refs)
    for batch in split_into_batches(qids):
        query = f"""SELECT ?player ?description WHERE {{
          {values_block("player", batch)}
          ?player schema:description ?description . FILTER(lang(?description) = "en")
        }}"""
        for row in client.select_rows(query):
            descriptions[external_ref_from_qid(qid_from_uri(row["player"]))] = row["description"]
    return descriptions


def load_reviewed_football_people(path: Path = FOOTBALL_PEOPLE_FILE) -> dict[str, str]:
    """Reviewed verdicts (`wikidata_ref,name_en,verdict,reason,reviewed_by`): ref -> KEEP | DROP."""
    if not path.exists():
        return {}
    verdicts: dict[str, str] = {}
    with path.open(encoding="utf-8", newline="") as file:
        for row in csv.DictReader(file):
            if row["verdict"] not in (KEEP, DROP):
                raise ValueError(f"{path.name}: verdict must be KEEP or DROP, got {row['verdict']!r}")
            verdicts[row["wikidata_ref"]] = row["verdict"]
    return verdicts


def write_football_people_review(
    checks: Iterable[FootballPersonCheck], english_name_of: Mapping[str, str], out_file: Path
) -> int:
    """Write every dropped or doubtful player to a CSV for a human look. Returns the row count."""
    rows = sorted((check for check in checks if check.reason), key=lambda c: (c.reason, c.external_ref))
    out_file.parent.mkdir(parents=True, exist_ok=True)
    with out_file.open("w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["external_ref", "name_en", "description", "dropped", "reason"])
        for check in rows:
            writer.writerow(
                [
                    check.external_ref,
                    english_name_of.get(check.external_ref, ""),
                    check.description or "",
                    "yes" if check.is_dropped else "no",
                    check.reason,
                ]
            )
    return len(rows)
