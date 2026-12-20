from build import *
from py65.devices.mpu6502 import MPU
class Mem(list):
 store80=page2=wide=False
 aux=bytearray(65536)
 rdaux=wraux=False
 read=write=pre=False
 off=0
 bank=bytearray(16384)
 def __getitem__(self,k):
  if isinstance(k,int):
   if self.store80 and self.page2 and 1024<=k<2048:return self.aux[k]
   if self.rdaux and 0x200<=k<0xc000:return self.aux[k]
   if 0xc080<=k<0xc090:
    self.off=4096 if k&8 else 0
    self.read=k%4 in (0,3)
    if k%2==0:self.write=False
    elif self.pre:self.write=True
    self.pre=bool(k&1)
   if k==0xc010:list.__setitem__(self,0xc000,self[0xc000]&127)
   if k>=0xd000 and self.read:return self.bank[k-0xd000+self.off if k<0xe000 else k-0xc000]
  return super().__getitem__(k)
 def __setitem__(self,k,v):
  if isinstance(k,int):
   if k in (0xc000,0xc001):self.store80=bool(k&1);return
   if k in (0xc054,0xc055):self.page2=bool(k&1)
   if k in (0xc00c,0xc00d):self.wide=bool(k&1)
   if self.store80 and self.page2 and 1024<=k<2048:self.aux[k]=v;return
   if k in (0xc002,0xc003):self.rdaux=bool(k&1)
   if k in (0xc004,0xc005):self.wraux=bool(k&1)
   if self.wraux and 0x200<=k<0xc000:
    self.aux[k]=v
    return
  if isinstance(k,int) and k>=0xd000:
   if self.write:self.bank[k-0xd000+self.off if k<0xe000 else k-0xc000]=v
  else:super().__setitem__(k,v)
m=Mem([0]*65536)
m[0xd000:]=Path('plus.rom').read_bytes()
m[0x32]=255
m[0x20:0x24]=[0,40,0,24]
m[0x36:0x3a]=[0xf0,0xfd,0x1b,0xfd]
m[0xc700:0xc708]=[0xa9,32,0xa9,0,0xa9,3,0xa9,0x3c]
m[0xc7fc:0xc800]=[24,1,0x0b,0x80]
m[0x800:0xa00]=po[:512]
c=MPU(memory=m,pc=0x801)
c.x=112
def display():
 for r in range(24):
  p=1024+128*(r%8)+40*(r//8)
  s=''.join(chr(x&127) if x&127>=32 else chr(64+(x&31)) for x in m[p:p+40]).rstrip()
  if m.wide:s="".join(chr(t&127) if t!=32 else " " for pair in zip(m.aux[p:p+40],m[p:p+40]) for t in pair).rstrip()
  if s and s!='@'*40:print(s)
# Optional 127-block volume with ProDOS directory and bitmap.
# Simulates block storage only, not physical auxiliary switching.
ram=None
drive2=None
expansion=None
reads=[0,0]
def ramdisk():
 global ram
 ram=bytearray(127*512)
 ram[1024:3072]=po[1024:3072]
 ram[1028:1044]=b'\xf3RAM'.ljust(16,b'\0')
 ram[1061:1067]=w(0)+w(6)+w(127)
 for b in range(2,6):
  i=b*512+4+39*(b==2)
  ram[i:(b+1)*512]=bytes((b+1)*512-i)
 for j in range(7,127):ram[3072+j//8]|=128>>(j%8)
ramdisk()
output=bytearray()
feed=None
pause_at=None
stop_compile=False
limit=20000000
def go(keys=''):
 keys=iter(keys)
 for _ in range(limit):
  if c.pc==pause_at:return
  if stop_compile and c.pc==labels["LAUNCH"]:return
  if feed is not None and c.pc==labels["APKEY"]:
   if not feed:return
   list.__setitem__(m,0xc000,feed.pop(0))
  if c.pc in (0xfded,labels["PRINT80"]):output.append(c.a&127)
  if ram is not None and c.pc==0x2000 and m[0xbf31]==0:
   m[0xbf98]|=48
   m[0xbf26:0xbf28]=[128,199]
   m[0xbf31:0xbf34]=[1,112,191]
   if drive2 is not None:
    m[0xbf2e:0xbf30]=[128,199]
    m[0xbf31:0xbf35]=[2,112,240,191]
   if expansion is not None:
    m[0xbf18:0xbf1a]=[128,199]
    m[0xbf31:0xbf35]=[2,112,64,191]
  if c.pc==labels["BHOLD"] and not m.rdaux and m[0x1000]==216: return
  if c.pc==0xc780:
   cmd,unit,lo,hi,b,h=m[66:72]
   ptr=lo+256*hi
   idx=(b+256*h)*512
   c.p&=254
   c.a=0
   volume=expansion if unit==64 else drive2 if unit==240 else ram if unit&128 else po
   if volume is None:c.p|=1;c.a=0x28
   elif cmd==1:
    reads[unit>>7]+=1
    for j in range(512):m[ptr+j]=volume[idx+j]
   elif cmd==2:volume[idx:idx+512]=bytes(m[ptr+j] for j in range(512))
   elif cmd==0:c.x=24;c.y=1
   c.pc=c.stPopWord()+1
  elif c.pc in (0xfd0c,labels["WKWAIT"]) and not m.read:
   k=next(keys,None)
   if not k:return
   list.__setitem__(m,0xc000,128|ord(k))
   c.step()
  else:c.step()
 raise TimeoutError(hex(c.pc))
