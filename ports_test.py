import machine as a
def run(s,expected):
 a.output.clear()
 a.go(s.replace('|','\r'))
 assert expected in a.output,a.output
 print('PASS',s[:37])
a.go('import serial\r')
a.m[0xc0a9]=24
a.m[0xc0a8]=65
run('print(serial.recv(2))|',b'\r65\r')
run('print(serial.writestr(2,"HELLO"))|',b'\r5\r')
assert a.m[0xc0a8]==79
run('UNLOAD SERIAL|import ieee|print(ieee.putbyte(4,66))|',b'\r-1\r')
assert a.m[0xc0c7]==0
a.m[0xc438:0xc440]=bytes.fromhex('a9 03 85 38 a9 06 85 36')
a.m[0xc0c0]=32
a.m[0xc0c7]=52
run('print(ieee.getbyte(4))|',b'\r52\r')
a.m[0xc0c0]=16
run('print(ieee.putbyte(4,67))|',b'\r67\r')
assert a.m[0xc0c7]==67
run('UNLOAD IEEE|import slots|print(slots.rom(4,56))|',b'\r169\r')
run('LOAD TOUR.PY|SCREEN|E<H>\x1bRUN|',b'SILVER KEY')
