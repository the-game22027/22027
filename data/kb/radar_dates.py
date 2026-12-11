"""Precise dates for the RADAR title count (08 §22.4): when each career spell started and ended, and when each
Champions League final was played. Pure apart from the two cached SPARQL loaders.

The knowledge base keeps spell years only (07 §4.2), so a transfer in the summer right after a final made that final
"uncertain" (Zidane joined Juventus in July 1996, after the May 1996 final Juventus won). Wikidata often stores the
day or the month of a spell's start and end; with the final's date that settles the season. A date with year
precision, or within `MARGIN_DAYS` of the final, settles nothing.
"""

from collections.abc import Mapping
from dataclasses import dataclass
from datetime import date, timedelta

from kb.ingest import split_into_batches
from kb.wikidata import WikidataClient, values_block

YEAR_PRECISION = 9
MONTH_PRECISION = 10
DAY_PRECISION = 11
# Season items' end dates can be a day off the final (time zones); a transfer this close to a final settles nothing.
MARGIN_DAYS = 3
CHAMPIONS_LEAGUE_QID = "Q18756"

BEFORE = "BEFORE"
AFTER = "AFTER"
UNKNOWN = "UNKNOWN"


@dataclass(frozen=True)
class PreciseDate:
    value: date
    precision: int  # MONTH_PRECISION or DAY_PRECISION; year precision is not kept


@dataclass(frozen=True)
class SpellDates:
    start: PreciseDate | None = None
    end: PreciseDate | None = None


def precise_date_of_wikidata_value(value: str | None, precision: str | None) -> PreciseDate | None:
    """'+2014-07-17T00:00:00Z' with precision 11 -> PreciseDate(2014-07-17, 11); year precision or junk -> None."""
    if not value or not precision or not precision.isdigit() or int(precision) < MONTH_PRECISION:
        return None
    text = value.lstrip("+")
    try:
        year, month, day = int(text[0:4]), int(text[5:7]), int(text[8:10])
        return PreciseDate(date(year, month, max(day, 1)), int(precision))
    except ValueError:
        return None


def position_relative_to_final(moment: PreciseDate | None, final_date: date | None) -> str:
    """BEFORE or AFTER the final when the dates settle it, else UNKNOWN."""
    if moment is None or final_date is None:
        return UNKNOWN
    if moment.precision >= DAY_PRECISION:
        if moment.value < final_date - timedelta(days=MARGIN_DAYS):
            return BEFORE
        if moment.value > final_date + timedelta(days=MARGIN_DAYS):
            return AFTER
        return UNKNOWN
    month, final_month = (moment.value.year, moment.value.month), (final_date.year, final_date.month)
    if month < final_month:
        return BEFORE
    if month > final_month:
        return AFTER
    return UNKNOWN


def fetch_spell_dates(client: WikidataClient, player_refs: list[str]) -> dict[str, SpellDates]:
    """Statement id -> the month- or day-precise start and end of that P54 spell (cached SPARQL)."""
    dates: dict[str, SpellDates] = {}
    qids = sorted(ref.removeprefix("wikidata:") for ref in player_refs)
    for batch in split_into_batches(qids):
        query = f"""SELECT ?statement ?start ?startPrecision ?end ?endPrecision WHERE {{
          {values_block("player", batch)}
          ?player p:P54 ?statement .
          OPTIONAL {{ ?statement pqv:P580 ?startValue .
                     ?startValue wikibase:timeValue ?start ; wikibase:timePrecision ?startPrecision }}
          OPTIONAL {{ ?statement pqv:P582 ?endValue .
                     ?endValue wikibase:timeValue ?end ; wikibase:timePrecision ?endPrecision }}
        }}"""
        for row in client.select_rows(query):
            start = precise_date_of_wikidata_value(row.get("start"), row.get("startPrecision"))
            end = precise_date_of_wikidata_value(row.get("end"), row.get("endPrecision"))
            if start is None and end is None:
                continue
            statement_id = row["statement"].rsplit("/", 1)[-1]
            known = dates.get(statement_id, SpellDates())
            dates[statement_id] = SpellDates(known.start or start, known.end or end)
    return dates


def fetch_ucl_final_dates(client: WikidataClient) -> dict[int, date]:
    """Final year -> date of the final: the end time (P582) of each season that has a winner (P1346)."""
    query = f"""SELECT ?end ?precision WHERE {{
      ?season wdt:P3450 wd:{CHAMPIONS_LEAGUE_QID} ; wdt:P1346 ?winner ; p:P582/psv:P582 ?endValue .
      ?endValue wikibase:timeValue ?end ; wikibase:timePrecision ?precision .
    }}"""
    finals: dict[int, date] = {}
    for row in client.select_rows(query):
        moment = precise_date_of_wikidata_value(row.get("end"), row.get("precision"))
        if moment is not None and moment.precision >= DAY_PRECISION:
            finals[moment.value.year] = moment.value
    return finals


def final_dates_with_lineup_matches(
    wikidata_dates: Mapping[int, date], match_dates: Mapping[int, date]
) -> dict[int, date]:
    """Our final matches' own dates win over the season items' end dates."""
    return {**wikidata_dates, **match_dates}
