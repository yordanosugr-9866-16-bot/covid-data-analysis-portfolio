# COVID-19 Data Analysis - Portfolio Project

A three-part exploration of the Our World in Data COVID-19 dataset (2020-01-01 to
2021-04-30, 210 countries), using SQL, Excel, and Python - showing the same analysis
through three different toolsets, with headline numbers cross-checked across all three.

## Contents

| Folder | What it is | Skills shown |
|---|---|---|
| [`sql/`](./sql) | SQL exploration: 14 queries against a SQLite DB built from the raw data | Joins, CTEs, window functions, temp tables, views |
| [`excel/`](./excel) | A formula-driven Excel dashboard (KPI cards + 4 charts) | SUMIF/MAXIFS, RANK, INDEX/MATCH, pivot-style summaries |
| [`notebook/`](./notebook) | A pandas/matplotlib/seaborn notebook with narrative analysis | Data cleaning, EDA, visualization, critical interpretation |
| [`powerbi/`](./powerbi) | Star-schema data + a full build guide with DAX measures | Data modeling, DAX, interactive dashboards |

## Headline numbers (consistent across all three)
- Global cumulative cases: **150,574,977**
- Global cumulative deaths: **3,180,206**
- Global case-fatality rate: **2.11%**
- Highest continent death toll: **Europe (~1.02M)** - corrected from a naive `GROUP BY`
  that silently returns the wrong number on cumulative data (see the SQL and notebook
  write-ups for why)

## A data quirk worth knowing about
The source data includes pre-aggregated rollup rows (e.g. `location = "World"`,
`"Europe"`, `"European Union"`) where `continent` is blank. All three parts of this
project filter those out for country-level analysis, and build continent-level totals
up from country-level data rather than trusting a naive aggregate - this is called out
explicitly in each part, since it's an easy mistake to make with this dataset.

## Data source
[Our World in Data - COVID-19 dataset](https://ourworldindata.org/covid-deaths)

## Note on file sizes
`covid.db` (the SQLite database used for the SQL part) isn't included in this repo -
it's a ~50MB derived file, fully regenerable from `sql/covid_analysis.sql` plus the
source Excel files in `notebook/`. If you want it locally, see `sql/README.md` for how
it was built.
