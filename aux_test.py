import machine as z
import importlib,io,contextlib
def view():
 b=io.StringIO()
 with contextlib.redirect_stdout(b):z.display()
 return b.getvalue()
for scenario in ('absent','busy','other','large'):
 importlib.reload(z)
 if scenario=='absent': z.ram=None
 if scenario=='busy':z.ram[1061]=1
 if scenario=='other':z.ram[1029]=65
 if scenario=='large':z.ram[1065]=200
 z.pause_at=z.labels["CACHEBOOT"]
 z.go()
 before=bytes(z.m.aux)
 z.pause_at=None
 z.go()
 assert 'STOPPED' in view() and bytes(z.m.aux)==before,(scenario,view())
 print('PASS startup refuses',scenario)
importlib.reload(z)
z.go('mem\r')
assert 'AUX CELLS FREE: 112' in view() and z.m[0xbf31]==0,view()
assert z.m[0xbf26:0xbf28]==z.m[0xbf10:0xbf12]
assert not (z.m.rdaux or z.m.wraux)
print('PASS standard empty simulated /RAM detached')
z.go('NEW\rEDIT\r')
for n in range(112):z.go(f'v{n}="string{n}"\r')
z.go('END\rRUN\rMEM\r')
assert 'AUX CELLS FREE: 0' in view(),view()
for n in range(112):
 z.go(f'print(v{n})\r')
 assert view().endswith(f'string{n}\n>>>\n'),view()
z.go('v45=0\rMEM\r')
assert 'AUX CELLS FREE: 1' in view(),view()
print('PASS all 112 compact variables, expansion and reclamation')
z.go('NEW\rEDIT\rgrid=[["RED","GREEN"],["BLUE","GOLD"]]\rfor i in range(40):\r    s=str(i)\rprint(grid[1][0])\rEND\rRUN\r')
assert view().endswith('BLUE\n>>>\n'),view()
print('PASS nested collection retention')
