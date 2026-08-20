# COVID-19 Analysis - Python Notebook (Part 3 of 3)

**Data source:** Our World in Data (OWID)
**Coverage:** 2020-01-01 to 2021-04-30, 210 countries

## Files
- `covid_analysis_final.ipynb` - the notebook, fully executed (all charts and outputs saved inline). Open in Jupyter, VS Code, or GitHub (renders natively).
- `covid_analysis.html` - static HTML export, viewable in any browser with no setup.
- `CovidDeaths.xlsx`, `CovidVaccinations.xlsx` - source data, so the notebook runs standalone if you clone/download the folder.
- `chart_*.png` - the individual chart images, if you want them outside the notebook (e.g. for a blog post or slides).

## What's inside
1. Data loading & cleaning (handling OWID's continent/world rollup rows)
2. Global daily trend - cases, deaths, and case-fatality rate over time
3. Country rankings - infection rate vs. absolute death toll (and why they tell different stories)
4. Continent comparison - including a fix for a common `groupby` pitfall on cumulative data
5. Vaccine rollout trajectory for the leading countries
6. A deliberately cautious look at vaccination-rate vs. death-rate correlation, and why it's misleading this early
7. Key takeaways

## How this fits the full project
This is part 3 of a 3-part portfolio project:
1. **SQL exploration** - `covid_analysis.sql` + `covid.db` (joins, CTEs, window functions, views)
2. **Excel dashboard** - `COVID_Excel_Dashboard.xlsx` (formula-driven pivot-style summaries + charts)
3. **This notebook** - pandas analysis with matplotlib/seaborn visualizations and narrative

All three pull from the same source data, and the headline numbers match across all of them:
global total cases (150,574,977), global total deaths (3,180,206), global case-fatality rate (2.11%),
and the corrected continent-level death totals (Europe leading at ~1.02M).

## To publish on GitHub
- Put all files in one repo folder; the notebook's relative paths (`CovidDeaths.xlsx`, `CovidVaccinations.xlsx`) will just work.
- GitHub renders `.ipynb` files natively, so the charts show up in the repo view without anyone needing to run it.
- Consider adding the SQL and Excel files from parts 1-2 to the same repo for one unified portfolio piece.
