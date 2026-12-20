"""Host-side Apple II cross-linker. Supply a trusted .py source file and an app name."""
import re,sys,importlib
from pathlib import Path
import machine as a
from assemble import labels,segments,assemble
from testdisks import sector_map
import build as b
def put(dst,off,src):
 dst[off:off+len(src)]=src
def sysdisk(blob,name):
 p=bytearray(143360)
 p[:41*512]=b.po[:41*512]
 p[1028:1044]=bytes([240+len(name)])+name.encode().ljust(15,b'\0')
 p[1061:1063]=b.w(2)
 for block in range(2,6):
  pos=block*512+4+(117 if block==2 else 0)
  p[pos:(block+1)*512]=bytes(512*(block+1)-pos)
 n=(len(blob)+511)//512
 assert n<214
 p[1106:1145]=bytes([32+len(name)+7])+(name+'.SYSTEM').encode().ljust(15,b'\0')+b'\xff'+b.w(41)+b.w(n+1)+b.w(len(blob))+bytes(7)+b'\xc3'+b.w(8192)+bytes(4)+b.w(2)
 p[41*512:42*512]=bytes(range(42,42+n)).ljust(512,b'\0')
 put(p,42*512,blob)
 p[3072:3584]=bytes(512)
 for j in range(42+n,280):p[3072+j//8]|=128>>(j%8)
 return sector_map(p)
def link(source,name,modules=()):
 name=name.upper()
 if not re.fullmatch('[A-Z][A-Z0-9]{0,7}',name):raise ValueError('Use 1 to 8 letters or digits, letter first')
 src=Path(source).read_text(encoding='ascii')
 if any(len(line)>127 for line in src.splitlines()):raise ValueError('127 character source line limit')
 if any(ord(ch)<32 and ch!='\n' for ch in src):raise ValueError('Use spaces for indentation')
 original=bytes(b.po);cursor=b.cursor
 try:
  b.fileadd(44,'MAIN.PY',src)
  for i,m in enumerate(modules,45):
   mod=Path(m).stem.upper()
   if i>48 or not re.fullmatch('[A-Z][A-Z0-9]{0,10}',mod):raise ValueError(m)
   b.fileadd(i,mod+'.PY',Path(m).read_text(encoding='ascii'))
  importlib.reload(a)
  a.stop_compile=True
  a.limit=60000000
  a.go('XRUN MAIN.PY\r')
  if a.c.pc!=labels['LAUNCH']:raise ValueError(a.output.decode('ascii',errors='replace'))
  end=a.m[10]+256*a.m[11]
  code=bytes(a.m.aux[0x8000:end])
  mem=bytearray(a.m[:0xc000])
 finally:
  b.po[:]=original;b.cursor=cursor
 assert 0<len(code)<=16383
 assemble(Path('APP.S').read_text())
 assert len(segments[0x6f00])<=256
 put(mem,0x6f00,segments[0x6f00])
 mem[labels["BCENDHI"]]=end>>8
 for site,target in [('OVNAME','APPREST'),('PROMPT','APPDONE')]:
  put(mem,labels[site],b'\x4c'+b.w(labels[target]))
 # Only code, linked module pages and tables are kept. Omit source, edit buffers and ROM.
 pages=[*range(0x74,0x88),*range(0x10,0x1b),*range(0x88,0x94),*range(8,12),0x2e,*range(0x30,0x36),*range(0x50,0x70),*range(0xb4,0xb8),*range(0x9c,0xa4)]
 for slot,(start,size) in enumerate([(58,1),(59,1),(60,8),(68,8),(76,4),(172,8)]):
  if mem[0x2e80+slot]:pages.extend(range(start,start+size))
 # Reserve the first eleven pages after offset $1400 in AUX for TYPES.
 idx=19
 ent=1145+idx*39+(idx+3)//13*5
 block=b.get(b.po,ent+17)
 types=b''.join(b.po[k*512:k*512+512] for k in b.po[block*512:block*512+6])[:2816]
 assert types[0]==0x4c
 put(mem,0x1000,types)
 guard=Path('RAM.S').read_text().replace('ORG $1000','ORG $2000').replace('STA BOOTSLOT','STA $02FF')
 guard=guard.replace('$400','$100').replace('$402','$102').replace('$00,$40,$02,$00','$00,$10,$02,$00')
 guard=guard[:guard.index('        LDX #$7F')]+ '        JMP APPLOAD\n'+guard[guard.index('BNONEMPTY LDX'):]
 guard=guard.replace('STA $02FF','STA $23F2')
 old_labels=labels.copy()
 assemble(guard+'\n'+Path('APPBOOT.S').read_text())
 labels.update(old_labels)
 assert len(segments[0x2000])<=512 and len(segments[512])<=256 and len(pages)<=116
 tab=bytearray(256);put(tab,0,bytes(pages));tab[240]=len(pages);tab[241]=(len(code)+255)//256
 blob=bytes(segments[8192]).ljust(512,b'\0')+bytes(segments[512]).ljust(256,b'\0')+tab+b''.join(mem[k*256:k*256+256] for k in pages)+code
 if len(blob)>0x9400:raise ValueError('Linked application exceeds load area')
 disk=sysdisk(blob,name)
 Path('out',name+'.SYSTEM').write_bytes(blob)
 Path('out',name+'.dsk').write_bytes(disk)
 print(name,len(code),'bytecode bytes,',len(blob),'linked bytes')
 return disk
if __name__=='__main__':
 if len(sys.argv)<3:raise SystemExit('python linkapp.py SOURCE.PY APPNAME [extra.py ...]')
 link(sys.argv[1],sys.argv[2],sys.argv[3:])
