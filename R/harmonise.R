# Conservative concordance engine. Exact, reviewed equivalence only; no forced split.
# Match on source system, country, code AND validity date. Source labels retained.
data_fields <- c("source_system","country_code","source_code","source_label","year","area","unit","source_flag","source_ref")
map_fields <- c("source_system","country_code","source_code","target_code","valid_from","valid_to","relation","review_status","evidence")
relations <- c("exact","broader","narrower","overlap","unmapped")
clean_text <- function(x) trimws(ifelse(is.na(x),"",as.character(x)))
read_upload <- function(path) read.csv(path, colClasses="character", check.names=FALSE, na.strings=c(""), stringsAsFactors=FALSE)
harmonise <- function(observations,crosswalk,targets,countries) {
  stopifnot(all(data_fields %in% names(observations)),all(map_fields %in% names(crosswalk)),!anyDuplicated(names(observations)),!anyDuplicated(names(crosswalk)))
  o<-observations[data_fields];m<-crosswalk[map_fields]
  o[]<-lapply(o,clean_text);m[]<-lapply(m,clean_text)
  o$country_code<-toupper(o$country_code);m$country_code<-toupper(m$country_code)
  start<-suppressWarnings(as.numeric(m$valid_from));end<-suppressWarnings(as.numeric(m$valid_to))
  badmap<-!is.finite(start)|!is.finite(end)|start!=floor(start)|end!=floor(end)|start>end|start<1900|end>2100 |
    !m$relation%in%relations|!m$review_status%in%c("reviewed","proposed")|!m$country_code%in%countries|
    m$source_system==""|m$source_code==""|m$evidence==""|(!m$target_code%in%targets & m$relation!="unmapped")
  if(any(badmap))stop("Invalid crosswalk rows: ",paste(which(badmap),collapse=", ")," (check codes, years, relationship, review status and evidence)")
  out<-data.frame(row_id=seq_len(nrow(o)),o,target_code=rep("",nrow(o)),area_ha=rep(NA_real_,nrow(o)),area_state=rep("",nrow(o)),mapping_status=rep("",nrow(o)),mapping_evidence=rep("",nrow(o)),stringsAsFactors=FALSE)
  years<-suppressWarnings(as.numeric(o$year));amount<-suppressWarnings(as.numeric(o$area))
  for(i in seq_len(nrow(o))){
    r<-o[i,]
    if(!r$country_code%in%countries||!is.finite(years[i])||years[i]!=floor(years[i])||years[i]<1900||years[i]>2100||r$source_system==""||r$source_code==""||r$source_label==""||r$source_ref==""){out$mapping_status[i]<-"invalid_identity_or_year";next}
    if(!r$unit%in%c("ha","1000 ha")){out$mapping_status[i]<-"unsupported_unit";next}
    if(r$area!=""&&(!is.finite(amount[i])||amount[i]<0)){out$mapping_status[i]<-"invalid_area";next}
    candidates<-which(m$source_system==r$source_system & m$country_code==r$country_code & m$source_code==r$source_code & start<=years[i] & end>=years[i])
    if(length(candidates)==0){out$mapping_status[i]<-"no_mapping";next}
    if(length(candidates)>1){out$mapping_status[i]<-"ambiguous_mapping";next}
    q<-m[candidates,];out$target_code[i]<-q$target_code;out$mapping_evidence[i]<-q$evidence
    if(q$review_status!="reviewed"){out$mapping_status[i]<-"review_required";next}
    if(q$relation!="exact"){out$mapping_status[i]<-paste0("not_exact_",q$relation);next}
    if(r$area==""){out$mapping_status[i]<-"missing_source_area";next}
    converted<-amount[i]*ifelse(r$unit=="1000 ha",1000,1)
    if(!is.finite(converted)){out$mapping_status[i]<-"invalid_area";next}
    out$area_ha[i]<-converted
    out$area_state[i]<-if(converted>0)"reported" else if(grepl("n",r$source_flag,fixed=TRUE))"reported_small" else "reported_zero"
    out$mapping_status[i]<-"accepted"
  }
  # Never silently aggregate overlaps or duplicates across providers.
  good<-which(out$mapping_status=="accepted")
  keys<-paste(out$country_code[good],out$target_code[good],out$year[good],sep="\r")
  collision<-duplicated(keys)|duplicated(keys,fromLast=TRUE)
  out$mapping_status[good[collision]]<-"target_collision_review";out$area_ha[good[collision]]<-NA_real_
  list(accepted=out[out$mapping_status=="accepted",],exceptions=out[out$mapping_status!="accepted",],audit=out)
}
