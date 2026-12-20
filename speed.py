import machine as a
a.feed=[]
a.go('LOAD SNAKE.PY\rRUN\r')
assert b'ORCHARD RUN' in a.output
a.feed=[160]
a.go()
assert b'SCORE 0' in a.output
start=a.c.processorCycles
a.feed=[0]*56
a.go()
assert b'SCORE 1' in a.output
print('4 moves through first fruit',a.c.processorCycles-start)
