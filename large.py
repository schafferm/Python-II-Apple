from machine import *
import importlib,machine
from io import StringIO
from contextlib import redirect_stdout
def send(s):
 go(s.replace('|','\r'))
def verify(s,expect):
 send(s)
 out=StringIO()
 with redirect_stdout(out):display()
 text=out.getvalue()
 assert expect+'\n' in text,(s[:40],expect,text)
def program(lines):
 send('NEW|EDIT|')
 for i in range(0,len(lines),15):send('|'.join(lines[i:i+15])+'|')
 send('END|')
def source():
 mem=machine.m
 end=mem[labels['TAIL']]+256*mem[labels['TAILH']]
 return bytes(mem.aux[0x2000:end])
def packed(lines):
 return ''.join(x+'\0' for x in lines).encode()
verify('MEM|','LINES: 0\nSOURCE FREE: 24576\nLAST RUN CODE: 0\nCODE FREE: 16383')
from d2 import disk as blank
data=blank()
lines=['X=0']+['X=X+1']*300+['PRINT(X)']
program(lines)
assert source()==packed(lines)
verify('RUN|','300')
verify('INSERT 257|X=X+5|RUN|','305')
lines.insert(256,'X=X+5')
assert source()==packed(lines)
verify('CHANGE 257|\x081|RUN|','301')
lines[256]='X=X+1'
verify('DELETE 258|RUN|','300')
del lines[257]
assert source()==packed(lines)
verify('INSERT 300|X=1//0|RUN|','?7 LINE 300')
verify('DELETE 300|INSERT 301|X=|RUN|','?S LINE 301')
verify('DELETE 301|MEM|','LINES: 302')
verify('SAVE ROUND.PY|','OK')
importlib.reload(machine)
machine.drive2=data
verify('LOAD ROUND.PY|RUN|','300')
assert source()==packed(lines)
send('MEM|')
display()
print('PASS 302 lines, packed storage, editor, error locations, disk round trip',flush=True)
lines=['X=1'+' '*76]*307+['PRINT(X)'+' '*7]
assert len(packed(lines))==24576
program(lines)
verify('MEM|','SOURCE FREE: 0')
verify('INSERT 1|X=0|','SOURCE FULL')
assert source()==packed(lines)
verify('SAVE D2:FULL.PY|','OK')
importlib.reload(machine)
machine.drive2=data
verify('LOAD D2:FULL.PY|MEM|','SOURCE FREE: 0')
assert source()==packed(lines)
verify('RUN|','1')
send('UNDO|')
assert source()==packed(lines[:-1])
print('PASS 24576-byte file',flush=True)
program(['X=1+2+3+4+5+6+7+8+9+10']*400)
verify('RUN|','BYTECODE FULL LINE '+str(16383//44+1))
print('PASS compiled code guard')
# Simulate an oversized program in the test volume, leaving the disk image intact.
entry=data.index(b'FULL.PY',1024,3072)-1
data[entry+21:entry+24]=bytes([0,97,0])
before=source()
verify('LOAD D2:FULL.PY|','SOURCE FULL')
assert before==source()
verify('NEW|EDIT|DEF F(X):|  RETURN X|PRINT(F(2)//0)|END|RUN|','?7 LINE 3')
verify('NEW|EDIT|X=1|WHILE 1//X:|  X=0|END|RUN|','?7 LINE 2')
print('PASS preserved source and call/loop error locations')
