"""Additional regression checks outside the numbered compatibility set."""
import machine as a, importlib, subprocess, sys
from pathlib import Path
from testdisks import sector_map
def reset():
    a.po[:]=sector_map(Path('out/Python-II-v4.8.dsk').read_bytes(),True)
    importlib.reload(a)
    a.go()
def run(keys,expect):
    a.output.clear()
    a.go(keys.replace('|','\r'))
    out=a.output.decode().replace('\r','\n')
    assert out.endswith(expect+'\n>>> '),(keys,out[-200:])
def stored(src,expect):
    run('NEW|EDIT|'+src+'|END|RUN|',expect)
reset()
run('LOAD TOUR.PY|RUN|',subprocess.check_output([sys.executable,'tour.py'],text=True).rstrip())
print('PASS tour vs desktop')
reset()
stored('class A:|    def value(self):|        return 2|class B(A):|    def value(self):|        return 7|class C(B):|    pass|a=A()|b=B()|c=C()|print(a.value(),b.value(),c.value())','2 7 7')
print('PASS class dispatch')
run('NEW|EDIT|def scale(x):|    return x*3|END|SAVE SCALE.PY|','OK')
stored('import scale|print(scale.scale(8))','24')
run('SAVE MAIN.PY|NEW|LOAD MAIN.PY|RUN|','24')
print('PASS qualified external .PY module and save/reload')
reset()
stored('import os|os.mkdir("WORK")|print(os.listdir("WORK"))','[]')
run('NEW|EDIT|print("subdirectory")|END|SAVE WORK/HELLO.PY|NEW|LOAD WORK/HELLO.PY|RUN|','subdirectory')
run('print(os.listdir("WORK"))|',"['HELLO.PY']")
print('PASS ProDOS relative directory save/load/list')
reset()
stored('a=[]|for i in range(35):|    a.append([i])|print(a[34][0])','34')
run('SAVE HOLD.PY|HELP(MATH.SQRT)|print(a[31][0])|','31')
print('PASS 36 simultaneously live collections across save and help')
reset()
for expr in ['"012345"[::-1]','[1,2,3,4,5][1:5:2]','"abcdef"[-2::-2]','"test"[2:2]','"apple"[10:-10:-1]','"x" not in "apple"','"el" in "Hello"','"{}:{}".format("X",5)','f"{True} {None}"','[i for i in range(6) if i%2]']:
    stored('print('+expr+')',str(eval(expr)))
print('PASS stride, string membership, formatting, filters')
reset()
stored('import sys|print("hello")|sys.exit()|print("unreachable")','hello')
print('PASS sys.exit')
