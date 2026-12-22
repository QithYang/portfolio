# Vancouver Land Value Index (December 2026)

Average land values can move because the mix of properties changes, not because any property's value did. This index holds the properties fixed: it follows the same properties from the 2020 tax roll to the 2026 roll and compares their total assessed land value with 2020, by zoning. It applies the fixed-base approach I used in land market monitoring for a provincial regulator to Vancouver's open property tax records.

**[Interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues)** · [SQL](../excerpts/vancouver_land_value_index.sql)

<p align="center"><a href="https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues"><img src="../assets/land-value-dashboard.png" width="760" alt="Dashboard: assessed land value index by zoning, 2020 to 2026, and the change since 2020 for each zone"></a></p>

## Result

Between the 2020 and 2026 rolls, assessed land value rose 18% in residential zones but fell 23% in industrial zones. Residential values peaked in the 2024 roll; in the other three groups, nearly all of the decline came in the 2026 roll.

| Zone (2020 zoning) | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Change since 2020 |
|---|---|---|---|---|---|---|---|---|
| Residential | 100.0 | 106.0 | 120.4 | 125.1 | 128.7 | 128.1 | 118.4 | +18.4% |
| Comprehensive Development | 100.0 | 96.5 | 101.5 | 103.8 | 103.4 | 98.6 | 86.6 | −13.4% |
| Industrial | 100.0 | 92.0 | 99.5 | 101.2 | 99.0 | 99.1 | 76.8 | −23.2% |
| Commercial | 100.0 | 97.1 | 103.8 | 107.9 | 105.2 | 99.1 | 75.6 | −24.4% |

## How it was built

- **Data.** City of Vancouver Open Data, Property Tax Report, 2020–2026: 1,553,830 records, one per property per year. Four columns are used: year, folio, zoning classification and assessed land value.
- **Matching.** Each year's records are joined to the 2020 roll by folio, the identifier BC Assessment assigns to a property. A property counts in a year only if its land value is above zero in both that year and 2020, so the matched sample varies slightly by year (for residential, 111,542 properties in 2020 and 108,781 in 2026).
- **Grouping.** Every property keeps its 2020 zoning. From the 2023 roll the residential classes change (One-Family, Two-Family and Multiple Dwelling give way to Residential, Residential Inclusive and Residential Rental), so grouping by each year's own label would break the series. Residential combines the three 2020 dwelling classes.
- **Index.** For each zone and year, the total land value of the matched properties is divided by the 2020 total of the same properties and multiplied by 100.
- **Checks.** Total records, records per year, the 2020 zoning classes and the base-year count (212,446 properties) were confirmed before the index was computed.

## Reading the index

- It measures assessed values, not sale prices.
- It is weighted by value, so a large parcel moves it more than a small one.
- Properties that first appear after 2020 are outside the matched sample.

## Reproduce

1. Download the four columns as CSV from the dataset's export: `https://opendata.vancouver.ca/api/explore/v2.1/catalog/datasets/property-tax-report/exports/csv?select=report_year,folio,zoning_classification,current_land_value&delimiter=,&with_bom=false`
2. Run [vancouver_land_value_index.sql](../excerpts/vancouver_land_value_index.sql) in DuckDB. It writes `vancouver_land_index.csv`, the 28-row table behind the dashboard.

The city updates the current year's records weekly, so record counts can differ slightly from the December 2026 download used here.

Source: [Property Tax Report](https://opendata.vancouver.ca/explore/assets/property-tax-report/), City of Vancouver Open Data. Contains information licensed under the [Open Government Licence – Vancouver](https://opendata.vancouver.ca/pages/licence/).
