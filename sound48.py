import machine as a
a.go('import sound\r')
toggles=[];writes=[]
class Trace(a.Mem):
 def __getitem__(self,k):
  if k==0xc030:toggles.append(a.c.processorCycles)
  return super().__getitem__(k)
 def __setitem__(self,k,v):
  if type(k)==int and 0xc400<=k<0xc404:writes.append((k-0xc400,v))
  super().__setitem__(k,v)
a.m.__class__=Trace
a.go('sound.note(69,1)\r')
assert len(toggles)==88,(a.output[-90:],len(toggles))
hz=1023000/2/(toggles[1]-toggles[0])
assert abs(hz-440)<5,hz
print('PASS A4',hz,'Hz at simulated stock clock')
a.go('sound.effect(20,100,2)\r')
assert len(toggles)==188
a.go('sound.mbplay(60,1)\rsound.mbinit(6)\r')
assert not writes
a.go('sound.mbinit(4)\rsound.mbplay(69,1)\r')
assert writes[:4]==[(3,255),(2,7),(0,0),(0,4)],writes[:8]
writes=writes[4:]
for r,d in [(7,62),(8,0),(0,145),(1,0),(8,12),(8,0)]:
 assert writes[:6]==[(1,r),(0,7),(0,4),(1,d),(0,6),(0,4)],writes[:6]
 writes=writes[6:]
assert not writes
print('PASS effect, invalid slot rejection, VIA register and mute sequence')
