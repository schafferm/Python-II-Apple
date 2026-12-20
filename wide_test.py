import machine as a
def rows():
 assert a.m.wide and not a.m.store80 and not a.m.page2
 for i in range(24):
  p=1024+128*(i%8)+40*(i//8)
  yield ''.join(chr(b&127) for pair in zip(a.m.aux[p:p+40],a.m[p:p+40]) for b in pair).rstrip()
a.go()
assert list(rows())[:4]==['PYTHON ][ 5.0','','TYPE HELP FOR COMMANDS','>>>'],list(rows())
s='0123456789'*9
a.go(s)
r=list(rows())
assert r[3]=='>>> '+s[:76] and r[4]==s[76:],r
a.go('\x08'*15+'Z')
assert list(rows())[3]=='>>> '+s[:75]+'Z'
a.go('\rNEW\rEDIT\r#'+s+'\rEND\rSCREEN\r')
print(list(rows())[:4])
assert any('#'+s[:71] in row for row in rows())
a.go('>')
assert any(s[63:] in row for row in rows()),list(rows())
a.go('\x1b')
for n in range(28):a.go(f'print({n})\r')
assert list(rows())[-3:]==['>>> print(27)','27','>>>'],list(rows())
print('PASS startup, interleaved 80 columns, wrap, backspace, editor and scroll')
a.feed=[]
a.go('LOAD SNAKE.PY\rRUN\r')
a.feed=[160]+[0]*56
a.go()
assert not a.m.wide and a.m[33]==40 and b'SCORE 1' in a.output
a.feed=[209]+[0]*12
a.go()
assert any('ORCHARD RUN' in r for r in rows()),list(rows())
print('PASS graphics to wide text')
