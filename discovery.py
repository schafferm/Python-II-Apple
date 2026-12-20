from compatibility import *
def ask(cmd):
 go(cmd+'\r')
 return screen().rsplit('>>> '+cmd+'\n',1)[-1].split('\n>>>\n')[0]
files=ask('LIBRARIES')
print(files)
for mod in sorted(set(m for m,k,n in exports)):
 assert mod+'.' in files
 listing=ask('dir('+mod.lower()+')')
 for m1,k,n in exports:
  if m1!=mod:continue
  assert k+'(' in listing,(k,listing)
  sig,brief,example=next(line.split('|') for line in Path('help.txt').read_text().splitlines() if line.startswith(k+'('))
  a=ask('help('+mod.lower()+'.'+k.lower()+')')
  assert mod+'.'+sig in a and brief in a and example in a,(k,a)
 print('PASS',mod,flush=True)
assert 'CIRCLE CONSTANT' in ask('help(math.pi)')
assert 'UNKNOWN' in ask('help(math.xyz)')
assert 'UNKNOWN' in ask('dir(zzz)')
assert 'MATH' not in ask('MODULES')
go('LOAD HELLO.PY\rf=open("GUIDET.TXT","w")\r')
assert 'CIRCLE(' in ask('dir(apple)')
assert 'APPLE.LINE(' in ask('help(apple.line)')
go('f.write("TEST")\rf.close()\rf=open("GUIDET.TXT","r")\r')
assert 'TEST' in ask('print(f.read())')
go('f.close()\r')
assert 'MICHAEL' in ask('RUN'),screen()
print('PASS',len(exports),'exports, PI, unknown names, open file and program retention')
