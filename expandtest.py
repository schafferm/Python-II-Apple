from d2 import *
import build
a.drive2=disk()
p,c=build.po,build.cursor
build.po=a.drive2
build.cursor=7
src=('#'+'x'*98+'\n')*330+'import math\nd={\n "n":81\n}\nprint(math.isqrt(d["n"]))\n'
build.fileadd(0,'BIGRUN.PY',src)
a.drive2[1061]=1
a.drive2[1028+39:1028+78]=a.drive2[1145:1184]
a.drive2[1145:1184]=bytes(39)
build.po,build.cursor=p,c
check=lambda s: send(s)
send('XRUN D2:BIGRUN.PY|')
assert b'\r9\r>>>' in a.output,a.output[-100:]
print('PASS stream',len(src))
import importlib
p4=a.drive2
p4[1028:1044]=b'\xf5RAM4X'.ljust(16,b'\0')
importlib.reload(a)
a.expansion=p4
send('XRUN S4:BIGRUN.PY|')
assert b'\r9\r>>>' in a.output,a.output[-150:]
print('PASS ProDOS expansion slot 4',len(src))
