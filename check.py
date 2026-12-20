from machine import *
import importlib, machine
from contextlib import redirect_stdout
from io import StringIO
def check(keys,expect):
 go(keys.replace('|','\r'))
 buf=StringIO()
 with redirect_stdout(buf):display()
 screen=buf.getvalue()
 assert expect+'\n' in screen, (keys,expect,screen)
check('','PYTHON ][ '+version)
check('A="HELLO"|B=" WORLD"|PRINT(A+B)|','HELLO WORLD')
check('PRINT("VALUE="+STR(-42))|','VALUE=-42')
check('PRINT(LEN(A)+INT("15"))|','20')
check('EDIT|X=2|PRINT(X)|END|INSERT 2|X=X*3|LIST|','2 X=X*3')
check('RUN|','6')
check('DELETE 2|CHANGE 1|\x087|RUN|','7')
check('NEW|EDIT|S=""|FOR I IN RANGE(35):|  S=S+"X"|PRINT(LEN(S))|END|RUN|','35')
check('NEW|EDIT|N=INPUT()|PRODUCT=1|FOR I IN RANGE(1,N+1):|  PRODUCT=PRODUCT*I|PRINT(PRODUCT)|END|RUN|6|','720')
check('NEW|EDIT|X=3|WHILE X>0:|  IF X==2:|    PRINT("MIDDLE")|  ELSE:|    PRINT(X)|  X=X-1|END|RUN|','3\nMIDDLE\n1')
check('PRINT(-7//3)|PRINT(-7%3)|','-3\n>>> PRINT(-7%3)\n2')
if version>='0.7':
 check('SAVE TRY.PY|','OK')
 check('SAVE TRY.PY|','?D47')
 go('CATALOG\r');assert b'TRY.PY' in output
 importlib.reload(machine)
 check('LOAD TRY.PY|RUN|','3\nMIDDLE\n1')
 check('LOAD ABSENT.PY|','?D46')
 check('RUN|','3\nMIDDLE\n1')
 check('NEW|EDIT|'+'PRINT("XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX")|'*30+'PRINT(6789)|END|SAVE LONG.PY|NEW|LOAD LONG.PY|RUN|','6789')
if version>='0.8':
 check('NEW|EDIT|DEF FACT(N):|  IF N<2:|    RETURN 1|  RETURN N*FACT(N-1)|N=77|PRINT(FACT(6))|PRINT(N)|END|RUN|','720\n77')
 check('NEW|EDIT|DEF ADD(A,B):|  TEMP=A+B|  RETURN TEMP|TEMP="KEEP"|PRINT(ADD(20,22))|PRINT(TEMP)|END|RUN|','42\nKEEP')
if version>='0.9':
 check('LOAD DEMO.PY|RUN|','[2, 3, 4]\n9\n4\n9\n16')
 check('VALUES[1]=-8|PRINT(VALUES)|VALUES[-1]|SUM(VALUES)|','-2')
 check('PRINT(VALUES)|','[2, -8, 4]')
 check('VALUES[5]|','?9')
 check('NEW|EDIT|DEF DOUBLE(X):|  RETURN X*2|END|SAVE TOOLS.PY|NEW|EDIT|IMPORT TOOLS|PRINT(DOUBLE(31))|END|RUN|','62')
print('PASS',version)
check('LOAD BIG.PY|RUN|MEM|','300\n>>> MEM\nLINES: 302\nSOURCE FREE: 22763\nLAST RUN CODE: 3315\nCODE FREE: 13068')
