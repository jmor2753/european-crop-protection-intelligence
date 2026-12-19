# Dr Juliano Morimoto | Investigation screening (not regulatory gap prediction).
author_name <- "Dr Juliano Morimoto"
percentile <- function(x) {
  if(length(x)==1L) return(0.5)
  (rank(x,ties.method="average")-1)/(length(x)-1)
}
normalise_weights <- function(w) {
  stopifnot(length(w)==3L,all(is.finite(w)),all(w>=0),sum(w)>0)
  as.numeric(w)/sum(w)
}
priority_features <- function(obs, min_coverage=22L, strict=FALSE, baseline=2020L, end=2024L) {
  stopifnot(min_coverage>=1L,min_coverage<=27L,baseline<end)
  x <- obs[obs$measure=="area" & obs$crop_code!="C1100",]
  codes <- sort(unique(x$crop_code))
  # Default retained flags; strict removes definition differences, breaks and low reliability.
  flag_ok <- function(x) !grepl("[bdu]",ifelse(is.na(x),"",x))
  result <- lapply(codes,function(code){
    d <- x[x$crop_code==code,]
    a <- d[d$year==baseline & !is.na(d$value),]
    b <- d[d$year==end & !is.na(d$value),]
    if(strict){a<-a[flag_ok(a$flag),];b<-b[flag_ok(b$flag),]}
    stopifnot(!anyDuplicated(a$country_code),!anyDuplicated(b$country_code))
    z <- merge(a[c("country_code","value","flag","state")],b[c("country_code","value","flag","state")],by="country_code",suffixes=c("_start","_end"))
    n <- nrow(z)
    a0 <- if(n)sum(z$value_start) else NA_real_
    a1 <- if(n)sum(z$value_end) else NA_real_
    # Breadth: conservative count of numeric positive areas, not n-flagged 0.
    breadth <- if(n)sum(z$value_end>0) else NA_integer_
    coverage <- n/27
    eligible <- n>=min_coverage && is.finite(a0)&&is.finite(a1)&&a0>0&&a1>=0
    # Finite signed annual proportional change (CAGR), including -100% if end=0.
    growth <- if(is.finite(a0)&&is.finite(a1)&&a0>0)100*((a1/a0)^(1/(end-baseline))-1) else NA_real_
    risk <- if(n)sum(grepl("[bdu]",ifelse(is.na(z$flag_start),"",z$flag_start))|grepl("[bdu]",ifelse(is.na(z$flag_end),"",z$flag_end))) else 0L
    reason <- if(eligible) "eligible" else if(n<min_coverage) "insufficient matched coverage; investigate data" else "zero or undefined baseline; investigate data"
    data.frame(code=code,crop=d$crop[1],paired=n,coverage_pct=100*coverage,area_start_ha=a0,area_end_ha=a1,
               annual_growth_pct=growth,positive_members=breadth,flagged_pairs_bdu=risk,eligible=eligible,status=reason,
               paired_country_codes=paste(sort(z$country_code),collapse=" "),stringsAsFactors=FALSE)
  })
  do.call(rbind,result)
}
priority_model <- function(obs,w=c(.5,.3,.2),min_coverage=22L,strict=FALSE,baseline=2020L,end=2024L) {
  w <- normalise_weights(w)
  all <- priority_features(obs,min_coverage,strict,baseline,end)
  # Avoid naming data frame 'all' in functions needing base all(); no use here.
  p <- all[all$eligible,]
  if(!nrow(p)){
    for(nm in c("scale_component","growth_component","breadth_component","score","rank","best_rank","worst_rank","top3_scenarios_pct"))p[[nm]]<-numeric(0)
    return(list(ranked=p,audit=all,weights=w,scenarios=231L,strict=strict,baseline=baseline,end=end,min_coverage=min_coverage))
  }
  p$scale_component <- percentile(p$area_end_ha)
  p$growth_component <- percentile(p$annual_growth_pct)
  p$breadth_component <- percentile(p$positive_members)
  X <- as.matrix(p[c("scale_component","growth_component","breadth_component")])
  p$score <- 100*as.vector(X%*%w)
  p$rank <- rank(-round(p$score,10),ties.method="min")
  # Exhaustive simplex at 0.05 steps; scenario frequencies are not probabilities.
  grid <- do.call(rbind,lapply(0:20,function(i)do.call(rbind,lapply(0:(20-i),function(j)c(i,j,20-i-j)/20))))
  ranks <- vapply(seq_len(nrow(grid)),function(i)rank(-round(as.vector(X%*%grid[i,]),12),ties.method="min"),numeric(nrow(p)))
  ranks <- matrix(ranks,nrow=nrow(p))
  p$best_rank <- apply(ranks,1,min);p$worst_rank<-apply(ranks,1,max)
  p$top3_scenarios_pct <- 100*rowMeans(ranks<=3)
  p<-p[order(p$rank,p$code),]
  list(ranked=p,audit=all[!all$eligible,],weights=w,scenarios=nrow(grid),strict=strict,baseline=baseline,end=end,min_coverage=min_coverage)
}
