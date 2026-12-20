from build import *
import itertools
from py65.devices.mpu6502 import MPU
d=Path("out","Python-II-v"+version+".dsk").read_bytes()
streams=[]
table=bytes.fromhex('96 97 9a 9b 9d 9e 9f a6 a7 ab ac ad ae af b2 b3 b4 b5 b6 b7 b9 ba bb bc bd be bf cb cd ce cf d3 d6 d7 d9 da db dc dd de df e5 e6 e7 e9 ea eb ec ed ee ef f2 f3 f4 f5 f6 f7 f9 fa fb fc fd fe ff')
for track in range(35):
 stream=[]
 for s,j in enumerate([0,7,14,6,13,5,12,4,11,3,10,2,9,1,8,15]):
  block=d[track*4096+j*256:track*4096+j*256+256]
  stream.extend([255]*16+[213,170,150])
  for v in [254,track,s,254^track^s]: stream.extend([170|(v>>1),170|v])
  stream.extend([222,170,235]+[255]*8+[213,170,173])
  lo=[0]*86
  for i,v in enumerate(block): lo[i%86]|=[0,2,1,3][v&3]<<(2*(i//86))
  prev=0
  for n in lo+[v>>2 for v in block]+[0]:
   stream.append(table[prev^n])
   prev=n
  stream.extend([222,170,235])
 streams.append(itertools.cycle(stream))
class Mem(list):
 read=write=pre=False
 off=0
 bank=bytearray(16384)
 def __getitem__(self,k):
  if isinstance(k,int):
   if 0xc080<=k<0xc090:
    self.off=4096 if k&8 else 0
    self.read=k%4 in (0,3)
    if k%2==0:self.write=False
    elif self.pre:self.write=True
    self.pre=bool(k&1)
   if k==0xc0ec:return next(streams[self[0x41]%35])
   if k==0xc010:self[0xc000]&=127
   if k>=0xd000 and self.read:return self.bank[k-0xd000+self.off if k<0xe000 else k-0xc000]
  return super().__getitem__(k)
 def __setitem__(self,k,v):
  if isinstance(k,int) and k>=0xd000:
   if self.write:self.bank[k-0xd000+self.off if k<0xe000 else k-0xc000]=v
  else:super().__setitem__(k,v)
m=Mem([0]*65536)
m[0xd000:]=Path('plus.rom').read_bytes()
m[0x32]=255
m[0x20:0x24]=[0,40,0,24]
m[0x36:0x3a]=[0xf0,0xfd,0x1b,0xfd]
m[0xc600:0xc700]=Path('disk2.rom').read_bytes()
c=MPU(memory=m,pc=0xc600)
for i in range(1500000):
 if c.pc==0x2000:
  assert bytes(m[8192:8192+0x4200])==po[4096:4096+0x4200]
  print('Disk II bootstrap read PRODOS')
  break
 c.step()
else:raise TimeoutError(hex(c.pc),m[0x41],m[0x3d])
