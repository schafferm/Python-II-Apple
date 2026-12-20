from compatibility import *
import random, machine as z
z.ramdisk()
for disk,script in [('SPLIT.PY','split.py'),('DATA.PY','data_demo.py'),('CATCH.PY','errors_demo.py')]:
 go('LOAD '+disk+'\rRUN\r')
 expect=subprocess.check_output([sys.executable,script],text=True)
 assert screen().endswith('>>> RUN\n'+expect+'>>>\n'),(expect,screen())
 print('PASS',disk)
rng=random.Random(23)
go('NEW\r')
for i in range(60):
 a,b=rng.randint(-85000,85000),rng.randint(-24000,24000)
 sign=['+','-','*'][i%3]
 exp=[a+b,a-b,a*b][i%3]
 go(f'print({a}{sign}({b}))\r')
 assert screen().endswith('\n'+str(exp)+'\n>>>\n'),(exp,screen())
print('PASS 60 signed arithmetic cases')
go('print(2147483647+1)\r')
assert 'OverflowError\n?6' in screen(),screen()
print('PASS signed overflow stops')
go('NEW\rEDIT\rprint("survived")\rEND\rSAVE SAFE.PY\rNEW\rEDIT\rprint(9)\rEND\rSAVE SAFE.PY\r')
assert '?D47' in screen(),screen()
go('LOAD SAFE.PY\rRUN\r')
assert screen().endswith('\nsurvived\n>>>\n')
print('PASS existing file protected')
