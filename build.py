from pathlib import Path
from assemble import data,labels
from assemble import segments,assemble
def w(n):return n.to_bytes(2,'little')
def get(b,i):return int.from_bytes(b[i:i+2],'little')
po=bytearray(Path('base.po').read_bytes())
assert len(po)==143360
system=po[1540+117:1540+156]
assert system[1:7]==b'PRODOS'
# retain original boot blocks, directory header and PRODOS sapling
for block in range(2,6):
 start=512*block+4+39*(block==2)
 po[start:(block+1)*512]=bytes((block+1)*512-start)
po[1061:1063]=w(2)
po[1067:1106]=system
assert get(system,17)==7 and get(system,19)==34
version=Path('version').read_text().strip()
v=233
assemble(Path("RAM.S").read_text())
boot=bytearray.fromhex('d8 a2 00')
payload=bytearray()
# Copy the high extension first, before the VM overwrites its source.
for addr,part in sorted(segments.items(),key=lambda item:item[0]==0x9c00):
 assert len(part)<={0x5000:7936,0x1000:1024,0x3000:1536,0x7400:8192,0x800:1024,0xb500:768,0xb400:256,0x6f00:256,0x9c00:1536}[addr]
 for j in range(0,len(part),256):
  boot.extend([0xbd,0,0x24+len(payload)//256,0x9d,0,(addr+j)//256])
  payload.extend(part[j:j+256].ljust(256,b'\0'))
high_size=(len(segments[0x9c00])+255)//256
split=len(boot)-6*high_size
assert len(payload)-high_size*256<=0x5000
boot=boot[:3]+boot[split:]+boot[3:split]
boot.extend([0xe8,0xf0,3,0x4c,3,0x20,0xa2,0xff,0x9a,0x4c])
boot+=w(labels["CACHEBOOT"])
assert len(boot)<=1024 and len(payload)<=0x5c00
blob=boot.ljust(1024,bytes(1))+payload
name=b'PYTHON.SYSTEM'
k=(len(blob)+511)//512
po[41*512:]=bytes(len(po)-41*512)
po[1106:1145]=bytes([32+len(name)])+name.ljust(15,b'\0')+b'\xff'+w(41)+w(k+1)+w(len(blob))+bytes(7)+bytes([0xc3])+w(8192)+bytes(4)+w(2)
for j in range(k):po[41*512+j]=42+j
po[42*512:42*512+len(blob)]=blob
po[3072:3584]=bytes(512)
for j in range(42+k,280):po[3072+j//8]|=128>>(j%8)
version=Path('version').read_text().strip()
vol=("PYTHON"+version.replace(".","")).encode();po[1028:1044]=bytes([240+len(vol)])+vol.ljust(15,b"\0")
if version>='0.9':
 cursor=k+42
 def fileadd(i,name,src):
  global cursor
  name=name.encode()
  block=cursor
  binary=isinstance(src,bytes)
  if not binary:src=src.replace('\n','\r').encode()
  pages=(len(src)+511)//512
  assert block+pages<280
  used=1 if pages==1 else pages+1
  cursor+=used
  entry=bytes([(16 if pages==1 else 32)+len(name)])+name.ljust(15,b'\0') +bytes([6 if binary else 4])+w(block)+w(used)+w(len(src))+bytes(7)+bytes([0xc3])+bytes(6)+w(2)
  start=1145+i*39+(i+3)//13*5
  po[start:start+39]=entry
  po[1061]=max(po[1061],3+i)
  for j in range(block,block+used):po[3072+j//8]&=255^(128>>(j%8))
  if pages>1:
   for z in range(pages):
    po[block*512+z]=(block+1+z)&255
    po[block*512+256+z]=(block+1+z)>>8
   block+=1
  po[block*512:block*512+len(src)]=src
 fileadd(0,'MATH.PY','DEF SQUARE(X):\n  RETURN X*X\nDEF CUBE(X):\n  RETURN X*X*X\n')
 fileadd(1,'DEMO.PY','IMPORT MATH\nVALUES=[2,3,4]\nPRINT(VALUES)\nPRINT(SUM(VALUES))\nFOR I IN RANGE(LEN(VALUES)):\n  PRINT(SQUARE(VALUES[I]))\n')
 fileadd(2,'BIG.PY','X=0\n'+'X=X+1\n'*300+'PRINT(X)\n')
exports=[]
def module(i,name,num,funcs,code='',offset=128):
 start=[0x3a00,0x3b00,0x3c00,0x4400,0x4c00,0xac00][num]
 capacity=[256,256,2048,2048,1024,2048][num]
 head=bytes([0xd2,num,v,len(funcs)])+name.split('.')[0].encode().ljust(12,b'\0')
 if code:
  assemble('        ORG $%04X\n'%(start+offset)+(Path('APPLE.S').read_text()+'\n' if code=='PORTS.S' else '')+Path(code).read_text())
  binary=segments[start+offset]
 else:binary=bytes([4,1,2,0,6])
 for key,arity,dest in funcs:
  exports.append((name.split(".")[0],key,arity))
  head+=key.encode().ljust(8,b'\0')+bytes([arity])+w(labels[dest] if dest else start+offset)
 assert len(head)<=offset and len(binary)+offset<=capacity,(name,len(binary))
 print(name,len(binary)+offset)
 fileadd(i,name,head.ljust(offset,b'\0')+binary.ljust(capacity-offset,b'\0'))
module(3,'TWICE.PYC',0,[('DOUBLE',1,None)])
module(4,'KEYS.DRV',1,[('KEYCODE',0,'KEYCODE')],'KEYS.S')
fileadd(5,'LIBDEMO.PY','IMPORT TWICE\nPRINT(DOUBLE(21))\n')
if v>=93:exec(Path('math.build').read_text())
if v>=94:exec(Path('string.build').read_text())
if v>=95:exec(Path('file.build').read_text())
exec(Path("apple.build").read_text())
assemble("        ORG $1000\n"+Path("EDITOR.S").read_text())
assert len(segments[0x1000])<=2304
fileadd(15,"EDITOR.BIN",bytes(segments[0x1000]).ljust(2304,b"\0"))
assemble("        ORG $1000\n"+Path("GUIDE.S").read_text())
assert len(segments[0x1000])<=2304
fileadd(16,"GUIDE.BIN",bytes(segments[0x1000]).ljust(2304,b"\0"))
module(23,'STATISTICS.LIB',2,[('MEAN',1,'SMEAN'),('MEDIAN',1,'SMEDIAN'),('MODE',1,'SMODE')],'STATS.S',128)
exec(Path("more.build").read_text())
module(35,'SERIAL.LIB',2,[('INIT',1,'APSERINIT'),('CONFIG',2,'SCCFG'),('STATUS',1,'SCSTATUS'),('SEND',2,'APTX'),('RECV',1,'APRX'),('WRITESTR',2,'SCRWRITE')],'PORTS.S',240)
module(36,'IEEE.LIB',2,[('BUS',1,'APIEEE'),('STATE',1,'IESTATE'),('ADDRESS',2,'IEADDR'),('AUX',2,'IEAUX'),('POLL',1,'IEPOLL'),('GETBYTE',1,'IEIN'),('PUTBYTE',2,'IEOUT')],'PORTS.S',240)
module(37,'SLOTS.LIB',2,[('ROM',2,'SLROM'),('INBYTE',2,'APSLOTIN'),('OUTBYTE',3,'APSLOTOUT')],'PORTS.S',240)
module(40,"HGR.LIB",5,[(n,a,"HG"+n) for n,a in [("CLEAR",0),("PEN",1),("PLOTXY",2),("DRAW",4),("RECT",4),("SHOW",0)]],"HGR.S")
module(41,"SOUND.LIB",2,[(n,a,"SN"+n) for n,a in [("NOTE",2),("REST",1),("EFFECT",3),("MBINIT",1),("MBPLAY",2),("MUTE",0)]],"SOUND.S")
exec(Path("book.build").read_text())
fileadd(18,"FIB.PY",Path("fib.py").read_text())
exec(Path("overlays.build").read_text())
fileadd(20,"SPLIT.PY",Path("split.py").read_text())
fileadd(21,"DATA.PY",Path("data_demo.py").read_text())
fileadd(22,"CATCH.PY",Path("errors_demo.py").read_text())
fileadd(24,"STATS.PY","import math\nimport statistics\na=[9,2,4,1,4]\nprint(statistics.mean(a))\nprint(statistics.median(a))\nprint(statistics.mode(a))\n")
fileadd(25,"MANOR.PY",Path("manor.py").read_text())
fileadd(33,"TOUR.PY",Path("tour.py").read_text())
fileadd(34,"SNAKE.PY",Path("SNAKE.PY").read_text())
assemble("        ORG $1000\n"+Path("FILES.S").read_text())
assert len(segments[4096])<=2304
fileadd(38,"FILES.BIN",bytes(segments[4096]).ljust(2304,b"\0"))
exec(Path("manual.build").read_text())
tests_base=bytes(po)
tests_cursor=cursor
fileadd(42,"LINES.PY",Path("LINES.PY").read_text())
fileadd(43,"CHIME.PY",Path("CHIME.PY").read_text())
disk=bytearray(143360)
for t in range(35):
 for i,j in enumerate([0,14,13,12,11,10,9,8,7,6,5,4,3,2,1,15]):
  dst=t*4096+j*256
  src=t*4096+i*256
  disk[dst:dst+256]=po[src:src+256]
version=Path('version').read_text().strip()
vol=("PYTHON"+version.replace(".","")).encode();po[1028:1044]=bytes([240+len(vol)])+vol.ljust(15,b"\0")
Path("out").mkdir(exist_ok=True)
Path("out","Python-II-v"+version+".dsk").write_bytes(disk)
print(version,len(data),hex(0x7400+len(data)),len(po))
