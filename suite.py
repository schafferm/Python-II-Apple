import machine as apple
import testdisks,importlib,sys,subprocess,tempfile,io,contextlib,csv
from pathlib import Path
testdisks.make()
names=Path('cases.txt').read_text().splitlines()
assert len(names)==250
with open('compatibility.csv','w',newline='') as f:
 w=csv.writer(f)
 w.writerow(['Disk','File','Feature','Result','Desktop Python','Python II'])
 for i,item in enumerate(names):
  disk=i//6+1
  filename=f'P{i+1:03}.PY'
  title=item.split('|')[0]
  source=Path('programs',filename).resolve()
  with tempfile.TemporaryDirectory() as tmp:
   expected=subprocess.check_output([sys.executable,'-I',str(source)],cwd=tmp,text=True,timeout=10).rstrip('\n')
  apple.po[:]=testdisks.sector_map(Path('out',f'Python-II-Tests-{disk}.dsk').read_bytes(),True)
  importlib.reload(apple)
  try:
   apple.go('LOAD '+filename+'\rRUN\r')
   out=io.StringIO()
   with contextlib.redirect_stdout(out):apple.display()
   txt=out.getvalue()
   assert 'OK\n>>> RUN\n' in txt and txt.endswith('>>>\n'),txt[-120:]
   actual=txt.rsplit('>>> RUN\n',1)[1].removesuffix('>>>\n').rstrip('\n')
  except Exception as e:actual='ERROR '+str(e)
  status='PASS' if actual==expected else 'FAIL'
  print(i+1,status,title,repr(actual) if status=='FAIL' else '',flush=True)
  w.writerow([disk,filename,title,status,expected,actual])
  f.flush()
rows=list(csv.DictReader(open('compatibility.csv')))
print('Passed',sum(r['Result']=='PASS' for r in rows),'of',len(rows))
assert len(rows)==250 and all(r['Result']=='PASS' for r in rows)
