from d2 import *
a.drive2=disk()
def test(s,expected):
 a.output.clear();a.go(s.replace('|','\r'))
 assert expected in a.output,(s,a.output[-180:])
 print('PASS',repr(s))
test('HELP|',b'HELP ?text')
test('HELP SAVE|',b'SAVE D2:')
test('HELP ?disk|',b'FILES DISK')
test('HELP ALL|',b'HARDWARE')
test('HELP SORTED|',b'print(sorted')
test('HELP BITS|',b'16-bit')
test('HELP SCREEN|',b'V inserts')
test('HELP(SOUND.MBPLAY)|',b'SOUND.MBPLAY(60,4)')
test('HELP(HGR.DRAW)|',b'HGR.DRAW(')
test('CATALOG|',b'46 FILES')
rows=a.output.decode().split('\r')
for row in rows[2:11]:assert len(row.split())==5 and len(row)<=79,row
test('CATALOG -L|  ',b'BLOCKS FREE')
assert a.output.count(b'MORE  SPACE')==2
test('CATALOG *.PY|',b'CHIME.PY')
assert b'.LIB' not in a.output
test('CATALOG D2|',b'273 BLOCKS FREE')
test('LOAD TOUR.PY|SAVE WORK.PY,D2|CATALOG D2 *.PY -L|',b'BYTES')
test('LOAD LINES.PY|',b'OK')
a.pause_at=a.labels['HWAIT']
test('RUN|',b'RUN')
assert a.c.pc==a.pause_at
a.pause_at=None
list.__setitem__(a.m,0xc000,160)
test('',b'Back in 80 columns')
test('UNLOAD HGR|LOAD CHIME.PY|RUN|',b'RUN\r>>>')
