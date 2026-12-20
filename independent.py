"""Run frozen external expression probes, each from the same freshly booted machine."""
from pathlib import Path
import machine as a
import csv,json,copy,collections,sys
from testdisks import sector_map
a.po[:]=sector_map(Path('out/Python-II-v5.0.dsk').read_bytes(),True)
a.go()
mem,aux,bank,cpu,attrs=a.m[:],bytes(a.m.aux),bytes(a.m.bank),vars(a.c).copy(),vars(a.m).copy()
assert a.output.endswith(b'>>> ')
a.limit=1000000
hist=collections.Counter()
cases=json.loads(Path('bench/manifest.json').read_text())
assert len(cases)==len(set(x[0] for x in cases))==500
with open('external.csv','w',newline='') as f:
 w=csv.writer(f)
 w.writerow(['File','Adapted from','Expression','Desktop Python','Python II','Result'])
 for i,(expr,path,expected) in enumerate(cases,1):
  a.m[:]=mem
  vars(a.m).update(attrs)
  a.m.aux[:]=aux
  a.m.bank[:]=bank
  vars(a.c).update(cpu)
  a.output.clear()
  name=f'B{i:03}.PY'
  prog=Path('bench',name).read_text().strip()
  assert prog==f'print({expr})'
  try:
   a.go('EDIT\r'+prog+'\rEND\rRUN\r')
   txt=a.output.decode('ascii').rsplit('>>> RUN\r',1)[-1]
   actual=txt.removesuffix('>>> ').removesuffix('\r')
   status='PASS' if txt.endswith('>>> ') and actual==expected else 'ERROR' if '?' in actual else 'DIFFERENT'
  except TimeoutError:actual='instruction limit';status='TIMEOUT'
  hist[status]+=1
  w.writerow([name,path,expr,expected,actual,status])
  if i%50==0:print(i,hist,flush=True)
