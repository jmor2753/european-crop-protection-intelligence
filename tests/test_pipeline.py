import sys,csv,sqlite3,unittest,json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT))
import build
def data(name):
    with (ROOT/'data/derived'/f'{name}.csv').open() as f:return list(csv.DictReader(f))
class Tests(unittest.TestCase):
    def test_jsonstat_known(self):
        j=build.load('apro_cpsh1')
        self.assertEqual(build.one(j,dict(freq='A',crops='V2600',strucpro='AR_THS_HA',geo='DE',time=2024))[0],19.76)
    def test_zero_and_missing_distinct(self):
        r=data('crop_observations')
        self.assertTrue(any(x['value']=='0' or x['value']=='0.0' for x in r if x['state']=='reported_zero'))
        self.assertTrue(all(x['value']=='' for x in r if x['state'].startswith('missing')))
        self.assertTrue(all(x['value']!='' for x in r if x['state'].startswith('reported')))
    def test_keys_and_units(self):
        r=data('crop_observations')
        self.assertEqual(len(r),27*12*10*2)
        self.assertEqual(len({(x['country_code'],x['crop_code'],x['year'],x['measure']) for x in r}),len(r))
        for x in r:
            if x['value']!='': self.assertAlmostEqual(float(x['value']),1000*float(x['source_value']),places=4)
    def test_coverage_denominator(self):
        r=data('crop_observations')
        for q in data('crop_coverage'):
            rr=[x for x in r if all(x[k]==q[k] for k in ('crop_code','year','measure'))]
            self.assertEqual(len(rr),27)
            rep=[x for x in rr if x['value']!='']
            self.assertEqual(int(q['reported']),len(rep))
            self.assertEqual(int(q['missing']),27-len(rep))
            if rep:self.assertAlmostEqual(float(q['observed_member_state_sum']),sum(float(x['value']) for x in rep),places=3)
            else:self.assertEqual(q['observed_member_state_sum'],'')
    def test_matched_endpoints(self):
        r=data('crop_observations')
        for q in data('matched_change_2020_2024'):
            subset=[x for x in r if x['crop_code']==q['crop_code'] and x['measure']==q['measure'] and x['value']!='']
            a={x['country_code']:float(x['value']) for x in subset if x['year']=='2020'}
            b={x['country_code']:float(x['value']) for x in subset if x['year']=='2024'}
            g=set(a)&set(b);self.assertEqual(len(g),int(q['paired_countries']))
            if g:
                self.assertAlmostEqual(sum(a[k] for k in g),float(q['baseline_value']))
                self.assertAlmostEqual(sum(b[k] for k in g),float(q['end_value']))
    def test_classification_bridge(self):
        r={(x['crop_code'],x['year']):x for x in data('pulse_classification_check')}
        self.assertEqual(r[('P9000','2024')]['reported'],'27')
        self.assertEqual(r[('P9000','2025')]['reported'],'0')
        self.assertEqual(r[('P9100','2024')]['reported'],'0')
        self.assertEqual(r[('P9100','2025')]['reported'],'27')
    def test_sales_separate(self):
        r=data('pesticide_sales');self.assertEqual(len(r),27*10*7)
        self.assertNotIn('crop_code',r[0])
        self.assertTrue(all(q['value_kg']=='' for q in r if q['state'].startswith('missing')))
        with sqlite3.connect(ROOT/'data/derived/portfolio.sqlite') as con:
            self.assertEqual(con.execute('PRAGMA integrity_check').fetchone()[0],'ok')
            self.assertFalse(con.execute('PRAGMA foreign_key_check').fetchall())
            self.assertEqual(con.execute('SELECT count(*) FROM crop_observation').fetchone()[0],6480)
            self.assertEqual(con.execute('SELECT count(*) FROM pesticide_sale').fetchone()[0],1890)
    def test_dashboard_payload(self):
        html=(ROOT/'dashboard.html').read_text()
        j=json.loads(html.split('const D=',1)[1].split(';\nconst $',1)[0])
        self.assertEqual(len(j['crops']),6480);self.assertEqual(len(j['crosswalk']),6)
        self.assertEqual(len(j['sales']),1890)
if __name__=='__main__':unittest.main(verbosity=2)
