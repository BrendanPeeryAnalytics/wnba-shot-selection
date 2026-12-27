# WNBA season-zone data dictionary

`zones.csv` is the frozen public aggregate used by both reports. One row is a season and shot zone; 120 rows cover five zones in each of 24 seasons, 2002–2025 inclusive. The file sums to 734,664 recorded field-goal attempts and 317,307 makes. Free throws are excluded. Recorded regular-season and postseason plays are included.

## Fields

| Field | Type | Unit | Definition |
|---|---|---|---|
| `season` | integer | season year | WNBA season, 2002–2025 inclusive. |
| `zone` | character | category | Project-assigned shot zone; see definitions below. |
| `attempts` | integer | recorded attempts | Number of shooting plays in the season-zone group. |
| `made` | integer | recorded makes | Number of those attempts classified as made; between zero and `attempts`. |

The season-zone key is unique; every season has five rows. The frozen file has zero missing values in each field. This does not establish that the underlying play-by-play has complete coverage or error-free coordinates.

## Zone classification

The original processing script first identifies three-point attempts from play description text and uses court coordinates for corners. `Corner 3` is a three with absolute `coordinate_y` at least 22; other threes are `Above-the-Break 3`. For non-threes, play types matching layup, finger roll, tip shot, putback or alley oop are `At Rim`; hook, floating or driving types are `Paint`; remaining two-point shots are `Mid-Range`. These are the script's ordered heuristics, not an independent official zone standard. The fallback `Other` category is not present in this aggregate. Missing or inconsistent descriptions and coordinates can affect classification.

## Sources and aggregation

The original workflow used WNBA play-by-play retrieved with [wehoop](https://github.com/sportsdataverse/wehoop). The saved shot exports underpin this frozen summary; their precise upstream extract version and retrieval date are not recorded here. Live retrieval can change and is not part of the public reproducibility check. `scripts/play-by-play.R` filters shooting plays, excludes free throws, classifies value, outcome and zone, and groups by season and zone. Counts of attempts and makes were checked against the original Excel summary for all 120 rows.

The two original large CSV exports cover the same attempts with complementary fields. `scripts/rebuild.R` checks equal row counts and alignment of game, season, description, value, outcome and zone before borrowing player names from the first export into the enriched second export. It aggregates the second, not both: stacking would double-count. The exact Tableau join was not reconstructed. The raw exports are not distributed here. The optional audit writes `refresh/zones.csv` for comparison and does not replace the frozen file.

## Derived measures and limitations

For each season, three-point share is 100 times attempts in Corner 3 plus Above-the-Break 3 divided by all recorded attempts. Three-point accuracy is 100 times makes in those zones divided by their attempts. The sampling study treats the 24 seasons as a finite population and samples 12 seasons without replacement using seed 281. Its mean weights seasons equally and its t interval uses a finite-population correction; the pooled share instead weights attempts equally. The interval represents season-sampling uncertainty, not missing plays, misclassification or uncertainty about future seasons. Coverage, descriptions, coordinates and schedule lengths vary; these counts have not been independently reconciled to official league totals.

Frozen `zones.csv` SHA-256: `4fc5dc72c046ec7bb0c9ae58de373911ecab313a279eb95d6c771a8bc22323bc`. Source availability and attribution do not by themselves settle redistribution rights; review upstream terms for any reuse or redistribution. No license is asserted here.
