"""Independent Python reference for the R priority model, using archived crop values."""
import csv, math, itertools, unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def read(n):
    with (ROOT/'data/derived'/f'{n}.csv').open() as f:return list(csv.DictReader(f))
def percentiles(v):
    if len(v)==1:return [.5]
    return [(sum(a<x for a in v)+.5*(sum(a==x for a in v)-1))/(len(v)-1) for x in v]
def ranks(v):
    v=[round(x,10) for x in v];return [1+sum(y>x for y in v) for x in v]
def reference(strict=False,weights=(.5,.3,.2),minimum=22,baseline=2020,end=2024):
    rows=read('crop_observations');out=[];audit=[]
    for c in sorted({r['crop_code'] for r in rows}-{'C1100'}):
        rr=[r for r in rows if r['crop_code']==c and r['measure']=='area']
        def endpoint(y):
            return {r['country_code']:r for r in rr if int(r['year'])==y and r['value']!='' and (not strict or not any(ch in r['flag'] for ch in 'bdu'))}
        a,b=endpoint(baseline),endpoint(end);g=sorted(set(a)&set(b));start=sum(float(a[k]['value']) for k in g);finish=sum(float(b[k]['value']) for k in g)
        if len(g)<minimum or start<=0:
            audit.append(dict(code=c,crop=rr[0]['crop'],paired=len(g)));continue
        out.append(dict(code=c,crop=rr[0]['crop'],paired=len(g),area_start_ha=start,area_end_ha=finish,annual_growth_pct=100*((finish/start)**(1/(end-baseline))-1),positive_members=sum(float(b[k]['value'])>0 for k in g)))
    if not out:return out,audit
    X=list(zip(*(percentiles([r[k] for r in out]) for k in ('area_end_ha','annual_growth_pct','positive_members'))))
    weights=[w/sum(weights) for w in weights]
    scores=[100*sum(x*w for x,w in zip(row,weights)) for row in X]
    rank=ranks(scores);grid=[(i/20,j/20,(20-i-j)/20) for i in range(21) for j in range(21-i)]
    assert len(grid)==231
    simulations=[ranks([100*sum(x*w for x,w in zip(row,weights)) for row in X]) for weights in grid]
    for i,row in enumerate(out):
        r=[s[i] for s in simulations]
        row.update(scale_component=X[i][0],growth_component=X[i][1],breadth_component=X[i][2],score=scores[i],rank=rank[i],best_rank=min(r),worst_rank=max(r),top3_scenarios_pct=100*sum(x<=3 for x in r)/len(r),prepared_by='Dr Juliano Morimoto')
    return sorted(out,key=lambda r:(r['rank'],r['code'])),audit
class Checks(unittest.TestCase):
    def test_default(self):
        p,a=reference();self.assertEqual(len(p),9);self.assertEqual({r['crop'] for r in a},{'Lentils','Chickpeas'});self.assertTrue(all(0<=r['score']<=100 for r in p));self.assertTrue(all(r['best_rank']<=r['rank']<=r['worst_rank'] for r in p))
    def test_weight_extremes(self):
        p,_=reference(weights=(1,0,0));self.assertEqual(p[0]['crop'],'Strawberries')
        p,_=reference(weights=(0,1,0));self.assertEqual(p[0]['crop'],'Blueberries')
    def test_strict(self):
        p,_=reference();q,_=reference(strict=True);a={r['code']:r['paired'] for r in p};self.assertTrue(all(r['paired']<=a[r['code']] for r in q))
    def test_ties(self):
        self.assertEqual(percentiles([1,1,3]),[.25,.25,1]);self.assertEqual(ranks([100,100,0]),[1,1,3])
if __name__=='__main__':
    for strict in [False,True]:
        p,a=reference(strict=strict)
        print('Strict:',strict,'eligible:',len(p),'audit:',a)
        for r in p:print(r['crop'],round(r['score'],3),r['rank'],r['best_rank'],r['worst_rank'],round(r['top3_scenarios_pct'],1),r['paired'])
        with (ROOT/'data/derived'/('priority_reference_strict.csv' if strict else 'priority_reference_default.csv')).open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(p[0]));w.writeheader();w.writerows(p)
    unittest.main(verbosity=2)
