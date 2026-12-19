"""Rebuild the portfolio from immutable Eurostat JSON-stat snapshots (Python 3 standard library only)."""
import argparse,csv,hashlib,itertools,json,math,sqlite3,urllib.parse,urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parent
CFG=json.loads((ROOT/'config.json').read_text())
RAW=ROOT/'data/raw'; OUT=ROOT/'data/derived'
BASE='https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/'
def urls():
    common=[('lang','EN'),('sinceTimePeriod',min(CFG['years'])),('untilTimePeriod',max(CFG['years']))]
    return {'apro_cpsh1':BASE+'apro_cpsh1?'+urllib.parse.urlencode(common+[('crops',x) for x in CFG['crops']]+[('strucpro',x) for x in CFG['measures']]),'aei_fm_salpest09':BASE+'aei_fm_salpest09?'+urllib.parse.urlencode(common),'pulse_classification_check':BASE+'apro_cpsh1?'+urllib.parse.urlencode([('lang','EN'),('sinceTimePeriod',2024),('untilTimePeriod',2025)]+[('crops',x) for x in ['P9000','P9100','P9200']]+[('strucpro','AR_THS_HA')])}
def validate(j):
    assert j.get('class')=='dataset' and j.get('version')=='2.0', 'Not a JSON-stat dataset; API error or changed schema'
    assert len(j['id'])==len(j['size'])
    for axis,n in zip(j['id'],j['size']):
        assert sorted(j['dimension'][axis]['category']['index'].values())==list(range(n)),f'Non-contiguous index for {axis}'
    for key in ('value','status'):
        vals=j.get(key,{})
        assert isinstance(vals,dict),f'Expected sparse JSON-stat object for {key}'
        assert all(0<=int(k)<math.prod(j['size']) for k in vals),f'Out of bounds {key}'
def load(code):
    j=json.loads((RAW/(code+'.json')).read_text());validate(j);return j
def fetch():
    for code,url in urls().items():
        with urllib.request.urlopen(url,timeout=60) as resp: data=resp.read()
        validate(json.loads(data)); p=RAW/(code+'.json'); tmp=p.with_suffix('.tmp'); tmp.write_bytes(data); tmp.replace(p)
def one(j,coord):
    i=0
    for axis,n in zip(j['id'],j['size']):
        i=i*n+j['dimension'][axis]['category']['index'][str(coord[axis])]
    key=str(i); v=j['value'].get(key); flag=j.get('status',{}).get(key,'')
    if v is not None:
        assert isinstance(v,(int,float)) and math.isfinite(v) and v>=0
    return v,flag,'reported_small' if v==0 and 'n' in flag.split('|')[0] else 'reported_zero' if v==0 else 'reported' if v is not None else 'missing_flagged' if flag else 'missing_unflagged'
def label(j,axis,code):return j['dimension'][axis]['category']['label'][str(code)]
def write_csv(path,rows):
    assert rows
    with path.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def build():
    OUT.mkdir(exist_ok=True)
    crop,pest=load('apro_cpsh1'),load('aei_fm_salpest09')
    assert set(crop['id'])=={'freq','crops','strucpro','geo','time'}
    assert set(pest['id'])=={'freq','pesticid','unit','geo','time'}
    countries=sorted(CFG['eu27'],key=lambda x:label(crop,'geo',x))
    crop_rows=[]; pest_rows=[]
    for g,c,y,m in itertools.product(countries,CFG['crops'],CFG['years'],CFG['measures']):
        v,flag,state=one(crop,{'freq':'A','geo':g,'crops':c,'time':y,'strucpro':m})
        unit='ha' if m=='AR_THS_HA' else 'tonnes'
        crop_rows.append(dict(country_code=g,country=label(crop,'geo',g),crop_code=c,crop=label(crop,'crops',c),year=y,measure='area' if unit=='ha' else 'production',source_measure=m,source_value=v,source_unit='thousand '+unit,value=None if v is None else round(v*1000,6),unit=unit,flag=flag,state=state))
    for g,y,k in itertools.product(countries,CFG['years'],CFG['pesticide_categories']):
        v,flag,state=one(pest,{'freq':'A','geo':g,'pesticid':k,'time':y,'unit':'KG'})
        pest_rows.append(dict(country_code=g,country=label(pest,'geo',g),year=y,category_code=k,category=label(pest,'pesticid',k),value_kg=v,flag=flag,state=state))
    # Coverage is a data-availability indicator, not a measure of actual crop absence.
    coverage=[]
    for c,y,m in itertools.product(CFG['crops'],CFG['years'],['area','production']):
        rr=[r for r in crop_rows if r['crop_code']==c and r['year']==y and r['measure']==m]
        rep=[r for r in rr if r['value'] is not None]
        coverage.append(dict(crop_code=c,crop=rr[0]['crop'],year=y,measure=m,expected=len(rr),reported=len(rep),missing=len(rr)-len(rep),reported_zero=sum(r['state']=='reported_zero' for r in rr),reported_small=sum(r['state']=='reported_small' for r in rr),flagged=sum(bool(r['flag']) for r in rr),coverage_pct=round(100*len(rep)/len(rr),2),observed_member_state_sum=round(sum(r['value'] for r in rep),3) if rep else None,unit=rr[0]['unit']))
    # Endpoint comparisons for identical countries only: no implicit zero imputation.
    change=[]
    for c,m in itertools.product(CFG['crops'],['area','production']):
        yy=[r for r in crop_rows if r['crop_code']==c and r['measure']==m]
        a={r['country_code']:r['value'] for r in yy if r['year']==2020 and r['value'] is not None}
        b={r['country_code']:r['value'] for r in yy if r['year']==2024 and r['value'] is not None}
        paired=set(a)&set(b); s0=sum(a[g] for g in paired);s1=sum(b[g] for g in paired)
        change.append(dict(crop_code=c,crop=yy[0]['crop'],measure=m,baseline_year=2020,end_year=2024,paired_countries=len(paired),expected_countries=27,baseline_value=round(s0,3) if paired else None,end_value=round(s1,3) if paired else None,change_pct=round(100*(s1-s0)/s0,2) if s0>0 else None,unit=yy[0]['unit'],paired_country_codes=' '.join(sorted(paired))))
    for name,rows in [('crop_observations',crop_rows),('pesticide_sales',pest_rows),('crop_coverage',coverage),('matched_change_2020_2024',change)]:write_csv(OUT/(name+'.csv'),rows)
    # Keep country-level sales in a separate fact table; never allocate them to individual crops.
    db=OUT/'portfolio.sqlite'
    if db.exists(): db.unlink()
    con=sqlite3.connect(db)
    con.executescript("""PRAGMA foreign_keys=ON;
    CREATE TABLE country(country_code TEXT PRIMARY KEY,country TEXT NOT NULL);
    CREATE TABLE crop(crop_code TEXT PRIMARY KEY,crop TEXT NOT NULL);
    CREATE TABLE pesticide_category(category_code TEXT PRIMARY KEY,category TEXT NOT NULL);
    CREATE TABLE crop_observation(country_code TEXT REFERENCES country,crop_code TEXT REFERENCES crop,year INTEGER,measure TEXT CHECK(measure IN ('area','production')),value REAL CHECK(value>=0),unit TEXT NOT NULL,source_measure TEXT NOT NULL,source_value REAL,source_unit TEXT NOT NULL,flag TEXT NOT NULL,state TEXT NOT NULL,PRIMARY KEY(country_code,crop_code,year,measure));
    CREATE TABLE pesticide_sale(country_code TEXT REFERENCES country,category_code TEXT REFERENCES pesticide_category,year INTEGER,value_kg REAL CHECK(value_kg>=0),flag TEXT NOT NULL,state TEXT NOT NULL,PRIMARY KEY(country_code,category_code,year));
    CREATE INDEX crop_by_year ON crop_observation(year,crop_code,measure);
    CREATE INDEX sales_by_year ON pesticide_sale(year,category_code);
    """)
    con.executemany('INSERT INTO country VALUES(?,?)',[(g,label(crop,'geo',g)) for g in countries])
    con.executemany('INSERT INTO crop VALUES(?,?)',[(c,label(crop,'crops',c)) for c in CFG['crops']])
    con.executemany('INSERT INTO pesticide_category VALUES(?,?)',[(k,label(pest,'pesticid',k)) for k in CFG['pesticide_categories']])
    con.executemany('INSERT INTO crop_observation VALUES(?,?,?,?,?,?,?,?,?,?,?)',[tuple(r[k] for k in ('country_code','crop_code','year','measure','value','unit','source_measure','source_value','source_unit','flag','state')) for r in crop_rows])
    con.executemany('INSERT INTO pesticide_sale VALUES(?,?,?,?,?,?)',[tuple(r[k] for k in ('country_code','category_code','year','value_kg','flag','state')) for r in pest_rows])
    assert con.execute('PRAGMA foreign_key_check').fetchall()==[]
    con.commit();con.close()
    pulse=load('pulse_classification_check')
    crosswalk=[]
    for c,y in itertools.product(['P9000','P9100','P9200'],[2024,2025]):
        rr=[one(pulse,{'freq':'A','geo':g,'crops':c,'time':y,'strucpro':'AR_THS_HA'}) for g in countries]
        vals=[v for v,f,s in rr if v is not None]
        crosswalk.append(dict(crop_code=c,crop=label(pulse,'crops',c),year=y,reported=len(vals),expected=27,observed_area_ha=round(sum(vals)*1000,3) if vals else None,interpretation='Broad historical group; not equivalent to either constituent crop' if c=='P9000' else 'Separate crop series; cannot backfill from broad group'))
    write_csv(OUT/'pulse_classification_check.csv',crosswalk)
    manifest={code:{'query':url,'source_updated':load(code).get('updated'),'sha256':hashlib.sha256((RAW/(code+'.json')).read_bytes()).hexdigest()} for code,url in urls().items()}
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2))
    payload={'crops':crop_rows,'sales':pest_rows,'coverage':coverage,'change':change,'crosswalk':crosswalk,'manifest':manifest,'config':CFG}
    template=(ROOT/'docs/dashboard_template.html').read_text()
    (ROOT/'dashboard.html').write_text(template.replace('/*__DATA__*/',json.dumps(payload,separators=(',',':')).replace('</','<\\/')))
    print(f'{len(crop_rows)} crop cells, {len(pest_rows)} sales cells; {len(coverage)} coverage rows, {len(change)} matched comparisons.')
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--refresh',action='store_true');args=ap.parse_args()
    if args.refresh:fetch()
    build()
