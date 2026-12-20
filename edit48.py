import machine as a
def cmd(s):
 a.output.clear();a.go(s.replace('|','\r'));print(a.output[-76:])
cmd('EDIT|print(11)|print(22)|print(33)|END|SCREEN|')
cmd('F22|')
cmd('Ct22|1234|')
cmd('Jv')
cmd('L1|')
cmd('Fprint|G')
cmd('t1234|8|')
cmd('\x1bLIST|RUN|')
assert b'11\r8\r22\r33\r>>>' in a.output
