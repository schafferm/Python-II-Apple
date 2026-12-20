"""Compare interactive runs using the actual shipped disk and the same source on desktop Python."""
from pathlib import Path
import machine as a
from testdisks import sector_map
import difflib,subprocess,sys
a.po[:]=sector_map(Path('out/Python-II-v5.0.dsk').read_bytes(),True)
a.go('LOAD MANOR.PY\r')
tail=a.m[a.labels['TAIL']]+256*a.m[a.labels['TAILH']]
assert bytes(a.m.aux[8192:tail])==b''.join(s+b'\0' for s in Path('manor.py').read_bytes().splitlines() if s)
def play(name, commands):
    expected=subprocess.check_output([sys.executable,'-I','manor.py'],input='\n'.join(commands)+'\n',text=True)
    a.output.clear()
    a.go('RUN\r')
    for cmd in commands:
        a.go(cmd+'\r')
    got=a.output.decode().replace('\r','\n')
    assert got.startswith('RUN\n') and got.endswith('>>> '),got[-260:]
    got=got[4:-4]
    for cmd in commands:
        got=got.replace('\n> '+cmd+'\n','\n> ',1)
    if got!=expected:
        raise AssertionError(''.join(difflib.unified_diff(expected.splitlines(True),got.splitlines(True)))[:700])
    print('PASS',name,len(commands),'commands,',len(expected),'characters')
play('short win',['go north','get silver key','go east','open chest'])
play('all rooms',['','go','get','inventory','go south','get rock','get torch','get torch','  GO   EAST  ','get apple','go north','open','go west','get silver key','inventory','go south','go east','go north','open'])
play('quit',['look','inventory','quit'])
play('reclaim',['get torch']+['get thing '+str(i) for i in range(65)]+['inventory','quit'])
a.go('LOAD STATS.PY\rRUN\r')
assert a.output.endswith(b'4\r4\r4\r>>> '),a.output[-100:]
print('PASS normal VM after game')
