from machine import *
import subprocess,tempfile,sys,math,io,contextlib
def screen():
 b=io.StringIO()
 with contextlib.redirect_stdout(b):display()
 return b.getvalue()
def compare(src):
 with tempfile.TemporaryDirectory() as d:
  expected=subprocess.check_output([sys.executable,'-c',src],cwd=d,text=True).splitlines()
 go('NEW\rEDIT\r'+src.replace('\n','\r')+'\rEND\rRUN\r')
 actual=screen().rsplit('>>> RUN\n',1)[-1].split('\n>>>')[0].splitlines()
 print(actual,expected)
 assert len(actual)==len(expected)
 for a,b in zip(actual,expected):
  if a!=b:assert math.isclose(float(a),float(b),rel_tol=2e-8,abs_tol=1e-8)
if __name__=='__main__':
 compare('''import math
name = "Michael"
print(name.upper())
for i in range(1, 6):
    print(math.sqrt(i))''')
 compare('from math import sqrt\nprint(sqrt(81))')
 compare('import math\nprint(math.pi)')
 compare('print(" Hey ".strip().upper())\nprint("Hello".find("ll"))')
 compare('''f=open("TEST.TXT","w")
f.write("HELLO")
f.close()
f=open("TEST.TXT","r")
print(f.read())
f.close()''')
 print("PASS compatibility")
