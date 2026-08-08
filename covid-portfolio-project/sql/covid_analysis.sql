/* =========================================================================
   COVID-19 DATA EXPLORATION
   Source: Our World in Data (OWID) — CovidDeaths & CovidVaccinations
   Coverage: 2020-01-01 to 2021-04-30
   Tables: CovidDeaths, CovidVaccinations (joined on location + date)

   NOTE ON THE DATA:
   Rows where continent IS NULL are OWID's pre-aggregated rollups
   (location = 'World', 'Europe', 'Asia', 'European Union', 'International',
   etc). For COUNTRY-level analysis, always filter WHERE continent IS NOT NULL.
   For CONTINENT-level analysis, use the continent field directly on rows
   where continent IS NOT NULL and GROUP BY continent (do not use the
   pre-aggregated rollup rows, since 'European Union' overlaps 'Europe').
   ========================================================================= */


-- 1. BASIC LOOK: country-level rows we'll be working with
SELECT location, date, population, total_cases, new_cases, total_deaths
FROM CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- 2. TOTAL CASES vs TOTAL DEATHS
-- Likelihood of dying if you contract covid in a given country
SELECT
    location,
    date,
    total_cases,
    total_deaths,
    ROUND(100.0 * total_deaths / NULLIF(total_cases, 0), 2) AS death_percentage
FROM CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- 3. TOTAL CASES vs POPULATION
-- What percentage of population has been infected
SELECT
    location,
    date,
    population,
    total_cases,
    ROUND(100.0 * total_cases / NULLIF(population, 0), 4) AS pct_population_infected
FROM CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- 4. COUNTRIES WITH HIGHEST INFECTION RATE relative to population
SELECT
    location,
    population,
    MAX(total_cases) AS highest_infection_count,
    ROUND(100.0 * MAX(total_cases) / NULLIF(population, 0), 2) AS pct_population_infected
FROM CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY pct_population_infected DESC
LIMIT 20;


-- 5. COUNTRIES WITH HIGHEST DEATH COUNT per population
SELECT
    location,
    population,
    MAX(CAST(total_deaths AS INT)) AS total_death_count,
    ROUND(100.0 * MAX(total_deaths) / NULLIF(population, 0), 4) AS pct_population_died
FROM CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY total_death_count DESC
LIMIT 20;


-- 6. BREAKING THINGS DOWN BY CONTINENT
-- Continents with the highest death count
--
-- CAUTION: GROUP BY continent + MAX(total_deaths) does NOT sum the continent —
-- total_deaths is cumulative per COUNTRY, so MAX() grouped by continent just
-- returns whichever single country peaked highest (e.g. "North America" would
-- silently just report the US's number). To get a true continent total, first
-- take each country's own max (its final cumulative count), then sum those.
WITH country_totals AS (
    SELECT continent, location, MAX(CAST(total_deaths AS INT)) AS country_deaths
    FROM CovidDeaths
    WHERE continent IS NOT NULL
    GROUP BY continent, location
)
SELECT
    continent,
    SUM(country_deaths) AS total_death_count
FROM country_totals
GROUP BY continent
ORDER BY total_death_count DESC;


-- 7. GLOBAL NUMBERS (aggregated across all countries, day by day)
SELECT
    date,
    SUM(new_cases) AS global_new_cases,
    SUM(new_deaths) AS global_new_deaths,
    ROUND(100.0 * SUM(new_deaths) / NULLIF(SUM(new_cases), 0), 2) AS global_death_pct
FROM CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date;


-- 7b. GLOBAL TOTALS (single summary row)
SELECT
    SUM(new_cases) AS total_global_cases,
    SUM(new_deaths) AS total_global_deaths,
    ROUND(100.0 * SUM(new_deaths) / NULLIF(SUM(new_cases), 0), 2) AS global_death_pct
FROM CovidDeaths
WHERE continent IS NOT NULL;


-- 8. JOIN DEATHS + VACCINATIONS
-- Rolling count of people vaccinated per country over time (window function)
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) OVER (
        PARTITION BY d.location ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM CovidDeaths d
JOIN CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY d.location, d.date;


-- 9. USE A CTE to calculate rolling vaccination % of population
WITH pop_vs_vac AS (
    SELECT
        d.continent,
        d.location,
        d.date,
        d.population,
        v.new_vaccinations,
        SUM(v.new_vaccinations) OVER (
            PARTITION BY d.location ORDER BY d.date
        ) AS rolling_people_vaccinated
    FROM CovidDeaths d
    JOIN CovidVaccinations v
        ON d.location = v.location
       AND d.date = v.date
    WHERE d.continent IS NOT NULL
)
SELECT
    *,
    ROUND(100.0 * rolling_people_vaccinated / NULLIF(population, 0), 2) AS pct_population_vaccinated
FROM pop_vs_vac
ORDER BY location, date;


-- 10. TEMP TABLE version of the same calc (alternative to the CTE, useful if
-- you need to reference the result multiple times or add an index)
DROP TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TABLE PercentPopulationVaccinated (
    continent TEXT,
    location TEXT,
    date TEXT,
    population REAL,
    new_vaccinations REAL,
    rolling_people_vaccinated REAL
);

INSERT INTO PercentPopulationVaccinated
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) OVER (
        PARTITION BY d.location ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM CovidDeaths d
JOIN CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL;

SELECT
    *,
    ROUND(100.0 * rolling_people_vaccinated / NULLIF(population, 0), 2) AS pct_population_vaccinated
FROM PercentPopulationVaccinated
ORDER BY location, date;


-- 11. CREATE VIEW to store data for later visualization (e.g. Tableau/Power BI/Excel)
DROP VIEW IF EXISTS vw_PercentPopulationVaccinated;

CREATE VIEW vw_PercentPopulationVaccinated AS
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) OVER (
        PARTITION BY d.location ORDER BY d.date
    ) AS rolling_people_vaccinated
FROM CovidDeaths d
JOIN CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL;

SELECT * FROM vw_PercentPopulationVaccinated ORDER BY location, date;


-- 12. WHICH COUNTRIES ARE LEADING IN VACCINATION RATE (as of last date recorded per country)
WITH latest AS (
    SELECT location, MAX(date) AS max_date
    FROM CovidVaccinations
    WHERE people_fully_vaccinated_per_hundred IS NOT NULL
    GROUP BY location
)
SELECT
    d.location,
    v.date,
    v.people_fully_vaccinated_per_hundred
FROM CovidVaccinations v
JOIN latest l
    ON v.location = l.location AND v.date = l.max_date
JOIN CovidDeaths d
    ON d.location = v.location AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY v.people_fully_vaccinated_per_hundred DESC
LIMIT 20;
