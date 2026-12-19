# Data dictionary and QA conventions

## crop_observations.csv

Grain: country_code × crop_code × year × measure; 6,480 expected cells.

| Column | Meaning |
|---|---|
| country_code, country | Eurostat national geography and label |
| crop_code, crop | Eurostat source hierarchy code and label |
| year | Calendar/reference year |
| measure | area or production |
| source_measure | AR_THS_HA or HPRD_HUMD_EU_THS_T |
| source_value, source_unit | Original numeric observation and unit; blank means absent |
| value, unit | Original value × 1,000; ha or tonnes |
| flag | Original observation/confidentiality status string; blank if not supplied |
| state | reported, reported_zero, reported_small (0n), missing_flagged, missing_unflagged |

Flag n paired with numeric 0 indicates below reporting precision, not necessarily exact zero. Other source flags include e estimate, p provisional, b break, d definition differs, u low reliability and C confidential (see Eurostat code lists). Flags are not a measure of precision or certainty and should not be silently stripped.

## pesticide_sales.csv

Grain: country_code × year × category_code; 1,890 expected cells. value_kg is national sales of active substances; flag and state have the same semantics. TOTAL is the aggregate; F/H/I/M/PGR/ZR are broad groups. Do not add TOTAL to group values, or treat sales as specific to any crop.

## crop_coverage.csv

Grain: crop × year × measure. expected=27; reported includes any numeric value; missing=expected−reported. reported_zero counts numeric zeros excluding 0n; reported_small counts 0n. flagged counts all cells with a source flag, including missing cells. observed_member_state_sum is the numeric sum over reporting members (blank if none); unit as above.

## matched_change_2020_2024.csv

Grain: crop × measure. paired_country_codes is the exact intersection of members reporting both endpoints. baseline_value/end_value are sums across that same set; change_pct=100×(end−baseline)/baseline, blank for zero or absent baseline. No other years are used.

## pulse_classification_check.csv

Grain: source crop code × year. 2024–25 comparison of broad historical category P9000 and separate P9100/P9200 codes. Observed area is blank if no numeric reporting members. Illustrates a non-equivalence to be investigated, not an approved national classification mapping.

## portfolio.sqlite

Country, crop, pesticide_category dimension tables and separate crop_observation / pesticide_sale fact tables with declared primary keys, foreign keys and unit/measure fields. The facts must not be joined at country/year to calculate crop-specific sales. To present a country-level sales context alongside crop information, retrieve the records separately and label their distinct measurement grains.
