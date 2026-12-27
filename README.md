# How did WNBA shot selection change from 2002 to 2025?

## Run and verify the public analysis

Install R 4.5.3 and [Quarto](https://quarto.org). Download and unpack the repository, open a terminal in its root and run:

```sh
Rscript --vanilla run_all.R
```

The first run needs internet access for missing R packages. Source builds may require compilers and system libraries (see the [Linux setup](.github/workflows/reproduce.yml)). The script checks versions against [renv.lock](renv.lock), restores missing or mismatched packages to a separate user cache, and checks the published estimates. It writes HTML reports, charts and session information into a fresh `run-*` directory. Keep that folder together to view the reports and exclude it from commits.

[GitHub Actions](https://github.com/BrendanPeeryAnalytics/wnba-shot-selection/actions/workflows/reproduce.yml) runs the same command on pushes and pull requests. This check covers the public inputs below. Optional private inputs and live data collection are outside the check.

## Reproduce the full workflow

[Original sampling workflow](reports/sampling-study.qmd) · [Play-by-play processing](scripts/play-by-play.R) · [Two-export check](scripts/rebuild.R)

Install dplyr, ggplot2, knitr, ragg, readxl and writexl for the sampling report. In the repository directory run:

    quarto render reports/sampling-study.qmd --to html

This edition starts with data/zones.csv instead of a machine-specific Excel path. It preserves the season selection, random seed, sampling calculations, interval and original visualization. It does not require the two large exports.

For the optional raw workflow, install tidyverse, readxl, writexl and wehoop, then run `Rscript scripts/play-by-play.R`. With WNBA_SHOTS set to the original local wnba_shots_all_2002_2025.csv, the script reclassifies the saved plays without a download. Otherwise it requests fresh play-by-play data, which may change. Compare refresh/summary.csv with data/zones.csv before adopting any update. The local replay matched all 120 season-zone counts and makes. The original coordinate-based shooting-team label is a heuristic and is not used for league totals. Interactive runs also export Excel workbooks.

## Project overview

**Brendan Peery** · Sports analytics · R, Quarto and Tableau

The share of recorded attempts taken from three rose **12.2 percentage points** between 2002 and 2025. Shooting accuracy from three was nearly the same at the two endpoints. The biggest change was how often players took the shot.

![Three-point share fell from 26.2% in 2012 to 21.3% in 2013, then climbed to 34.8% by 2025.](figures/trend.png)

| Season | Field goal attempts | Threes attempted | Share of attempts | Threes made | Accuracy from three |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2002 | 30,711 | 6,942 | 22.6% | 2,364 | 34.1% |
| 2025 | 42,193 | 14,688 | 34.8% | 4,957 | 33.7% |

[Explore the related Tableau story](https://public.tableau.com/views/WNBA_Project_Brendan_17762887695870/Story1) · WNBA_Project_Brendan, published on Tableau Public under Ryan Morrow's account. The workbook includes a shot map and a comparison of shot distributions in 2002 and 2025.

## What does an average season look like?

I treated the 24 seasons as a finite population and drew a simple random sample of 12 without replacement. Each season contributes one percentage, so a longer schedule carries the same weight as a shorter one.

| Measure | Result |
| --- | ---: |
| Sample estimate of average annual share | 25.98% |
| Standard error with finite population correction | 0.82 percentage points |
| Approximate 95% t interval | 24.18% to 27.78% |
| Known average across all 24 seasons | 25.67% |
| Share across all 734,664 attempts pooled together | 25.85% |

The sample estimate was 0.31 percentage points above the known annual mean. The interval illustrates uncertainty from sampling seasons. It does not measure missing plays, classification errors or future seasons.

## Reproduce the results

Download the repository and run the following in R from its root directory.

```r
source("scripts/analysis.R")
annual
annual[picked, ]
```

[scripts/analysis.R](scripts/analysis.R) uses base R and optionally ragg for drawing. It reproduces the chart, calculated rates and sampling exercise with seed 281. Render [reports/report.qmd](reports/report.qmd) with Quarto and knitr for the year-by-year table.

## Data and checks

The original R workflow used wehoop play-by-play data for 2002–2025, filtered shooting plays and excluded free throws. It identified threes from play descriptions and used court coordinates to separate corner threes. The saved exports include regular season and postseason records. Changes in coverage, event descriptions and location coding can affect comparisons. These are estimates from the recorded plays, without an independent reconciliation against official league totals.

The two shot files contain complementary fields for the same attempts. [scripts/rebuild.R](scripts/rebuild.R) checks game, season, play description, shot value, outcome and zone in row order before pairing player names with the enriched export. Stacking the files would double the total. This optional audit requires data.table and both original CSVs in the directory specified by WNBA_DIR. The exact Tableau join configuration was not reconstructed.

[data/zones.csv](data/zones.csv) contains one row per season and shot zone, with counts of attempts and makes. All 120 rows matched the original Excel summary on both counts. The analysis adds Corner 3 and Above-the-Break 3 attempts, then divides by all attempts for that season. Accuracy instead divides made threes by attempted threes.

Original R and sampling project by Brendan Peery. This portfolio version includes AI-assisted refactoring, validation, chart design and documentation.

The [data dictionary](data/README.md) describes fields, coverage, classification and limitations. From the repository root, the optional two-export audit can be run with `WNBA_DIR` set to the directory containing both local CSVs and `Rscript scripts/rebuild.R`. It writes `refresh/zones.csv` for comparison with the frozen `data/zones.csv`; it does not overwrite the frozen input. Neither large export is required for the public run or included in this repository.
