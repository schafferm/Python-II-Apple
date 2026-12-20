from pathlib import Path
v=233
head=bytes([0xD2,0,v,1])+b'TRIPLE'.ljust(12,b'\0')
export=b'TRIPLE'.ljust(8,b'\0')+bytes([1,0x80,0x3A])
code=bytes([4,1,3,0,6])
Path("TRIPLE.PYC").write_bytes(((head+export).ljust(128,b'\0')+code).ljust(256,b'\0'))
