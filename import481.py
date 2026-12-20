import importlib,machine as a
from testdisks import sector_map
a.po[:]=sector_map(a.Path('out/Python-II-v5.0.dsk').read_bytes(),True)
for pre in ['','IMPORT APPLE|NEW|','IMPORT SOUND|NEW|','LOAD TOUR.PY|RUN|','IMPORT FILE|','IMPORT HGR|','IMPORT SOUND|']:
 importlib.reload(a)
 a.pause_at=a.labels['HWAIT']
 a.go((pre+'IMPORT HGR|MODULES|HGR.CLEAR()|HGR.DRAW(0,0,279,191)|HGR.SHOW()|').replace('|','\r'))
 assert a.c.pc==a.pause_at and b'IMPORT HGR\rOK\r>>> MODULES\r' in a.output and b'HGR 2048' in a.output,a.output[-190:]
 a.pause_at=None
 list.__setitem__(a.m,0xc000,160)
 a.go('UNLOAD HGR\rimport hgr   \rMODULES\r')
 assert a.output.endswith(b'HGR 2048\r>>> '),a.output[-100:]
 print('PASS',pre or 'cold')
a.go('import apple\rimport nonsense\r')
print(a.output[-130:])
assert b'UNLOAD FIRST' in a.output and b'MODULE NOT FOUND' in a.output
importlib.reload(a)
a.go('MODULES\r')
a.m[0x2c00]=0xac
a.go('IMPORT HGR\r')
assert b'LIVE DATA' in a.output,a.output
a.go('NEW\rIMPORT HGR\r')
assert a.output.endswith(b'OK\r>>> ')
print('PASS live data protection')
