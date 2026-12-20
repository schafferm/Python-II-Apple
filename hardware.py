from compatibility import *
go('LOAD HELLO.PY\rSCREEN\rj\r\x08\x08X\r\x1bLIST\r')
assert 'MichaeX' in screen()
go('new\redit\rx=1\rprint(x)\rend\rbreak 1\rrun\rsc')
assert '#2 S STEP' in screen() and '\n1\n' in screen()
import machine
machine.pause_at=labels['HALT']
go('BREAK 0\rLOAD ART.PY\rRUN\r')
assert m[34]==20 and m[0x400+128+20]&15==15
machine.pause_at=None
go('text()\r')
assert m[34]==0
m[0xc438:0xc440]=bytes.fromhex('a9 03 85 38 a9 06 85 36')
m[0xc0c3]=165
m[0xc0a9]=24
m[0xc0a8]=65
go('ieee(4)\rrx(2)\rtx(2,66)\r')
print(screen()[-150:])
assert '\n165\n' in screen() and '\n65\n' in screen() and m[0xc0a8]==66
print('PASS editor, debugger, graphics, mocked card registers')
