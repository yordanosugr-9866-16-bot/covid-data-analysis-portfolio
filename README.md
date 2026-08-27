# COVID-19 Global Health Data Analysis

[![SQL](https://img.shields.io/badge/SQL-SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](./covid-portfolio-project/sql/covid_analysis.sql)
[![Python](https://img.shields.io/badge/Python-pandas%20%7C%20matplotlib-3776AB?style=for-the-badge&logo=python&logoColor=white)](./covid-portfolio-project/notebook/covid_analysis_notebook.ipynb)
[![Excel](https://img.shields.io/badge/Excel-Dashboard%20%26%20Formulas-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)](./covid-portfolio-project/excel/COVID_Excel_Dashboard.xlsx)
[![Power BI](https://img.shields.io/badge/Power_BI-Star%20Schema%20%26%20DAX-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](./covid-portfolio-project/powerbi/covid_dashboard.pbix)
[![Data](https://img.shields.io/badge/Source-Our%20World%20in%20Data-107C41?style=for-the-badge)](https://ourworldindata.org/covid-deaths)

An end-to-end data analysis portfolio project investigating global COVID-19 progression, mortality metrics, and early vaccination rollout across 210+ countries and territories from January 1, 2020 through April 30, 2021. 

The project executes a unified analytical pipeline across four core data tools (SQL, Python, Excel, and Power BI), cross-validating all core KPIs and data structures across each platform.

---

## Verified Headline Metrics

All metrics were computed independently and verified for 100% consistency across SQL queries, the Python notebook, the Excel dashboard, and Power BI DAX measures:

| Metric | Verified Value | Analytical Context |
| :--- | :--- | :--- |
| **Global Cumulative Cases** | **150,574,977** | Total confirmed cases across all reported countries |
| **Global Cumulative Deaths** | **3,180,206** | Total confirmed fatalities across all reported countries |
| **Global Case Fatality Rate (CFR)** | **2.11%** | Calculated as `(Total Deaths / Total Cases) * 100` |
| **Leading Continent by Fatalities** | **Europe (~1.02M)** | Verified via country-level rollup to prevent aggregate distortion |
| **Highest Infection Rate (Per Capita)** | **Andorra (17.1%)** | Followed by Montenegro (15.5%) and Czechia (15.2%) |
| **Highest Absolute Death Toll** | **United States (576,232)** | Followed by Brazil (403,781) and Mexico (216,907) |

---

## Data Architecture and Integrity

### Data Source
* **Provider:** Our World in Data (OWID) COVID-19 Dataset
* **Time Horizon:** January 1, 2020 through April 30, 2021
* **Scope:** 210+ countries, 81,000+ daily observations
* **Entities:** `CovidDeaths` (cases, deaths, population) and `CovidVaccinations` (testing, doses, vaccination rates)

### Handling Data Anomalies
1. **Pre-aggregated Rollup Records:** The raw dataset includes summary rows where `continent` is `NULL` (such as `location = 'World'`, `'Europe'`, `'European Union'`, `'International'`). All country-level queries strictly enforce `WHERE continent IS NOT NULL` to eliminate double-counting.
2. **Continent Aggregation Integrity:** A naive `GROUP BY continent` paired with `MAX(total_deaths)` on cumulative data returns only the single highest-reporting country rather than the continental sum. This project resolves this by calculating each country's maximum cumulative total within a CTE first, then aggregating those country totals per continent. This correctly identifies Europe as the leading continent (~1.02M deaths), followed by North America (~848K).

---

## Repository Structure

```text
covid-data-analysis-portfolio/
├── README.md                           # Main project documentation
└── covid-portfolio-project/
    ├── excel/
    │   └── COVID_Excel_Dashboard.xlsx  # Formula-driven KPI cards, trend charts, rankings
    ├── notebook/
    │   ├── covid_analysis_notebook.ipynb # Exploratory data analysis, time-series, charts
    │   ├── CovidDeaths.xlsx            # Cleaned source data: cases and deaths
    │   ├── CovidVaccinations.xlsx      # Cleaned source data: testing and vaccinations
    │   └── chart_*.png                 # Exported visualization figures
    ├── powerbi/
    │   ├── covid_dashboard.pbix        # Interactive Power BI report file
    │   ├── dim_date.csv                # Date dimension table
    │   ├── dim_location.csv            # Location dimension table
    │   └── fact_covid.csv              # Daily observations fact table
    └── sql/
        └── covid_analysis.sql          # 14 structured SQL exploration scripts
```

---

## Technical Implementations

### 1. Advanced SQL Analysis (`sql/covid_analysis.sql`)
* **Database Engine:** SQLite / ANSI SQL Compatible
* **Techniques Demonstrated:**
  * **Window Functions:** Calculating running vaccination totals partitioned by location and ordered by date (`SUM(v.new_vaccinations) OVER (PARTITION BY d.location ORDER BY d.date)`)
  * **Common Table Expressions (CTEs):** Multi-step transformations tracking rolling population coverage
  * **Database Views:** Creating modular reporting views (`vw_pop_vs_vac`)
  * **Composite Joins:** Joining `CovidDeaths` and `CovidVaccinations` on `location` and `date`

### 2. Interactive Excel Dashboard (`excel/`)
* **File:** `COVID_Excel_Dashboard.xlsx`
* **Features:**
  * Dynamic KPI cards displaying Global Cases, Deaths, Fatality Rate, and Countries Tracked
  * Multi-series time-trend charts tracking daily new cases and deaths
  * Dynamic ranking tables powered by `INDEX/MATCH`, `RANK.EQ`, `SUMIFS`, and `MAXIFS`
  * Clean layout structure with full formula-driven calculation integrity

### 3. Python Data Analysis (`notebook/`)
* **Environment:** Python 3.9+, pandas, matplotlib, seaborn, Jupyter
* **Deliverables:**
  * `covid_analysis_notebook.ipynb`: In-depth exploratory data analysis with inline visual figures
  * Time-series modeling of global contagion waves and early vaccination rollout curves
  * Methodological evaluation of vaccination coverage versus mortality, documenting why causal claims were premature during early 2021 rollout phases

### 4. Power BI Star Schema Model (`powerbi/`)
* **Model Design:** Star Schema with 1 Fact Table (`fact_covid`) connected to 2 Dimension Tables (`dim_location`, `dim_date`)
* **Core DAX Measures:**
  * `Total Cases = SUM(fact_covid[NewCases])`
  * `Total Deaths = SUM(fact_covid[NewDeaths])`
  * `Global Death Rate = DIVIDE([Total Deaths], [Total Cases], 0)`
  * `Infection Rate = DIVIDE([Total Cases], [Total Population], 0)`
  * `Latest Fully Vaccinated % = CALCULATE(AVERAGE(fact_covid[PeopleFullyVaccinatedPerHundred]), LASTNONBLANK(fact_covid[Date], 1))`

---

## Key Analytical Insights

1. **Infection Saturation vs. Total Magnitude:** Per capita infection rates peaked in dense European territories (Andorra at 17.1%, Montenegro at 15.5%), whereas absolute casualty volumes were concentrated in high-population nations (United States, Brazil, Mexico, India).
2. **Early Vaccination Disparities:** By April 2021, small-population early-access territories (Gibraltar at 97.5%, Seychelles at 60.2%, Israel at 58.8%) led global coverage, while large economies like the US reached 30.3% and developing nations were in early rollout stages.
3. **Fatality Rate Stabilization:** The global case fatality rate stabilized toward a 2.11% global average by spring 2021 following early 2020 testing constraints.

---

## Getting Started

### Clone Repository
```bash
git clone https://github.com/yordanos-ketema/covid-data-analysis-portfolio.git
cd covid-data-analysis-portfolio
```

### Run SQL Queries
Import `covid-portfolio-project/notebook/CovidDeaths.xlsx` and `CovidVaccinations.xlsx` into your SQL database (SQLite, PostgreSQL, MySQL) and run `covid-portfolio-project/sql/covid_analysis.sql`.

### Run Python Notebook
```bash
cd covid-portfolio-project/notebook
pip install pandas matplotlib seaborn openpyxl jupyter
jupyter notebook covid_analysis_notebook.ipynb
```

---

## Author
* **Yordanos Ketema**
* **Portfolio:** [yordanos-ketema.github.io](https://yordanos-ketema.github.io)
* **GitHub:** [@yordanos-ketema](https://github.com/yordanos-ketema)
