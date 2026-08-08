# COVID-19 Data Exploration — SQL Portfolio Project

**Data source:** Our World in Data (OWID), via `CovidDeaths` and `CovidVaccinations`
**Coverage:** 2020-01-01 through 2021-04-30, 219 countries/territories
**Tools:** SQL (SQLite), joins, CTEs, window functions, temp tables, views

## Files
- `covid_analysis.sql` — the full set of exploration queries, in order, with comments
- `covid.db` — SQLite database with both tables loaded, ready to query
- This README — write-up of the approach and headline findings

## Approach

The two source files share a `location` + `date` key, so they're queried as separate
tables and joined where needed (mirroring how you'd work with two tables in a real
warehouse, e.g. a `deaths` fact table and a `testing/vaccinations` fact table).

One important data quirk: OWID includes pre-aggregated rollup rows where `continent`
is `NULL` and `location` is a continent name (or `World`, `European Union`,
`International`). All country-level queries filter with `WHERE continent IS NOT NULL`
to avoid double-counting; continent-level queries are built up from country totals
directly rather than trusting the rollup rows (see query #6's comment for why a naive
`GROUP BY continent` is misleading here — a nice thing to point out in an interview,
since it shows you check your own numbers rather than just trusting `GROUP BY`).

The query file walks through, in increasing complexity:
1. Basic filtering and sorting
2. Case fatality rate (deaths / cases) over time, by country
3. % of population infected, by country
4. Countries ranked by infection rate and by death count
5. Continent-level rollups (with the correction above)
6. Global daily and cumulative totals
7. A join across both tables with a **window function** (running total of vaccinations)
8. The same logic wrapped in a **CTE**, a **temp table**, and a **view** — three ways
   of doing the same calculation, useful for showing you know when to reach for each
9. Leaderboard of vaccination rollout by country as of the last date recorded

## Headline findings (as of 2021-04-30, the last date in the data)

- **Global**: ~150.6 million cumulative cases, ~3.18 million cumulative deaths
  → a global case fatality rate of **2.11%**.
- **Highest infection rate relative to population**: Andorra (17.1% of its population
  infected), followed by Montenegro (15.5%) and Czechia (15.2%). Small, densely
  reported countries dominate this list — worth flagging that population size distorts
  per-capita rankings for very small nations.
- **Highest absolute death toll**: United States (576,232), Brazil (403,781), Mexico
  (216,907), India (211,853), United Kingdom (127,775).
- **Continent death totals** (corrected for the rollup quirk above): Europe leads with
  ~1.02M deaths, ahead of North America (~848K) and South America (~672K) — this
  ordering flips versus a naive query, which is exactly the kind of check worth
  narrating in an interview.
- **Vaccination rollout leaders** (fully vaccinated % of population, as of each
  country's latest reported date): Gibraltar (97.5%), Seychelles (60.2%), Israel
  (58.8%) — all small/early-access populations, well ahead of larger countries like
  the US (30.3%) at the same point in the timeline.

## Suggested next steps
This is deliverable 1 of 3 in the plan we discussed:
1. ✅ SQL exploration (this)
2. Excel dashboard (pivot tables + charts, built from the same tables)
3. Python/pandas notebook with visualizations, for a polished GitHub write-up

Let me know when you're ready to move to the Excel dashboard.
