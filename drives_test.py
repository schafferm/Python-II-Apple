from d2 import *
import importlib
def check(s,ok):
 send(s)
 assert ok in a.output,(ok,a.output[-160:])
check('NEW|EDIT|print(7)|END|SAVE D2:NO.PY|',b'?D')
assert b'NO.PY' not in a.po[1024:3072]
importlib.reload(a)
a.drive2=disk()
base=bytes(a.po)
check('LOAD TOUR.PY|SAVE D2:WORK.PY|',b'OK\r>>> ')
check('CATALOG D2|',b'WORK.PY ')
check('NEW|LOAD WORK.PY,D2|RUN|',b'SILVER KEY')
check('XRUN D2:WORK.PY|',b'SILVER KEY')
check('NEW|EDIT|import os|os.mkdir("D2:SUB")|with open("D2:SUB/LOG.TXT","w") as f:|    f.write("DRIVE TWO")|with open("D2:SUB/LOG.TXT") as f:|    print(f.read())|print(os.listdir("D2:SUB"))|END|RUN|',b'DRIVE TWO\r[\'LOG.TXT\']')
check('SAVE SUB/TEST.PY,D2|',b'OK\r>>> ')
assert bytes(a.po)==base
print('PASS D2 paths, no writes to boot disk')
