# Base-R cross-check of the derived tables. Run: Rscript R/validate.R
# No additional packages needed. Requires repository-root working directory.
crops <- read.csv("data/derived/crop_observations.csv", na.strings="")
sales <- read.csv("data/derived/pesticide_sales.csv", na.strings="")
changes <- read.csv("data/derived/matched_change_2020_2024.csv", na.strings="")
stopifnot(nrow(crops)==6480L, nrow(sales)==1890L,
          !anyDuplicated(crops[c("country_code","crop_code","year","measure")]),
          !anyDuplicated(sales[c("country_code","category_code","year")]),
          all(is.na(crops$value)==grepl("^missing",crops$state)),
          all(is.na(sales$value_kg)==grepl("^missing",sales$state)),
          all(abs(crops$value-1000*crops$source_value)<1e-5,na.rm=TRUE))
for (i in seq_len(nrow(changes))) {
  q <- changes[i,]
  x <- subset(crops, crop_code==q$crop_code & measure==q$measure & !is.na(value))
  a <- x[x$year==2020,c("country_code","value")]
  b <- x[x$year==2024,c("country_code","value")]
  z <- merge(a,b,by="country_code")
  stopifnot(nrow(z)==q$paired_countries)
  if(nrow(z)>0) {
    stopifnot(abs(sum(z$value.x)-q$baseline_value)<1e-3,
              abs(sum(z$value.y)-q$end_value)<1e-3)
    if(sum(z$value.x)>0)stopifnot(abs(100*(sum(z$value.y)/sum(z$value.x)-1)-q$change_pct)<0.006)
  }
}
cat("All base-R cross-checks passed.\n")
