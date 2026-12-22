-- Context: Builds the Vancouver Land Value Index (docs/vancouver-land-value-index.md). Runs in DuckDB.
-- Input/Output: Reads the City of Vancouver Property Tax Report export (2020-2026) and writes the 28-row index table behind the Tableau dashboard.
-- Constraints: Matches each property to its own 2020 record by folio; a property counts only when its land value is above zero in both years.

-- 1. Load the export: one row per property (folio) per roll year.
CREATE TABLE tax AS SELECT * FROM 'property-tax-report.csv';
SELECT COUNT(*) FROM tax;                          -- 1,553,830 records

-- 2. Look at the data: a few rows, records per year, zoning classes in the base year.
SELECT * FROM tax LIMIT 5;
SELECT report_year, COUNT(*) AS records FROM tax GROUP BY report_year ORDER BY report_year;
SELECT zoning_classification, COUNT(*) AS n FROM tax WHERE report_year = 2020 GROUP BY zoning_classification ORDER BY n DESC;

-- 3. Base year. Every property keeps its 2020 zoning in all later years, so the new
--    residential zoning classes that appear from the 2023 roll do not break the series.
CREATE TABLE base AS
SELECT folio,
       CASE WHEN zoning_classification IN ('One-Family Dwelling', 'Two-Family Dwelling', 'Multiple Dwelling')
            THEN 'Residential'
            ELSE zoning_classification
       END AS zone,
       current_land_value AS value_2020
FROM tax
WHERE report_year = 2020 AND current_land_value > 0;
SELECT COUNT(*) FROM base;                         -- 212,446 properties

-- 4. Index. Join every year to the base by folio, then divide each zone's total land
--    value by the 2020 total of the same properties (2020 = 100).
CREATE TABLE land_index AS
SELECT t.report_year AS year,
       b.zone,
       COUNT(*) AS properties,
       ROUND(100.0 * SUM(t.current_land_value) / SUM(b.value_2020), 1) AS land_index,
       ROUND(100.0 * SUM(t.current_land_value) / SUM(b.value_2020) - 100, 1) AS change_pct
FROM tax AS t
JOIN base AS b ON t.folio = b.folio
WHERE t.current_land_value > 0
  AND b.zone IN ('Residential', 'Industrial', 'Commercial', 'Comprehensive Development')
GROUP BY t.report_year, b.zone
ORDER BY b.zone, t.report_year;
SELECT * FROM land_index;                          -- 28 rows: 4 zones x 7 years

-- 5. Export the table for Tableau.
COPY land_index TO 'vancouver_land_index.csv' (HEADER);
