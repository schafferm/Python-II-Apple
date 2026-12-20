import machine as a
a.go('NEW\rEDIT\rimport hgr\rhgr.clear()\rhgr.draw(0,0,279,191)\rhgr.draw(279,0,0,191)\rhgr.rect(10,20,270,130)\rhgr.plotxy(260,8)\rhgr.show()\rprint(42)\rEND\r')
a.pause_at=a.labels['HGSHOW']
a.go('RUN\r')
assert a.c.pc==a.pause_at,a.output[-90:]
saved=a.m[16384:24576]
a.pause_at=a.labels['HWAIT']
a.go()
assert a.c.pc==a.pause_at and a.m.page2 and not a.m.wide
def line(x,y,u,v):
 dx=abs(u-x);dy=abs(v-y);e=dx-dy
 while True:
  yield x,y
  if x==u and y==v:return
  t=e*2
  if t>=-dy:x+=1 if u>x else -1;e-=dy
  if t<=dx:y+=1 if v>y else -1;e+=dx
want={(260,8)}
for l in [(0,0,279,191),(279,0,0,191),(10,20,270,20),(270,20,270,130),(270,130,10,130),(10,130,10,20)]:want.update(line(*l))
seen={(x,y) for y in range(192) for x in range(280) if a.m[16384+1024*(y%8)+128*((y//8)%8)+40*(y//64)+x//7]&(1<<(x%7))}
assert seen==want,(len(seen),len(want),list(seen^want)[:10])
a.pause_at=None
list.__setitem__(a.m,0xc000,160)
a.go()
assert a.m[16384:24576]==saved and a.m.wide and b'\r42\r>>>' in a.output,a.output[-90:]
print('PASS',len(seen),'HGR pixels and 8192 restored bytes')
