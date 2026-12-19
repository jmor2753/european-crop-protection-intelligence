"""Render the one-page analytical brief from derived data. Requires reportlab."""
from pathlib import Path
import csv
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Table,TableStyle
ROOT=Path(__file__).resolve().parents[1]
def rows(n):
 with (ROOT/'data/derived'/f'{n}.csv').open() as f:return list(csv.DictReader(f))
crop=rows('crop_observations');sales=rows('pesticide_sales');changes={r['crop_code']:r for r in rows('matched_change_2020_2024') if r['measure']=='area'}
bridge={(r['crop_code'],r['year']):r for r in rows('pulse_classification_check')}
green=colors.HexColor('#173d32');muted=colors.HexColor('#526b60');light=colors.HexColor('#edf4ef')
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='T',fontName='Helvetica-Bold',fontSize=23,leading=26,textColor=green,spaceAfter=8))
styles.add(ParagraphStyle(name='S',fontName='Helvetica',fontSize=10,leading=13,textColor=muted,spaceAfter=13))
styles.add(ParagraphStyle(name='H',fontName='Helvetica-Bold',fontSize=12,leading=15,textColor=green,spaceBefore=10,spaceAfter=5))
styles.add(ParagraphStyle(name='P',fontName='Helvetica',fontSize=10,leading=14,spaceAfter=5))
styles.add(ParagraphStyle(name='Foot',fontName='Helvetica',fontSize=8.3,leading=11,textColor=muted,spaceBefore=7))
p=lambda x,sty='P':Paragraph(x,styles[sty])
f=lambda x:f"{float(x):,.0f}" if x else "No data"
story=[p('European crop &amp; plant protection data','T'),p('Dr Juliano Morimoto / Independent portfolio prototype / December 2026','S'),
p('<b>Purpose.</b> Demonstrate how public Eurostat data can be converted into validated crop-area sheets, cross-country comparisons and a quality-control workflow relevant to MUCF. Selected specialty crops are illustrative, not official minor-use classifications.'),
p('01  /  Changing crop area','H')]
ct=[['Crop','2020 area (ha)','2024 area (ha)','Change','Matched states']]
for code in ['F3300','S0000','V2600']:
 r=changes[code];ct.append([r['crop'],f(r['baseline_value']),f(r['end_value']),f"{float(r['change_pct']):+.1f}%",r['paired_countries']+'/27'])
def table(t,widths):
 z=Table(t,colWidths=widths,repeatRows=1,hAlign='LEFT')
 z.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),green),('TEXTCOLOR',(0,0),(-1,0),colors.white),('FONTNAME',(0,0),(-1,0),'Helvetica-Bold'),('FONTNAME',(0,1),(-1,-1),'Helvetica'),('FONTSIZE',(0,0),(-1,-1),9),('ROWBACKGROUNDS',(0,1),(-1,-1),[light,colors.white]),('BOTTOMPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),7),('ALIGN',(1,1),(-1,-1),'RIGHT')]))
 return z
story += [table(ct,[116,102,102,80,94]),Spacer(1,5),p('Matched country sets avoid comparing different panels. Descriptive trends do not establish pesticide demand or causation; check source flags and national metadata.'),
p('02  /  Classification discontinuity: dry pulses','H')]
bt=[['Eurostat crop code','2024 members','2024 area (ha)','2025 members','2025 area (ha)']]
for c,lab in [('P9000','P9000 Broad dry pulses'),('P9100','P9100 Lentils'),('P9200','P9200 Chickpeas')]:
 a,b=bridge[c,'2024'],bridge[c,'2025'];bt.append([lab,a['reported']+'/27',f(a['observed_area_ha']),b['reported']+'/27',f(b['observed_area_ha'])])
story += [table(bt,[154,85,85,85,85]),Spacer(1,5),p('The broad historical category cannot be treated as equivalent to its individual constituent crops. New numeric series in 2025 do not establish new crop cultivation. A verified source-level crosswalk and national records are required.'),
p('03  /  Data quality and decision limits','H'),p(f"<b>{len(crop):,}</b> expected crop cells; <b>1,111</b> missing; <b>767</b> below reporting precision (0n), distinct from <b>521</b> reported zeros without n. <b>{len(sales):,}</b> pesticide-sales cells; <b>199</b> missing. National sales are retained separately: they cannot be assigned to particular crops."),
p('Recommended next steps','H'),p('Validate crop nomenclature with national experts, obtain permissioned minor-use inventories and EUMUDA data, then agree a stakeholder-led prioritisation approach. Do not interpret missing records as missing authorisations.'),
p('Sources: Eurostat <link href="https://ec.europa.eu/eurostat/databrowser/product/page/apro_cpsh1" color="#247758">apro_cpsh1</link> and <link href="https://ec.europa.eu/eurostat/databrowser/product/page/aei_fm_salpest09" color="#247758">aei_fm_salpest09</link>, archived 19 December 2026. Full queries, flags, code and provenance included in repository. No EUMUDA data accessed. Not an official EPPO/MUCF output.','Foot')]
SimpleDocTemplate(str(ROOT/'docs/analytical_brief.pdf'),pagesize=A4,rightMargin=49,leftMargin=49,topMargin=40,bottomMargin=36,title='European crop and plant protection data - analytical brief').build(story)
