from machine import *
src=Path('manor.py').read_text()
go('NEW\rEDIT\r')
for line in src.splitlines():
 go(line+'\r')
go('END\r')
tail=m[labels['TAIL']]+256*m[labels['TAILH']]
assert bytes(m.aux[8192:tail])==b''.join(s+b'\0' for s in src.encode().splitlines() if s),tail
go('RUN\rgo north\rget silver key\rgo east\ropen chest\r')
assert output.endswith(b'YOU WIN!\r>>> '),output[-180:]
print('PASS keyboard entry through EDIT and win')
