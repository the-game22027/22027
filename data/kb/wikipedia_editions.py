"""Which Wikipedia language editions have an article about each player (cached SPARQL), for the fame rule (fame.py).

`core.entity.sitelinks` counts every edition, and some players reach the fame floor through bot or mass-created stubs
on small editions (Percy Liza: 82 sitelinks, most on editions such as Volapük, Cheyenne or Jamaican Patois, and none
on Swedish, Finnish, Hebrew or Hungarian). Counting only well-established editions removes that inflation.
"""

from kb.ingest import split_into_batches
from kb.wikidata import WikidataClient, external_ref_from_qid, qid_from_uri, values_block

_WIKIPEDIA_HOST_SUFFIX = ".wikipedia.org/"


def edition_code_of_site(site_url: str) -> str | None:
    """`https://ar.wikipedia.org/` -> `ar`; None for a sister project (Wikiquote, Commons...)."""
    host = site_url.removeprefix("https://").removeprefix("http://")
    if not host.endswith(_WIKIPEDIA_HOST_SUFFIX):
        return None
    return host.removesuffix(_WIKIPEDIA_HOST_SUFFIX)


def fetch_wikipedia_editions(client: WikidataClient, player_refs: list[str]) -> dict[str, frozenset[str]]:
    """Player ref -> the Wikipedia edition codes with an article about him (players without any are absent)."""
    editions: dict[str, set[str]] = {}
    qids = sorted(ref.removeprefix("wikidata:") for ref in player_refs)
    for batch in split_into_batches(qids, size=100):
        query = f"""SELECT ?player ?site WHERE {{
          {values_block("player", batch)}
          ?article schema:about ?player ; schema:isPartOf ?site .
        }}"""
        for row in client.select_rows(query):
            code = edition_code_of_site(row["site"])
            if code is not None:
                editions.setdefault(external_ref_from_qid(qid_from_uri(row["player"])), set()).add(code)
    return {ref: frozenset(codes) for ref, codes in editions.items()}
