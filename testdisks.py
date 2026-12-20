import build as b
from pathlib import Path
order=[0,14,13,12,11,10,9,8,7,6,5,4,3,2,1,15]
def sector_map(data,decode=False):
 result=bytearray(len(data))
 for t in range(35):
  for i,j in enumerate(order):
   l=4096*t+i*256;r=4096*t+j*256
   if decode:l,r=r,l
   result[r:r+256]=data[l:l+256]
 return result
def make():
 original=bytes(b.po)
 start=b.cursor
 for k in range(42):
  b.po[:]=b.tests_base
  b.cursor=b.tests_cursor
  for j in range(min(6,250-k*6)):
   name=f'P{6*k+j+1:03}.PY'
   b.fileadd(42+j,name,Path('programs',name).read_text())
  dest=Path('out',f'Python-II-Tests-{k+1}.dsk')
  dest.write_bytes(sector_map(b.po))
  assert sector_map(dest.read_bytes(),True)==b.po
 b.po[:]=original
 b.cursor=start
if __name__=='__main__':make()
