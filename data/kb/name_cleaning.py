"""Clean Wikidata names where the pipeline reads them (07 §4.2 names). Pure apart from the two loaders.

Wikidata labels and aliases carry disambiguation, vandalism and mistakes that reach players as display text or as
accepted typed answers (DEC-55). The rules, in order:

1. A reviewed override in `kb_overrides/names.csv` wins: a `LABEL` row replaces the label, an `ALIAS` row adds one.
   The ingest already writes these rows (store.py); reading them again here makes a new row count before the next
   ingest.
2. A person's trailing disambiguation is dropped: "بيبي (لاعب كرة قدم، 1983)" -> "بيبي". Club labels keep theirs,
   which often names the country ("Nacional (Uruguay)").
3. An English name whose only foreign letters look like Latin ones gets the Latin letters ("Αrda Güler" starts with a
   Greek capital Alpha).
4. A name with letters outside its locale's script is refused (Latin letters in an Arabic label, Greek in an English
   alias). A refused label is replaced by the entity's first clean alias in that locale, else the entity has no label
   in that locale and stays out of the catalog.
5. An alias that belongs to another kind of entity is refused: a person's alias that is the name of a club, country,
   national team or competition, or that contains their vocabulary ("جائزة الكرة الذهبية الأوروبية", pasted onto 49
   players and 9 clubs; "كأس أمريكا الجنوبية 2007"); a club's or country's alias with award vocabulary. A club alias
   that is also a person's name stays ("Everton", "Santos" and "Lincoln" are clubs and Brazilian players).
   Override rows are never refused.

Labels a rule cannot judge but look wrong ("جود بيلينغهام نرجس ح") are listed for review (`suspicious_label_reasons`).
"""

import csv
import re
import unicodedata
from collections import defaultdict
from collections.abc import Iterable, Mapping
from dataclasses import dataclass, field
from pathlib import Path

import psycopg

from kb.normalize import matching_form_of_name, normalize_name

NAME_OVERRIDES_FILE = Path(__file__).resolve().parent.parent / "kb_overrides" / "names.csv"

PERSON_KINDS = frozenset({"PLAYER", "COACH"})
TEAM_AND_PLACE_KINDS = frozenset({"CLUB", "COUNTRY", "NATIONAL_TEAM", "COMPETITION"})
LOCALES = ("en", "ar")
_SCRIPT_OF_LOCALE = {"en": "LATIN", "ar": "ARABIC"}
# Letters that belong to no script (º in "1º de Maio", ʻ in Hawaiian names).
_SCRIPT_NEUTRAL_LETTER_PREFIXES = ("MODIFIER LETTER", "MASCULINE ORDINAL", "FEMININE ORDINAL")

_TRAILING_PARENTHESES = re.compile(r"\s*\([^()]*\)\s*$")
# Greek and Cyrillic letters drawn like Latin ones.
_LATIN_LOOKALIKES = str.maketrans(
    {
        **dict(zip("ΑΒΕΖΗΙΚΜΝΟΡΤΥΧο", "ABEZHIKMNOPTYXo", strict=True)),
        **dict(zip("АВЕКМНОРСТХаеорсухіјѕ", "ABEKMHOPCTXaeopcyxijs", strict=True)),
    }
)
# Words, in normalize_name form, that a person's name never contains: teams, competitions and awards.
_TEAM_AND_AWARD_WORDS = frozenset(
    normalize_name(word)
    for word in (
        "منتخب",
        "كأس",
        "نادي",
        "لنادي",
        "جائزة",
        "دوري",
        "بطولة",
        "cup",
        "award",
        "trophy",
        "club",
        "fc",
        "league",
        "championship",
    )
)
# Award phrases in normalize_name form: Arabic ones inside a word too ("بالكرة الذهبية"), English ones as whole words
# ("award" must not match "Al-Bawardi").
_AWARD_PATTERN = re.compile(
    "|".join(
        [
            *(re.escape(normalize_name(phrase)) for phrase in ("جائزة", "الكرة الذهبية", "الحذاء الذهبي")),
            *(
                rf"\b{re.escape(phrase)}\b"
                for phrase in ("ballon d'or", "golden ball", "golden boot", "player of the year", "award")
            ),
        ]
    )
)
_PERSIAN_OR_KURDISH_LETTERS = frozenset("کیۆێەڵڕھےگچژ")


@dataclass(frozen=True)
class NameRow:
    external_ref: str
    kind: str
    locale: str
    name: str
    name_kind: str  # LABEL | ALIAS


@dataclass(frozen=True)
class NameOverride:
    external_ref: str
    locale: str
    name: str
    name_kind: str


@dataclass(frozen=True)
class NameFix:
    """One label or alias a rule changed or refused, or a label kept but listed for review."""

    external_ref: str
    kind: str
    locale: str
    name_kind: str
    original: str
    cleaned: str  # empty when refused
    action: str  # OVERRIDDEN | STRIPPED_DISAMBIGUATION | REPLACED_LOOKALIKE_LETTERS | REPLACED_BY_ALIAS | REFUSED | REVIEW
    reason: str


@dataclass
class EntityNames:
    """Clean labels and aliases per entity, and every fix for the review files."""

    labels: dict[str, dict[str, str]] = field(default_factory=dict)
    aliases: dict[str, dict[str, list[str]]] = field(default_factory=dict)
    fixes: list[NameFix] = field(default_factory=list)

    def both_labels_of(self, external_ref: str) -> dict[str, str] | None:
        labels = self.labels.get(external_ref, {})
        return labels if len(labels) == len(LOCALES) else None


def strip_trailing_disambiguation(name: str) -> str:
    stripped = _TRAILING_PARENTHESES.sub("", name).strip()
    return stripped or name.strip()


def foreign_scripts_in_name(name: str, locale: str) -> set[str]:
    """Scripts of the letters that do not belong to the locale's script ("GREEK" for "Αrda Güler" in English)."""
    expected = _SCRIPT_OF_LOCALE[locale]
    found = set()
    for char in name:
        if not unicodedata.category(char).startswith("L"):
            continue
        char_name = unicodedata.name(char, "")
        if char_name.startswith(_SCRIPT_NEUTRAL_LETTER_PREFIXES):
            continue
        script = char_name.split(" ")[0] if char_name else "UNKNOWN"
        if script != expected:
            found.add(script)
    return found


def replace_latin_lookalike_letters(name: str) -> str | None:
    """The name with Greek and Cyrillic look-alikes made Latin, when that leaves only Latin letters; else None."""
    replaced = name.translate(_LATIN_LOOKALIKES)
    if replaced == name or foreign_scripts_in_name(replaced, "en"):
        return None
    return replaced


def has_team_or_award_words(name: str) -> bool:
    """A person's name never says "national team", "cup", "club" or "award" (any locale, whole words)."""
    text = normalize_name(name)
    return bool(set(text.split(" ")) & _TEAM_AND_AWARD_WORDS) or has_award_words(text)


def has_award_words(name: str) -> bool:
    return _AWARD_PATTERN.search(normalize_name(name)) is not None


def is_alias_of_another_kind(alias: str, kind: str, team_and_place_forms: frozenset[str]) -> bool:
    """Rule 5 of the module docstring. `team_and_place_forms`: matching forms of every club, country, national team
    and competition name."""
    if kind in PERSON_KINDS:
        return matching_form_of_name(alias) in team_and_place_forms or has_team_or_award_words(alias)
    if kind in TEAM_AND_PLACE_KINDS:
        return has_award_words(alias)
    return False


def suspicious_label_reasons(label: str, kind: str, locale: str, english_label: str | None) -> list[str]:
    """Signs of a wrong label no rule can fix alone; for the review file only."""
    if locale != "ar":
        return []
    reasons = []
    words = label.split()
    if any(len(word) == 1 for word in words):
        reasons.append("ONE_LETTER_WORD")
    if len(words) != len(set(words)):
        reasons.append("REPEATED_WORD")
    if set(label) & _PERSIAN_OR_KURDISH_LETTERS:
        reasons.append("PERSIAN_OR_KURDISH_LETTERS")
    if kind in PERSON_KINDS:
        if english_label and len(words) > len(english_label.split()) + 1:
            reasons.append("MORE_WORDS_THAN_ENGLISH")
        if any(char.isdigit() for char in label):
            reasons.append("DIGITS")
    return reasons


def has_brackets_left_in_person_alias(alias: str, kind: str) -> bool:
    """A person's alias with brackets after trailing disambiguation is stripped is a note, not a name.

    Example: "ماركينيوس (لاعب كرة قدم مواليد 1994) من اصل مغربي". Aliases are optional, so refusing one is safe.
    """
    return kind in PERSON_KINDS and ("(" in alias or ")" in alias)


def clean_one_name(name: str, kind: str, locale: str) -> tuple[str | None, str, str]:
    """`(clean name or None when refused, action, reason)` for rules 2-4; action is "" when nothing changed."""
    cleaned, action, reason = name.strip(), "", ""
    if kind in PERSON_KINDS:
        stripped = strip_trailing_disambiguation(cleaned)
        if stripped != cleaned:
            cleaned, action, reason = stripped, "STRIPPED_DISAMBIGUATION", "trailing parenthetical"
    foreign = foreign_scripts_in_name(cleaned, locale)
    if foreign and locale == "en":
        replaced = replace_latin_lookalike_letters(cleaned)
        if replaced is not None:
            return replaced, "REPLACED_LOOKALIKE_LETTERS", f"{'+'.join(sorted(foreign))} look-alike letters"
    if foreign:
        return None, "REFUSED", f"{'+'.join(sorted(foreign))} letters in a '{locale}' name"
    return cleaned, action, reason


def clean_entity_names(rows: Iterable[NameRow], overrides: Iterable[NameOverride] = ()) -> EntityNames:
    """Apply the module's rules to every row (in the given order; aliases keep it)."""
    rows = [row for row in rows if row.locale in LOCALES]
    kind_of = {row.external_ref: row.kind for row in rows}
    team_and_place_forms = frozenset(
        matching_form_of_name(r.name) for r in rows if r.kind in TEAM_AND_PLACE_KINDS
    )
    label_overrides = {(o.external_ref, o.locale): o.name for o in overrides if o.name_kind == "LABEL"}
    alias_overrides = [o for o in overrides if o.name_kind == "ALIAS"]
    reviewed_aliases = {(o.external_ref, o.locale, o.name) for o in alias_overrides}
    result = EntityNames()
    raw_labels: dict[tuple[str, str], str] = {}
    aliases: dict[str, dict[str, list[str]]] = defaultdict(lambda: {locale: [] for locale in LOCALES})

    def note(row: NameRow, cleaned: str | None, action: str, reason: str) -> None:
        result.fixes.append(
            NameFix(
                row.external_ref, row.kind, row.locale, row.name_kind, row.name, cleaned or "", action, reason
            )
        )

    for row in rows:
        if row.name_kind == "LABEL":
            raw_labels[(row.external_ref, row.locale)] = row.name
            continue
        known_aliases = aliases[row.external_ref][row.locale]
        if (row.external_ref, row.locale, row.name) in reviewed_aliases:
            cleaned, action, reason = row.name, "", ""
        else:
            cleaned, action, reason = clean_one_name(row.name, row.kind, row.locale)
        if (
            cleaned is not None
            and (row.external_ref, row.locale, row.name) not in reviewed_aliases
            and is_alias_of_another_kind(cleaned, row.kind, team_and_place_forms)
        ):
            cleaned, action, reason = None, "REFUSED", "name of another kind of entity, or award words"
        if (
            cleaned is not None
            and (row.external_ref, row.locale, row.name) not in reviewed_aliases
            and has_brackets_left_in_person_alias(cleaned, row.kind)
        ):
            cleaned, action, reason = None, "REFUSED", "brackets left inside a person's alias"
        if action:
            note(row, cleaned, action, reason)
        if cleaned is not None and cleaned not in known_aliases:
            known_aliases.append(cleaned)
    for override in alias_overrides:
        if override.external_ref in kind_of:
            known = aliases[override.external_ref][override.locale]
            if override.name not in known:
                known.append(override.name)

    for (external_ref, locale), name in raw_labels.items():
        kind = kind_of[external_ref]
        row = NameRow(external_ref, kind, locale, name, "LABEL")
        override = label_overrides.get((external_ref, locale))
        if override is not None:
            if override != name:
                note(row, override, "OVERRIDDEN", "kb_overrides/names.csv")
            result.labels.setdefault(external_ref, {})[locale] = override
            continue
        cleaned, action, reason = clean_one_name(name, kind, locale)
        if cleaned is None:
            fallback = next(iter(aliases[external_ref][locale]), None)
            if fallback is not None:
                aliases[external_ref][locale].remove(fallback)
                cleaned, action = fallback, "REPLACED_BY_ALIAS"
        if action:
            note(row, cleaned, action, reason)
        if cleaned is not None:
            result.labels.setdefault(external_ref, {})[locale] = cleaned
    for (external_ref, locale), name in label_overrides.items():
        if external_ref in kind_of and (external_ref, locale) not in raw_labels:
            result.labels.setdefault(external_ref, {})[locale] = name

    for external_ref, labels in result.labels.items():
        label = labels.get("ar")
        if label is None or label_overrides.get((external_ref, "ar")) == label:
            continue
        reasons = suspicious_label_reasons(label, kind_of[external_ref], "ar", labels.get("en"))
        if reasons:
            row = NameRow(external_ref, kind_of[external_ref], "ar", label, "LABEL")
            note(row, label, "REVIEW", " ".join(reasons))
    result.aliases = {ref: dict(by_locale) for ref, by_locale in aliases.items()}
    return result


def load_name_overrides(path: Path = NAME_OVERRIDES_FILE) -> list[NameOverride]:
    if not path.exists():
        return []
    with path.open(encoding="utf-8", newline="") as file:
        return [
            NameOverride(row["external_ref"], row["locale"], row["name"], row["name_kind"])
            for row in csv.DictReader(file)
        ]


def load_clean_entity_names(
    connection: psycopg.Connection, overrides_file: Path = NAME_OVERRIDES_FILE
) -> EntityNames:
    """Every entity's English and Arabic names, cleaned (aliases in name order, as the catalog lists them)."""
    rows = [
        NameRow(*row)
        for row in connection.execute(
            """SELECT n.external_ref, e.kind, n.locale, n.name, n.name_kind
               FROM core.entity_name n JOIN core.entity e USING (external_ref)
               WHERE n.locale IN ('en', 'ar')
               ORDER BY n.external_ref, n.locale, n.name_kind DESC, n.name"""
        )
    ]
    return clean_entity_names(rows, load_name_overrides(overrides_file))


def write_name_review_file(
    fixes: Iterable[NameFix], locale: str, out_file: Path, popularity_of: Mapping[str, int] | None = None
) -> dict[str, int]:
    """Write the fixes of one locale (most popular entity first) to a CSV; returns the count per action."""
    popularity_of = popularity_of or {}
    rows = sorted(
        (fix for fix in fixes if fix.locale == locale),
        key=lambda fix: (
            -popularity_of.get(fix.external_ref, 0),
            fix.external_ref,
            fix.name_kind,
            fix.original,
        ),
    )
    out_file.parent.mkdir(parents=True, exist_ok=True)
    counts: dict[str, int] = defaultdict(int)
    with out_file.open("w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(
            ["external_ref", "kind", "popularity", "name_kind", "original", "cleaned", "action", "reason"]
        )
        for fix in rows:
            counts[f"{fix.name_kind} {fix.action}"] += 1
            writer.writerow(
                [
                    fix.external_ref,
                    fix.kind,
                    popularity_of.get(fix.external_ref, ""),
                    fix.name_kind,
                    fix.original,
                    fix.cleaned,
                    fix.action,
                    fix.reason,
                ]
            )
    return dict(counts)
