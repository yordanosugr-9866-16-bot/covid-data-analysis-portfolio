# COVID-19 Power BI Dashboard — Build Guide (Part 4)

This is the data + instructions for building a Power BI version of the same COVID-19
analysis as the SQL, Excel, and Python parts of this project. Power BI Desktop is a
GUI app, so unlike the other three parts, you'll be building this one interactively —
but everything below is written so you're just following steps and pasting formulas,
not guessing.

## Files in this folder
- `dim_location.csv` — 210 rows: Location, Continent, Population
- `dim_date.csv` — 486 rows: Date, Year, Month, MonthName, Quarter, YearMonth
- `fact_covid.csv` — 81,060 rows: daily figures per country (cases, deaths, vaccinations)

This is a **star schema**: one fact table (the daily numbers) connected to two
dimension tables (location info, date info) that don't repeat inside the fact table.
This is the standard way to model data in Power BI — it's what makes filtering and
DAX measures fast and correct.

---

## Step 1 — Install Power BI Desktop
If you don't have it: search "Power BI Desktop" in the Microsoft Store (free), or
download from powerbi.microsoft.com/desktop. Windows only.

## Step 2 — Import the data
1. Open Power BI Desktop → **Get Data** → **Text/CSV**
2. Import all three files: `dim_location.csv`, `dim_date.csv`, `fact_covid.csv`
3. Click **Load** (not Transform, unless you want to preview first)

## Step 3 — Build the relationships
Go to the **Model** view (left sidebar, looks like connected boxes).

Power BI usually auto-detects these, but confirm/create manually if not:
- `fact_covid[Location]` → `dim_location[Location]` (many-to-one)
- `fact_covid[Date]` → `dim_date[Date]` (many-to-one)

Both relationship arrows should point **from fact_covid toward the dimension tables**.
If a relationship shows as dotted/inactive, double-click it and make sure "Make this
relationship active" is checked.

## Step 4 — Mark the date table (important, easy to skip)
Click `dim_date` table → **Table tools** ribbon → **Mark as date table** → select
`Date` as the date column. This unlocks proper time-intelligence functions later.

## Step 5 — Create the DAX measures
Go to **Report** view. Right-click `fact_covid` in the Fields pane → **New measure**.
Paste each of these one at a time (name is the part before the `=`):

```dax
Total Cases = SUM(fact_covid[NewCases])
```
```dax
Total Deaths = SUM(fact_covid[NewDeaths])
```
```dax
Global Death Rate = DIVIDE([Total Deaths], [Total Cases], 0)
```
```dax
Total Population = SUM(dim_location[Population])
```
```dax
Infection Rate = DIVIDE([Total Cases], [Total Population], 0)
```
```dax
Latest Fully Vaccinated % =
CALCULATE(
    AVERAGE(fact_covid[PeopleFullyVaccinatedPerHundred]),
    LASTNONBLANK(fact_covid[Date], 1)
)
```
```dax
Countries Tracked = DISTINCTCOUNT(fact_covid[Location])
```

A note on `Total Cases`/`Total Deaths`: these sum `NewCases`/`NewDeaths` rather than
taking `MAX(TotalCases)` — summing the daily new-case columns is the standard,
filter-safe way to do this in DAX, since `MAX` of a cumulative column breaks the
moment you filter by continent or date range (the same pitfall flagged in the SQL and
notebook parts of this project, just showing up differently here).

For **per-country** cumulative totals (e.g. in a table visual, one row per country),
add these instead — they explicitly ignore date filtering internally and take the max
cumulative value, which is what you actually want at the country-summary level:
```dax
Country Total Cases = CALCULATE(MAX(fact_covid[TotalCases]))
```
```dax
Country Total Deaths = CALCULATE(MAX(fact_covid[TotalDeaths]))
```

## Step 6 — Build the report page
Recreate the same four visuals as the Excel dashboard, now interactive:

1. **KPI cards** (Card visual) — drop in `Total Cases`, `Total Deaths`, `Global Death
   Rate`, `Countries Tracked`
2. **Line chart** — X axis: `dim_date[Date]`, Y axis: `Total Cases` and `Total Deaths`
   (this is where Power BI starts to earn its keep — add a **date range slicer** and
   the chart re-filters live)
3. **Bar chart** — X axis: `dim_location[Continent]`, Y axis: `Country Total Deaths`
   (summed at continent level — Power BI aggregates this correctly per the note above)
4. **Table or bar chart** — Top 10 by `Country Total Cases` or `Infection Rate`, sorted
   descending, filtered with a Top N filter on `dim_location[Location]`

## Step 7 — Add interactivity (the actual point of using Power BI over Excel)
- Add a **slicer** on `dim_location[Continent]` — clicking a continent filters every
  visual on the page simultaneously
- Add a **slicer** on `dim_date[YearMonth]` for a time filter
- Click any bar in the continent chart — everything else cross-filters automatically.
  This live cross-filtering is the main thing Power BI does that a static Excel
  dashboard can't.

## Step 8 — Publish (optional, but worth it for a portfolio link)
**File → Publish → Publish to Power BI** (requires a free Power BI account). This
gives you a shareable web link to the live dashboard — put that link directly in
your portfolio/resume alongside the GitHub repo.

## Step 9 — Save and add to the GitHub repo
Save as `covid_dashboard.pbix`. Note: `.pbix` files are binary and GitHub can't
render them inline (unlike the notebook) — anyone viewing the repo needs to download
and open it in Power BI Desktop, or you can link the published web version from
Step 8 instead, which is the better option if you publish it.

---

## Headline numbers to check your build against
Once built, your KPI cards should show:
- Total Cases: **150,574,977**
- Total Deaths: **3,180,206**
- Global Death Rate: **2.11%**
- Countries Tracked: **210**

These match the SQL, Excel, and notebook parts of this project exactly.
