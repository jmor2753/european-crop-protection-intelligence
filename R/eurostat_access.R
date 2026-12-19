# Optional R-native access and source-cell parity check. Requires eurostat.
# Run from repository root with Rscript R/eurostat_access.R
library(eurostat)
data <- get_eurostat("apro_cpsh1", filters=list(crops="V2600", strucpro="AR_THS_HA", geo="DE", time="2024"), time_format="num")
print(data)
# The API is live and can be revised. Compare with the frozen 2026-12-16 extract,
# rather than silently replacing it. Exact raw JSON-stat retrieval is implemented by build.py.
