# European crop data: where the evidence can support decisions

Independent portfolio prototype | Eurostat open data, December 2026

## Key findings

1. **The scale and distribution of selected crops differ substantially.** In 2024, all 27 Member States reported numeric asparagus area values, totalling 58,360 ha. Germany reported 19,760 ha (approximately 34% of the observed sum). Blueberry area stood at 29,540 ha, with Poland reporting 12,500 ha (42% of the sum). These concentrations suggest where to begin stakeholder conversations, not where protection gaps necessarily exist.
2. **A matched reporting panel permits a defensible descriptive comparison.** On identical EU-27 country sets, blueberry area increased from 23,330 to 29,540 ha (+26.62%) between 2020 and 2024; strawberry area declined from 84,620 to 74,910 ha (−11.47%). No causal inference or claim about regulatory need follows. Numeric flags are retained; country metadata should be reviewed before operational use.
3. **Crop nomenclature must be audited before joining historical series.** In 2024, the broad category P9000 (other dry pulses including lentils, chickpeas and vetches) had 27/27 numeric records, totalling 833,140 ha. In the same extract neither separate lentil nor chickpea code had numeric values. In 2025 both separate codes have 27/27 numeric records (140,270 and 130,490 ha respectively), while P9000 has none. This is an availability and classification discontinuity, not evidence of sudden crop establishment or disappearance. An exact historical constituent split cannot be inferred. A verified crosswalk and national sources are needed.
4. **Pesticide sales are useful national context only.** The portfolio preserves sales at country/year/category level, separated from crop observations. It does not infer crop-specific application amounts, risks, authorisations or gaps.

## Data quality

The 2015–2024 panel contains 6,480 expected crop cells: 4,081 positive numeric values, 521 zeros without n, 767 flagged below reporting precision (0n), 1,111 missing. It contains 1,890 national sales cells: 1,691 numeric and 199 missing. Missing values are not treated as zero. All flags and original units are retained.

## Recommended next actions

- Work with national experts to validate a country-specific crop nomenclature crosswalk; begin with apparent discontinuities in dry-pulse classifications.
- Obtain permissioned EUMUDA and national minor-use inventories. Match crop, pest, use and jurisdiction; distinguish lack of a record from lack of authorisation.
- Agree a documented prioritisation scheme with stakeholders that considers crop area, economic value, need and available protection alternatives only once the required evidence is available.

Source: Eurostat apro_cpsh1, aei_fm_salpest09 and targeted pulse extract. API snapshots retrieved on 19 December 2026. All figures are calculations from the archived data and are reproducible using the bundled build. Selected specialty crops are illustrative, not official minor-use classifications. No EUMUDA data were used.
