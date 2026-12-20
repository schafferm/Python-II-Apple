import csv,math,collections
from pathlib import Path
def rows(name):
 with open(name,newline='') as f:return list(csv.DictReader(f))
old,new=rows('baseline.csv'),rows('external.csv')
assert len(old)==len(new)==500
counts=collections.Counter()
with open('comparison.csv','w',newline='') as f:
 w=csv.writer(f)
 w.writerow(['File','4.8.1','5.0','Scalar close only','Expression','Expected','Observed'])
 for a,b in zip(old,new):
  assert all(a[k]==b[k] for k in ('File','Expression','Desktop Python'))
  counts[a['Result'],b['Result']]+=1
  close=False
  if b['Result']=='DIFFERENT':
   try:close=math.isclose(float(b['Desktop Python']),float(b['Python II']),rel_tol=1e-7,abs_tol=1e-12)
   except ValueError:pass
  w.writerow([b['File'],a['Result'],b['Result'],close,b['Expression'],b['Desktop Python'],b['Python II']])
print(counts)
print('Different output but numerically close for scalar values',sum(r['Scalar close only']=='True' for r in rows('comparison.csv')))
