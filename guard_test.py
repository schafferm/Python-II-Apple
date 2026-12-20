import machine as a
a.go('EDIT\ra=[]\rfor i in range(35):\r    a.append([i])\rEND\rRUN\rIMPORT MATH\r')
assert b'LIVE DATA' in a.output,a.output[-120:]
a.go('print(a[34][0])\r')
assert a.output.endswith(b'34\r>>> '),a.output[-120:]
a.go('NEW\rIMPORT MATH\r')
assert a.output.endswith(b'OK\r>>> '),a.output[-120:]
print('PASS nested data protected, import after NEW')
