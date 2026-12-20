import machine as a
from testdisks import sector_map
from pathlib import Path
def disk():
 p=bytearray(143360)
 p[1024:3072]=a.po[1024:3072]
 for b in range(2,6):
  i=b*512+4+39*(b==2)
  p[i:(b+1)*512]=bytes((b+1)*512-i)
 p[1028:1044]=b'\xf6PYDATA'.ljust(16,b'\0')
 p[1061:1063]=b'\0\0'
 for j in range(7,280):p[3072+j//8]|=128>>(j%8)
 return p
def send(s):
 a.output.clear();a.go(s.replace('|','\r'));print(a.output[-135:])
if __name__=='__main__':
 a.drive2=disk()
 Path('out/Python-II-Data.dsk').write_bytes(sector_map(a.drive2))
 send('LOAD TOUR.PY|SAVE D2:TEST.PY|')
 print(a.m[a.labels['BOOTSLOT']],a.m[0xbf30:0xbf35])
 send('CATALOG D2|')
 send('NEW|LOAD TEST.PY,D2|RUN|')
