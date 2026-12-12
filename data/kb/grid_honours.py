"""Honours a GRID column can ask for (games UX pass §11.2): the World Cup and the Ballon d'Or, with who won them
and their catalog lines. The catalog has no competitions from Wikidata, so these two lines are written here."""

import psycopg

from kb.catalog import name_words_of_entry, search_forms_of_entry
from kb.grids import GridHonour
from kb.radar_facts import load_ballon_dor_counts

WORLD_CUP_REF = "wikidata:Q19317"
BALLON_DOR_REF = "wikidata:Q166177"

# Named as a column title and after «كسب» / «won» in the app's sentence (games UX pass §11.1).
HONOUR_CATALOG_ENTRIES = (
    {
        "externalRef": WORLD_CUP_REF,
        "kind": "COMPETITION",
        "names": {"en": "World Cup", "ar": "كأس العالم"},
        "aliases": {"en": ["FIFA World Cup"], "ar": ["المونديال"]},
        "popularity": 1000,
    },
    {
        "externalRef": BALLON_DOR_REF,
        "kind": "COMPETITION",
        "names": {"en": "Ballon d'Or", "ar": "الكرة الذهبية"},
        "aliases": {"en": ["Golden Ball"], "ar": ["البالون دور"]},
        "popularity": 1000,
    },
)


def grid_honour_catalog_entries() -> list[dict]:
    """The two honours as catalog lines: names, aliases, search forms and name words (each word its own)."""
    entries = []
    for honour in HONOUR_CATALOG_ENTRIES:
        entry = {
            **honour,
            "names": dict(honour["names"]),
            "aliases": {k: list(v) for k, v in honour["aliases"].items()},
        }
        entry["search"] = search_forms_of_entry(entry)
        entry["nameWords"] = [{"form": word, "sharedBy": 1} for word in name_words_of_entry(entry)]
        entries.append(entry)
    return entries


def load_grid_honours(connection: psycopg.Connection) -> list[GridHonour]:
    """World Cup winners (Fjelstul squads and final lineups) and Ballon d'Or winners (curated table)."""
    # Imported here: kb.radar_data reads loaders from kb.bundle, which imports this module.
    from kb.radar_data import load_world_cup_facts

    return [
        GridHonour(WORLD_CUP_REF, load_world_cup_facts(connection).champion_refs),
        GridHonour(BALLON_DOR_REF, frozenset(load_ballon_dor_counts())),
    ]
