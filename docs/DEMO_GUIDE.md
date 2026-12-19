# Five-minute demonstration — EPPO / MUCF
**Dr Juliano Morimoto | Independent prototype**

Before the interview: extract the ZIP, run `shiny::runApp("R")` from the root, confirm each tab and download a report. Use a browser at 100% zoom. No live internet or private EUMUDA credentials are required. Keep the standalone default report preview available as a fallback. Local R test: `source("tests/validate_v2.R")`.

## 0:00–0:40 — Decision briefing
"This is a prototype designed around two practical issues: harmonising incompatible crop evidence, then using agricultural information to guide the investigation of potential minor-use plant protection gaps."

Point to the three indicators: Currants, 9/11 eligible, 2 needing improved data. Show the shortlist and next-action cards. "These are priorities for investigation, not claims of a regulatory gap."

## 0:40–1:50 — Harmonisation
Select Harmonisation. Show the 2024 broad pulse category P9000 and 2025 separate lentil/chickpea categories. Point to the coverage tiles and the accepted / exception figures. The default example uses 12 actual archived observations from four countries: eight exact within-Eurostat code identities accepted; four broader historical observations withheld. 
"The application does not silently allocate the broad historical area. Every valid source record can be traced through a dated, evidence-linked concordance; unresolved mappings are quarantined for expert review."
Open the exception log briefly. Explain the two national CSV templates if asked. Actual national mappings and EPPO statistical equivalences still need validation. Don't upload confidential data in the interview.

## 1:50–3:15 — Prioritisation and robustness
Open Investigation priority. Default weights 50/30/20; the plot shows ranked scores, and the second plot shows best–worst rank over 231 stipulated weight combinations, with the current rank as a dot. Currants rank 1–2 across this grid. This is sensitivity to weighting, not a confidence interval or probability.
Set area=0, growth=100, breadth=0. Blueberries become first. Emphasise the consequences of stakeholder preference, not a statement that growth alone is the correct criterion.
Restore 50/30/20. If asked, open advanced settings and show paired-coverage and strict flag controls. The missing-data queue retains lentils and chickpeas instead of scoring them zero.

## 3:15–4:00 — Crop evidence
Return to Decision briefing; click Inspect lead crop. Currants 2024 area: 61,330 ha reported by 27/27 Member States; +3.37% matched change over 2020–24 (not annualised). Show the country bar chart and reporting coverage. Open country-level records only if requested.

## 4:00–5:00 — Report and future implementation
Select Report, download and open HTML. Show the leading decision brief, click the technical appendix, demonstrate Print / Save as PDF. 
"With access to validated national and EUMUDA evidence, the next step would be to connect crop–pest–use–jurisdiction records and agree screening criteria with stakeholders. This prototype is a traceable starting point, not an official assessment of pesticide need or missing authorisations."

## Possible questions
- Why not predict gaps directly? No labelled gap outcomes, authorisation inventories or pest pressure; a predictive model would not be justified.
- Why use rank weights? Transparent, adjustable, dimensionless illustration; thresholds, correlated criteria and candidate set matter.
- Why show pesticide sales separately? National sales cannot be apportioned to crops reliably from these sources.
- How could this scale? Approved country-specific mappings, a relational data model and versioned validation checks; review with national experts before integrating regulatory records.
