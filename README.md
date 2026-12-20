# European Crop Protection Intelligence — version 3.0

**Dr Juliano Morimoto | Independent data-science portfolio prototype**

## Why the portfolio exists

MUCF's [national crop area page](https://www.minoruses.eu/eumuda/national_crop_areas) identifies incompatibility between national, Eurostat, EPPO and residue classifications. The solution is a versioned, auditable concordance that retains original names/codes, reporting years, units, flags and evidence, and refuses to extrapolate broad aggregates. Separately, a multi-criteria screening approach can guide which crops deserve further investigation. No access to EUMUDA or national authorisation inventories is assumed.

### Harmonisation

Use the real demonstration in the Harmonisation tab or download and fill the two templates. The observations file specifies the source system, country (Eurostat EU-27 code, EL for Greece), source crop code and label, year, area, unit (ha or 1000 ha), original source flag and a source reference. The crosswalk file specifies source system/country/code, target Eurostat code, inclusive validity years, relationship (exact, broader, narrower, overlap, unmapped), review status (reviewed or proposed) and evidence. The target vocabulary is the selected Eurostat subset plus P9000. The app supports exact mappings only, with no automatic fuzzy reconciliation, no automatic aggregation, and no disaggregation of groups. A national inventory would require expanding the target code list and adding approved national mappings. A user-entered review status is not independent expert verification. If multiple records collide at the same country-target-year, all are withheld for reconciliation. This is conservative by design, not a complete ontology system.

The example demonstrates broad category P9000 in 2024 and separate lentil/chickpea codes in 2025, using real data for DE, ES, FR and IT. Eight exact within-Eurostat code identities are accepted, four broad historic records withheld; the two 0n observations retain below-precision state. Two public EPPO taxon IDs (LENCU, CIEAR) are linked as candidate identifiers, not approved equivalences. Taxonomic identity, statistical definition and regulatory use scope are different.

### Priority model: transparent MCDA, not a predictive gap probability

For each eligible specialty crop and chosen baseline/end years, use the intersection of Member States reporting numeric area in both years. Require a user-selected minimum number of paired states (default 22 of 27) and a positive baseline. The three features are:

1. Scale = sum of end-year area over the matched set;
2. Trajectory = annualised compound percentage change = 100 * ((end area/start area)^(1/(end year-baseline year)) - 1);
3. Breadth = number of matched states with positive reported end area (an observed lower-bound count; zero flagged n is below precision).

For each feature, transform values to relative percentile ranks (average rank for ties, (rank-1)/(N-1); 0.5 if only one eligible crop). Score = 100 * weighted sum of the three components. Default weights 0.50 / 0.30 / 0.20 are illustrative, not official MUCF preferences. The interface normalises selected nonnegative weights. Wheat is a reference, not screened. Rank ties share the best rank. The eligible candidate set affects percentile ranks. The default model returns a separate unresolved-data queue rather than treating missing areas as zero or as low importance.

Sensitivity computes rank intervals and top-three scenario frequencies over every weight triple on a 0.05 simplex (231 scenarios). Frequencies are descriptive across chosen scenarios, not probabilities. A separate strict model removes endpoint b/d/u flags; estimated/provisional numbers remain. No inference of treatment need, risk, efficacy, missing authorisations or targets for pesticide use; country sales are displayed separately and not used as score inputs. No financial/economic importance or pest prevalence is represented. Uploaded harmonised records are kept separate and do not silently change the reproducible Eurostat model. Real-world prioritisation requires nationally reviewed crop-pest-use/authorisation data, additional indicators and stakeholder consultation.

# European Crop & Plant Protection Data Explorer

**Independent data-science portfolio prototype for the MUCF Data Scientist/Analyst consultancy (MUCFDA2027).** Prepared for review by Juliano Morimoto; not commissioned, endorsed or validated by EPPO/MUCF.

## Data sources & structure

| Source | Scope | Measures |
|---|---|---|
| [apro_cpsh1](https://ec.europa.eu/eurostat/databrowser/product/page/apro_cpsh1) | Fixed EU-27, 2015–2024; 12 crop codes | Area (thousand ha), production in EU standard humidity (thousand tonnes) |
| [aei_fm_salpest09](https://ec.europa.eu/eurostat/databrowser/product/page/aei_fm_salpest09) | Fixed EU-27, 2015–2024; total and six broad pesticide groups | National sales, kilograms |
| apro_cpsh1 targeted pulse extract | Fixed EU-27, 2024–2025; three codes | Area; classification diagnostic only |

Source snapshot retrieved 19 December 2026. Crop dataset updated 16 December 2026; historical pesticide sales updated 11 August 2026 (publisher timestamps). Exact queries, source update strings and SHA-256 checksums: `data/derived/manifest.json`. Raw files preserve labels, dimension indices, value and status records. Data code lists and country codes follow the source (e.g. EL = Greece).

- [Eurostat Statistics API documentation](https://ec.europa.eu/eurostat/web/user-guides/data-browser/api-data-access/api-detailed-guidelines/api-statistics)
- [Crop production metadata](https://ec.europa.eu/eurostat/cache/metadata/EN/apro_cp_esms.htm)
- [Eurostat flag definitions](https://ec.europa.eu/eurostat/en/web/main/data/database)
- [Pesticide sales/consumption indicator methodology](https://ec.europa.eu/eurostat/statistics-explained/index.php?title=Agri-environmental_indicator_-_consumption_of_pesticides)
- [MUCF national crop areas and harmonisation need](https://www.minoruses.eu/eumuda/national_crop_areas)

## Analytical decisions & limitations

- Fixed EU-27 membership permits comparison of a stable universe of reporting states; excludes EU aggregates and other countries. Crop area is source measure AR_THS_HA (sown/harvested/production area as defined for the crop); not interchangeable with main area. Convert area/production by 1,000, retain original values/units.
- Every expected cell is explicit: numeric positive, numeric zero, positive below reporting precision (0 flagged n), missing with flag, or missing without flag. Numeric values carrying estimates, definition differences, provisional status or reliability warnings remain in descriptive summaries; check flags and country metadata before interpretation. No imputation or invented values.
- Coverage = countries with numeric values / 27; counts below-precision values as numeric reports, not evidence of actual absence. Observed sums are not complete EU totals if any member does not report. Do not sum overlapping crop groups.
- Compare 2020 and 2024 area/production on the intersection of reporting countries only; report the denominator. Percentage change undefined for zero baseline, and complete-case selection can bias interpretation. Not a causal estimate; not a model of pesticide need.
- Pulse classification diagnostic: P9000 is broad historical grouping, whereas P9100 and P9200 identify lentils and chickpeas; not an exact crosswalk. Separate codes begin reporting in the 2025 extract, but country-level historical proportions cannot be reconstructed from P9000. The 2025 reference year also coincides with a new European agricultural statistics framework. National data and source metadata should be checked before claiming the reason for any specific series discontinuity.
- Pesticide sales and crops share a country/year geography, but are different observational grains. Do not divide national all-sector sales by a selected crop's area or assign sales to that crop. No pesticide-use, risk, efficacy, residue or authorisation-gap claims are made. Totals and component groups overlap and must not be summed together.
- EUMUDA data were not accessed. No national inventories or national crop nomenclature have been validated. This is a proof of concept, not a register of minor uses, a regulatory recommendation or an operational product.

## Repository contents

- `build.py`: JSON-stat parsing, harmonisation, CSV generation, SQLite database and dashboard building.
- `config.json`: EU member codes, years, crop/measure selections.
- `data/raw/`: frozen API JSON responses.
- `data/derived/`: country-level fact tables, coverage and matched comparison summaries, classification diagnostic, relational database, manifest.
- `R/`: Shiny source and native Eurostat access example.
- `docs/`: dashboard template, analytical brief, data dictionary and example SQL.
- `tests/`: executed unit and JavaScript logic tests; browser smoke test supplied for local run.

## Disclosure statement

This prototype was prepared with AI-assisted development, using OpenAI ChatGPT for verifying code and improving reporting tools.
