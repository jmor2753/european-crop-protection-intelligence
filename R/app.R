# Dr Juliano Morimoto | Eurostat portfolio v3.0
# Run from repository root: shiny::runApp("R")
library(shiny);library(ggplot2);library(DT)
root <- if(file.exists("data/derived/crop_observations.csv")) "." else ".."
src <- if(file.exists("R/model.R")) "R" else "."
source(file.path(src,"model.R"),local=TRUE)
source(file.path(src,"harmonise.R"),local=TRUE)
source(file.path(src,"report.R"),local=TRUE)
read_data<-function(n)read.csv(file.path(root,"data","derived",paste0(n,".csv")),na.strings="",stringsAsFactors=FALSE,check.names=FALSE)
crop<-read_data("crop_observations");sales<-read_data("pesticide_sales");coverage<-read_data("crop_coverage");matched<-read_data("matched_change_2020_2024");bridge<-read_data("pulse_classification_check")
crop_choices<-setNames(unique(crop$crop_code),unique(crop$crop));country_choices<-setNames(unique(sales$country_code),unique(sales$country));category_choices<-setNames(unique(sales$category_code),unique(sales$category))
countries<-unique(crop$country_code);targets<-unique(c(crop$crop_code,bridge$crop_code))
eppo_candidates<-read.csv(file.path(root,"data/examples/eppo_candidates.csv"),stringsAsFactors=FALSE)
manifest_text<-paste(readLines(file.path(root,"data/derived/manifest.json"),warn=FALSE),collapse="\n")
credit<-tags$div(class="credit","Dr Juliano Morimoto · Independent portfolio prototype · Eurostat data")
caution<-function(title,body)tags$aside(class="caution",tags$strong(title),tags$p(body))
panel<-function(title,...){tags$section(class="surface",tags$h3(title),...)}
metric<-function(title,id){tags$div(class="metric",tags$span(title),textOutput(id))}
credit_plot<-function(p) p+labs(caption="Dr Juliano Morimoto | Source: Eurostat (archived Dec 2026)")+
  theme_minimal(base_size=13)+theme(plot.caption=element_text(colour="#5b7068",size=9),plot.title=element_text(face="bold",colour="#19362e"),panel.grid.minor=element_blank())

# Progressive disclosure: the decision briefing is the entry point; technical evidence remains accessible.
fold<-function(title,...){tags$details(class="fold",tags$summary(title),tags$div(class="foldbody",...))}
step_card<-function(title,body,id,button){tags$div(class="stepcard",tags$h4(title),tags$p(body),actionButton(id,button))}
css<-"
:root{--ink:#17382f;--green:#26765b;--muted:#536960;--line:#dce6de;--paper:#f4f7f3;--amber:#8a5b1d}
*{box-sizing:border-box}body{background:var(--paper);color:var(--ink);font:15px/1.5 system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif}
.container-fluid{max-width:1240px;margin:auto;padding:24px}
.hero{color:white;background:#183e33;border-radius:15px;padding:25px 30px;margin:0 0 15px;display:flex;align-items:center;justify-content:space-between;gap:16px}
.hero h1{font-size:29px;letter-spacing:-.65px;margin:0 0 5px;font-weight:700}.hero p{margin:0;color:#dbebe2;font-size:14px}.credit{font-size:12px;color:#587166;margin:6px 0}
.hero .credit{color:#e3eee8;text-align:right;max-width:215px}.scope{font-size:13px;color:#536960;padding:0 3px 12px;margin:0}
.nav-tabs{border-bottom:1px solid #cddbd1;margin-bottom:18px}.nav-tabs>li>a{color:#536960;font-weight:600;border:0;border-radius:6px 6px 0 0;padding:12px 15px}.nav-tabs>li.active>a,.nav-tabs>li.active>a:focus,.nav-tabs>li.active>a:hover{background:#fff;color:#17573f;border:0;border-bottom:3px solid #26765b}
.surface{background:white;padding:20px 23px;border:1px solid var(--line);border-radius:12px;margin:12px 0}
.surface h3{font-size:20px;font-weight:650;margin:0 0 10px;letter-spacing:-.25px}.surface h4{font-size:16px;font-weight:650;margin:0 0 7px}
.leadline{font-size:16px;color:var(--muted);margin-bottom:12px}.caution{border-left:3px solid #b78339;background:#fff8eb;border-radius:6px;padding:11px 14px;margin:12px 0;color:#654918;font-size:13px}.caution p{margin:3px 0 0}
.metric{background:#fff;border:1px solid var(--line);border-radius:10px;padding:15px 18px;min-height:99px;margin-bottom:12px}.metric span{color:var(--muted);font-size:12px;font-weight:650}.metric .shiny-text-output{font-size:24px;font-weight:700;line-height:1.25;margin-top:5px}
.metric small{display:block;color:var(--muted);margin-top:4px;font-size:11px}.focusbox{background:#eaf3ed;border-radius:10px;padding:17px;margin-bottom:12px}.focusbox h4{font-size:18px}.focusbox p{margin:6px 0 12px}
.queuebox{background:#fff8eb;border-radius:10px;padding:15px 17px;margin-bottom:12px;color:#654918}.queuebox p{margin:6px 0 0}
.actionrow{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:12px}.stepgrid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}.stepcard{padding:15px;background:#f4f7f3;border-radius:8px;display:flex;flex-direction:column;align-items:flex-start}.stepcard p{font-size:13px;color:var(--muted);flex:1}
.flowgrid{display:grid;grid-template-columns:1fr 35px 1fr 35px 1fr;align-items:stretch;gap:8px;margin:14px 0}.flowblock{background:#eef4ef;border-radius:8px;padding:17px;min-width:0}.flowblock.warn{background:#fff4df;color:#654918}.flowblock p{font-size:13px;margin:4px 0 0}.arrow{align-self:center;text-align:center;color:#587166;font-size:22px}
.fold{border:1px solid var(--line);border-radius:8px;margin:10px 0;background:#fff}.fold summary{cursor:pointer;font-weight:650;color:#275b48;padding:13px 15px;outline-offset:3px}.foldbody{padding:0 15px 15px}.foldbody>p{font-size:14px;color:var(--muted)}
.btn-default{border-radius:6px;border-color:#b9ccc0;color:#173d32}.btn-default:hover{background:#e2eee7}.btn-primary{background:#26765b;border-color:#26765b}.form-control,.selectize-input{border-radius:6px}
table.dataTable{font-size:12px}.dataTables_wrapper{overflow-x:auto}.smallhelp{font-size:13px;color:var(--muted)}.footer{border-top:1px solid var(--line);padding-top:12px;margin-top:22px;font-size:12px;color:var(--muted)}
.scoreboard{display:grid;gap:9px;margin:13px 0}.scoreline{display:grid;grid-template-columns:105px minmax(60px,1fr) 44px;gap:10px;align-items:center;font-size:13px}.scoretrack{height:16px;background:#edf2ed;border-radius:4px;overflow:hidden}.scorefill{height:100%;background:#26765b;border-radius:4px}.scoreline strong{text-align:right;font-variant-numeric:tabular-nums}.axisnote{display:flex;justify-content:space-between;color:var(--muted);font-size:11px;margin-left:115px;margin-right:54px}
@media(max-width:740px){.hero{padding:19px;display:block}.hero h1{font-size:24px}.hero .credit{text-align:left;max-width:none;margin-top:10px}.container-fluid{padding:12px}.stepgrid,.flowgrid{grid-template-columns:1fr}.arrow{transform:rotate(90deg)}.surface{padding:16px}.nav-tabs>li>a{font-size:13px;padding:10px 9px}}
"
ui<-fluidPage(tags$head(tags$style(HTML(css)),tags$script(HTML("document.addEventListener('toggle',function(e){if(e.target.tagName==='DETAILS' && e.target.open){setTimeout(function(){window.dispatchEvent(new Event('resize'));if(window.jQuery && jQuery.fn.dataTable){jQuery.fn.dataTable.tables({visible:true,api:true}).columns.adjust();}},80);}},true);"))),
 tags$header(class="hero",tags$div(tags$h1("European crop protection intelligence"),tags$p("Agricultural evidence for minor-use investigations")),credit),
 tags$p(class="scope","Independent portfolio prototype · Agricultural screening only, not confirmed plant protection gaps · No EUMUDA data"),
 tabsetPanel(id="navigation",
 tabPanel("Decision briefing", 
  tags$p(class="leadline",textOutput("brief_context",inline=TRUE)),
  fluidRow(column(4,metric("Lead screening candidate","lead_crop")),column(4,metric("Eligible crops","eligible_metric")),column(4,metric("Need better data","queue_metric"))),
  fluidRow(column(7,panel("Where should we investigate first?",uiOutput("brief_bars"),tags$div(class="axisnote",tags$span("0"),tags$span("100")),tags$p(class="smallhelp","Relative screening score, not probability of a protection gap."),actionButton("go_priority","Explore ranking & sensitivity",class="btn-primary"))),
   column(5,panel("What should we do next?",uiOutput("brief_next"),uiOutput("brief_queue"),tags$div(class="actionrow",actionButton("go_lead","Inspect lead crop"),actionButton("go_harm","Review data harmonisation"))))),
  panel("From incompatible data to informed action",
   tags$div(class="stepgrid",step_card("Harmonise","Different classifications and units → documented mappings and exceptions.","go_harm2","Review mappings"),step_card("Investigate","Compare agricultural importance and robustness; obtain regulatory evidence next.","go_priority2","Test assumptions"),step_card("Communicate","Share a decision brief with evidence, limitations and a technical appendix.","go_report","Generate report")),
   caution("Before acting","Verify crop–pest–use–jurisdiction records and authorisations with national experts. The model excludes pest pressure, efficacy, residue information and crop-specific pesticide use."),
   tags$a(href="https://www.minoruses.eu/eumuda/national_crop_areas",target="_blank","MUCF: the crop-area classification challenge"))),
 tabPanel("Crop evidence",panel("Explore a crop",
  fluidRow(column(5,selectInput("crop","Crop",crop_choices,selected="F3100")),column(3,selectInput("year","Reporting year",sort(unique(crop$year),decreasing=TRUE),selected=2024)),column(4,selectInput("measure","Measure",c("Area (ha)"="area","Production (tonnes)"="production")))),
  fluidRow(column(4,metric("Observed sum","sum_metric")),column(4,metric("Numeric reporting states","cover_metric")),column(4,metric("2020–24 matched change","change_metric"))),
  fluidRow(column(6,plotOutput("rank",height="300px")),column(6,plotOutput("coverage",height="300px"))),
  caution("Reading the evidence","Observed sums may not be complete EU totals. Missing is not zero; 0n means below reporting precision. Flags and matched reporting states matter."),
  fold("Country-level records and flags",textOutput("summary"),downloadButton("download","Download crop CSV"),DTOutput("country_table")),
  fold("Coverage across all crops",DTOutput("coverage_table")),
  fold("National pesticide sales — context only",tags$p("National totals by category are not crop application rates and do not enter the model."),fluidRow(column(6,selectInput("country","Member State",country_choices,selected="FR")),column(6,selectInput("category","Pesticide category",category_choices,selected="TOTAL"))),plotOutput("sales"),downloadButton("download_sales","Download sales CSV"),DTOutput("sales_table")))),
 tabPanel("Harmonisation",panel("Why crop definitions matter",
  tags$p(class="leadline","A real Eurostat example: a broad historic pulse group is not equivalent to the separately reported crops."),
  tags$div(class="flowgrid",tags$div(class="flowblock",tags$h4("2024 · Broad group"),tags$strong("P9000"),tags$p("Other dry pulses, including lentils, chickpeas and others.")),tags$div(class="arrow","→"),tags$div(class="flowblock",tags$h4("2025 · Separate series"),tags$strong("P9100 / P9200"),tags$p("Lentils and chickpeas reported independently.")),tags$div(class="arrow","→"),tags$div(class="flowblock warn",tags$h4("Do not splice"),tags$strong("Withhold historic mapping"),tags$p("Request source-level crop areas. Do not allocate an aggregate arbitrarily."))),
  plotOutput("bridge_plot",height="230px"),
  fold("Exact Eurostat records and EPPO taxonomic candidates",DTOutput("bridge"),DTOutput("eppo"),tags$p("Taxonomic anchors are candidates, not validated statistical or regulatory equivalents."))),
  panel("Concordance workbench",tags$p("Four-country demo: reviewed exact Eurostat code identities accepted; broad historical groups withheld. Uploads stay separate from the archived investigation model."),
  fluidRow(column(6,metric("Accepted exact observations","accepted_metric")),column(6,metric("Exceptions to review","exception_metric"))),
  uiOutput("harm_bar"),
  fold("Accepted records and exception log",textOutput("harm_summary"),tags$div(class="actionrow",downloadButton("accepted","Accepted CSV"),downloadButton("exceptions","Exceptions CSV")),tags$h4("Exceptions"),DTOutput("exception_table"),tags$h4("Accepted"),DTOutput("accepted_table")),
  fold("Try your own reviewed concordance",tags$p("Upload both observations and mappings. Exact equivalence, evidence, year validity, supported units and non-conflicting keys are required."),fluidRow(column(6,fileInput("obs_file","National observations CSV",accept=".csv")),column(6,fileInput("map_file","Reviewed crosswalk CSV",accept=".csv"))),tags$div(class="actionrow",downloadButton("obs_template","Observations template"),downloadButton("map_template","Crosswalk template"))),
  caution("Human review","Review status is user-supplied, not certified by the application. No fuzzy matching or automatic disaggregation."))),
 tabPanel("Investigation priority",panel("Compare priorities and robustness",
  tags$p(class="leadline","Agricultural screening, not gap prediction. Change the weights to see which priorities remain robust."),
  fluidRow(column(4,sliderInput("w_area","Area / scale",0,100,50,step=5)),column(4,sliderInput("w_growth","Area growth",0,100,30,step=5)),column(4,sliderInput("w_breadth","Geographic breadth",0,100,20,step=5))),
  textOutput("weights"),
  fold("Advanced: period, reporting threshold and flags",fluidRow(column(4,selectInput("base_year","Baseline",2015:2023,selected=2020)),column(4,selectInput("end_year","Endpoint",2016:2024,selected=2024)),column(4,sliderInput("min_coverage","Minimum paired states",1,27,22,step=1))),checkboxInput("strict","Exclude endpoint b/d/u flags",FALSE)),
  fluidRow(column(6,tags$h4("Current score / 100"),plotOutput("priority_plot",height="320px")),column(6,tags$h4("Rank across alternative weights"),plotOutput("sensitivity_plot",height="320px"))),
  tags$p(class="smallhelp","Dot = current rank; line = best–worst rank across 231 weight combinations. Rank 1 is highest priority. The range is not a confidence interval."),
  uiOutput("priority_insight"),uiOutput("priority_queue"),
  fold("Full score table and scenario frequencies",DTOutput("priorities"),downloadButton("priority_csv","Download priorities CSV")),
  fold("Unranked crops — coverage audit",DTOutput("audit")),
  fold("Strict flag sensitivity",DTOutput("strict_table"),tags$p("Removes endpoint b/d/u records; estimated and provisional values remain. Relative rankings can change if the eligible set changes.")),
  fold("Method and limitations",tags$p("Scale = matched endpoint area; growth = annualised compound change; breadth = number of matched states with positive area. Each feature is percentile-ranked across eligible specialty crops; weights are normalised. Wheat is a reference. Weights are illustrative, not MUCF policy; area and breadth may correlate. Thresholds change the eligible set. Scenario frequencies are not probabilities.")),
  caution("Decision boundary","A crop with a high score is a candidate for investigation, not a confirmed gap. A crop lacking comparable data must not be assigned a low priority merely for missingness."))),
 tabPanel("Report",panel("Share the decision briefing",
  tags$p(class="leadline","One readable summary up front; full data, concordances, methods and audit trail in the appendix."),
  tags$div(class="focusbox",tags$h4("Current analysis"),textOutput("report_selection"),textOutput("report_model")),
  downloadButton("report","Download report (HTML)",class="btn-primary"),tags$p(class="smallhelp","Open in a browser and use Print / Save as PDF. The technical appendix is collapsed on screen and included when printing."),
  caution("Before sharing","Independent prototype. If you upload national data, the report includes those records; share only with authorised recipients.")))
 ),tags$footer(class="footer",credit,tags$p("Source: Eurostat apro_cpsh1 and historical pesticide sales aei_fm_salpest09; archived 19 December 2026.")))

server<-function(input,output,session){
 observeEvent(input$go_harm,updateTabsetPanel(session,"navigation",selected="Harmonisation"))
 observeEvent(input$go_priority,updateTabsetPanel(session,"navigation",selected="Investigation priority"))
 observeEvent(input$go_priority2,updateTabsetPanel(session,"navigation",selected="Investigation priority"))
 observeEvent(input$go_harm2,updateTabsetPanel(session,"navigation",selected="Harmonisation"))
 observeEvent(input$go_report,updateTabsetPanel(session,"navigation",selected="Report"))
 observeEvent(input$go_lead,{p<-model()$ranked; if(nrow(p)){updateSelectInput(session,"crop",selected=p$code[1]);updateSelectInput(session,"year",selected=model()$end);updateSelectInput(session,"measure",selected="area");updateTabsetPanel(session,"navigation",selected="Crop evidence")}})
 tab<-function(x,n=10)DT::datatable(x,options=list(pageLength=n,scrollX=TRUE),rownames=FALSE,escape=TRUE)
 selected<-reactive(subset(crop,crop_code==input$crop & year==as.integer(input$year) & measure==input$measure))
 cov<-reactive(subset(coverage,crop_code==input$crop & measure==input$measure))
 change<-reactive(subset(matched,crop_code==input$crop & measure==input$measure))
 selected_sales<-reactive(subset(sales,country_code==input$country & category_code==input$category))
 report_count<-reactive(sum(!is.na(selected()$value)))
 output$sum_metric<-renderText(if(report_count())paste(format(sum(selected()$value,na.rm=TRUE),big.mark=",",scientific=FALSE),unique(selected()$unit)) else "Not available")
 output$cover_metric<-renderText(paste0(report_count(),"/27"))
 output$change_metric<-renderText(if(is.na(change()$change_pct))"Not estimable" else paste0(change()$change_pct,"%"))
 output$summary<-renderText({x<-selected();paste("Missing:",sum(is.na(x$value)),"| zero:",sum(x$state=="reported_zero"),"| below precision:",sum(x$state=="reported_small"),"| 2020–24 matched states:",change()$paired_countries)})
 output$rank<-renderPlot({x<-selected();x<-head(x[!is.na(x$value),][order(x$value[!is.na(x$value)],decreasing=TRUE),],10);validate(need(nrow(x)>0,"No numeric observations"));credit_plot(ggplot(x,aes(reorder(country,value),value))+geom_col(fill="#247758")+coord_flip()+labs(x=NULL,y=unique(x$unit),title="Top reporting Member States"))})
 output$coverage<-renderPlot(credit_plot(ggplot(cov(),aes(year,reported))+geom_line(colour="#247758")+geom_point(colour="#247758")+scale_y_continuous(limits=c(0,27))+labs(x=NULL,y="Reporting states",title="Coverage over time")))
 output$country_table<-renderDT(tab(selected()));output$coverage_table<-renderDT(tab(subset(coverage,year==as.integer(input$year)&measure==input$measure),12))
 output$sales<-renderPlot({x<-selected_sales();validate(need(any(!is.na(x$value_kg)),"No numeric observations"));credit_plot(ggplot(x,aes(year,value_kg))+geom_line(colour="#247758")+geom_point(colour="#247758")+labs(x=NULL,y="kg sold",title="National sales"))})
 output$sales_table<-renderDT(tab(selected_sales()))
 output$bridge<-renderDT(tab(bridge,6));output$eppo<-renderDT(tab(eppo_candidates,2))
 harmonised<-reactive({
  validate(need(is.null(input$obs_file)==is.null(input$map_file),"Upload both observations and crosswalk, or neither for the demo."))
  a<-if(is.null(input$obs_file))file.path(root,"data/examples/pulse_observations.csv")else input$obs_file$datapath
  b<-if(is.null(input$map_file))file.path(root,"data/examples/pulse_crosswalk.csv")else input$map_file$datapath
  tryCatch(harmonise(read_upload(a),read_upload(b),targets,countries),error=function(e){validate(need(FALSE,paste("Crosswalk validation:",conditionMessage(e))))})
 })
 output$harm_summary<-renderText({x<-harmonised();paste(nrow(x$accepted),"accepted exact observations;",nrow(x$exceptions),"exceptions. Neither is automatically merged into the priority model.")})
 output$accepted_table<-renderDT(tab(harmonised()$accepted));output$exception_table<-renderDT(tab(harmonised()$exceptions))
 params<-reactive({w<-c(input$w_area,input$w_growth,input$w_breadth);validate(need(sum(w)>0,"Set at least one positive weight."),need(as.integer(input$base_year)<as.integer(input$end_year),"Baseline must precede endpoint."));list(w=w,min=input$min_coverage,base=as.integer(input$base_year),end=as.integer(input$end_year))})
 model<-reactive({a<-params();priority_model(crop,a$w,a$min,input$strict,a$base,a$end)})
 strict_model<-reactive({a<-params();priority_model(crop,a$w,a$min,TRUE,a$base,a$end)})
 output$weights<-renderText(paste("Normalised weights (area, growth, breadth):",paste(sprintf("%.1f%%",100*model()$weights),collapse=" / ")))
 output$brief_context<-renderText(paste0(model()$baseline,"–",model()$end," · EU-27 · ≥",model()$min_coverage," paired states · ",paste(sprintf("%.0f%%",model()$weights*100),collapse=" / ")," (area / growth / breadth)"))
 output$lead_crop<-renderText(if(nrow(model()$ranked))paste(unique(model()$ranked$crop[model()$ranked$rank==1]),collapse=" / ")else "None eligible")
 output$eligible_metric<-renderText(paste0(nrow(model()$ranked)," / ",nrow(model()$ranked)+nrow(model()$audit)))
 output$queue_metric<-renderText(nrow(model()$audit))
 output$brief_bars<-renderUI({p<-head(model()$ranked,5);if(!nrow(p))return(tags$p("No eligible crops under these assumptions."));tags$div(class="scoreboard",lapply(seq_len(nrow(p)),function(i)tags$div(class="scoreline",tags$span(p$crop[i]),tags$div(class="scoretrack",tags$div(class="scorefill",style=paste0("width:",max(0,min(100,p$score[i])),"%"))),tags$strong(sprintf("%.1f",p$score[i])))))})
 insight<-function(){p<-model()$ranked;if(!nrow(p))return(tags$div(class="focusbox",tags$h4("Resolve data coverage first"),tags$p("No crops meet these settings. Inspect the unranked queue.")));lead<-p[p$rank==1,];tags$div(class="focusbox",tags$h4(paste0(paste(lead$crop,collapse=" / ")," — investigate first")),tags$p(paste0(lead$crop[1]," ranks ",lead$best_rank[1],"–",lead$worst_rank[1]," across the weight grid (",sprintf("%.0f",lead$top3_scenarios_pct[1]),"% of scenarios in the top three). ",if(nrow(lead)>1)"Other crops tie for first at current weights. "else "", "Check crop-specific pest and authorisation evidence before drawing conclusions.")))}
 queue<-function(){a<-model()$audit;tags$div(class="queuebox",tags$strong("Data improvement queue"),tags$p(if(nrow(a))paste0(paste(a$crop,collapse=", "),": resolve coverage or baseline limitations; not ranked.")else "All illustrative candidates satisfy the selected eligibility rules."))}
 output$brief_next<-renderUI(insight());output$priority_insight<-renderUI(insight())
 output$brief_queue<-renderUI(queue());output$priority_queue<-renderUI(queue())
 output$sensitivity_plot<-renderPlot({x<-model()$ranked;validate(need(nrow(x)>0,"No eligible crops"));x$crop<-factor(x$crop,levels=rev(x$crop));credit_plot(ggplot(x,aes(y=crop))+geom_segment(aes(x=best_rank,xend=worst_rank,yend=crop),colour="#aec8b8",size=4,lineend="round")+geom_point(aes(x=rank),colour="#173d32",size=3)+scale_x_continuous(breaks=seq_len(nrow(x)),limits=c(0.7,max(1.3,nrow(x)+.3)))+labs(x="Rank (1 = highest)",y=NULL))})
 output$bridge_plot<-renderPlot({b<-bridge;b$short<-ifelse(b$crop_code=="P9000","Broad pulse group",b$crop);b$short<-factor(b$short,levels=c("Chickpeas","Lentils","Broad pulse group"));b$available<-ifelse(b$reported>0,"Reported","No reports");credit_plot(ggplot(b,aes(factor(year),short,fill=available))+geom_tile(colour="white",size=2)+geom_text(aes(label=paste0(reported,"/27")),colour="#19362e",fontface="bold")+scale_fill_manual(values=c("Reported"="#b9d9c6","No reports"="#f1e4cb"))+labs(x=NULL,y=NULL,fill=NULL,title="Numeric reporting coverage")+theme(legend.position="bottom",panel.grid=element_blank()))})
 output$accepted_metric<-renderText(nrow(harmonised()$accepted));output$exception_metric<-renderText(nrow(harmonised()$exceptions))
 output$harm_bar<-renderUI({h<-harmonised();n<-nrow(h$audit);a<-nrow(h$accepted);if(!n)return(tags$p("No input records."));tags$div(tags$div(style="height:16px;display:flex;border-radius:5px;overflow:hidden;background:#f1e4cb",tags$div(style=paste0("background:#26765b;width:",100*a/n,"%"))),tags$p(class="smallhelp",paste0(a," of ",n," accepted; ",n-a," withheld for review.")))})
 output$priority_plot<-renderPlot({x<-model()$ranked;validate(need(nrow(x)>0,"No eligible crops under these assumptions."));credit_plot(ggplot(x,aes(reorder(crop,score),score))+geom_col(fill="#247758")+coord_flip()+scale_y_continuous(limits=c(0,100))+labs(x=NULL,y="Relative score / 100",title=NULL))})
 display_rank<-function(x){y<-x[c("rank","crop","area_end_ha","annual_growth_pct","positive_members","paired","score","best_rank","worst_rank","top3_scenarios_pct")];roundcols<-vapply(y,is.numeric,logical(1));y[roundcols]<-lapply(y[roundcols],round,2);y}
 output$priorities<-renderDT(tab(display_rank(model()$ranked),12));output$audit<-renderDT(tab(model()$audit,12))
 output$strict_table<-renderDT(tab(display_rank(strict_model()$ranked),12))
 csv_download<-function(name,react)downloadHandler(filename=function()paste0("Morimoto_",name,".csv"),content=function(file)safe_csv(react(),file))
 output$download<-csv_download("crop_selection",selected);output$download_sales<-csv_download("national_sales",selected_sales)
 output$priority_csv<-csv_download("investigation_priority",reactive(model()$ranked))
 output$accepted<-csv_download("harmonised_records",reactive(harmonised()$accepted));output$exceptions<-csv_download("mapping_exceptions",reactive(harmonised()$exceptions))
 output$obs_template<-downloadHandler(filename=function()"Morimoto_observations_template.csv",content=function(file)file.copy(file.path(root,"data/templates/observations_template.csv"),file,overwrite=TRUE))
 output$map_template<-downloadHandler(filename=function()"Morimoto_crosswalk_template.csv",content=function(file)file.copy(file.path(root,"data/templates/crosswalk_template.csv"),file,overwrite=TRUE))
 output$report_selection<-renderText(paste(unique(selected()$crop),input$year,input$measure,"| national sales:",unique(selected_sales()$country)))
 output$report_model<-renderText(paste("Priority period",model()$baseline,"to",model()$end,"| eligible crops:",nrow(model()$ranked),"| harmonisation records:",nrow(harmonised()$audit)))
 output$report<-downloadHandler(filename=function()paste0("Morimoto_crop_protection_report_",Sys.Date(),".html"),contentType="text/html",content=function(file){
   build_report(file,selected(),cov(),model(),strict_model(),bridge,harmonised(),selected_sales(),manifest_text,if(is.null(input$obs_file))"Archived Eurostat pulse demonstration"else"User-supplied national observations and concordance (not independently verified)",eppo_candidates)
 })
}
shinyApp(ui,server)
