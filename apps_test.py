import importlib,subprocess,sys
from pathlib import Path
import machine as a
from linkapp import link,sector_map
orig=bytes(a.po)
def boot(name,feed=None):
 a.po[:]=sector_map(Path('out',name+'.dsk').read_bytes(),True)
 assert a.po[1061]==2 and a.po[1107:1107+len(name)+7]==(name+'.SYSTEM').encode()
 importlib.reload(a)
 a.limit=2000000
 a.feed=feed
 try:a.go()
 except Exception:
  print(hex(a.c.pc),a.output[-180:],a.m.rdaux,a.m.wraux,a.m[0x3f0:0x3f3]);a.display();raise
 print(name,a.output[-175:])
def make(source,name,feed=None):
 a.po[:]=orig
 link(source,name)
 boot(name,feed)
if __name__=='__main__':
 make('tour.py','TOUR')
 assert b'SILVER KEY' in a.output and b'81 = 9' in a.output
 a.go('\r')
 assert a.output.count(b'SILVER KEY')==2
 make('manor.py','MANOR')
 a.go('go north\rget silver key\rgo east\ropen\r')
 assert b'YOU WIN!' in a.output,a.output[-170:]
 make('SNAKE.PY','ORCHARD',[])
 a.feed=[160]+[0]*56
 a.go()
 assert b'SCORE 1' in a.output,a.output[-160:]
 a.feed=[209]+[0]*12
 a.go()
 assert b'RETURN TO REPLAY' in a.output
 print('PASS all standalone boots, replay, Manor win and Snake scoring')
