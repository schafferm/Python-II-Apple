from compatibility import *
cases=[
('split',Path('split.py').read_text().strip()),
('data',Path('data_demo.py').read_text().strip()),
('except',Path('errors_demo.py').read_text().strip()),
('spaces','print("  A   B  ".split())'),
('empty-fields','print("a::b::::".split("::"))'),
('join','print(",".join(["abc","xyz"]))'),
('starts','print("Michael".startswith("Mi"))'),
('ends','print("Apple".endswith("x"))'),
('count','print("aaaaa".count("aa"))'),
('mixed','a=["hi",1]\na.append("ok")\na[1]=4\nprint(a)'),
('string-index','s="Hi"\nprint(s[-1])'),
('slice','s="HELLO"\nprint(s[1:-1])'),
('tuple','p=(3,"A")\nprint(p,p[0])'),
('set','s={1,2,1,3}\nprint(len(s))'),
('dict','d={"X":5}\nd["Y"]=7\nd["X"]=6\nprint(d)\nprint(len(d))'),
('loop','for i in "abc":\n    print(i)'),
('comprehension','i=42\na=[i*i for i in range(5)]\nprint(a)\nprint(i)'),
('default','def add(x,y=3):\n    return x+y\nprint(add(1),add(2,5))'),
('named','try:\n    print(unknown)\nexcept NameError:\n    print("none")'),
('normal','try:\n    print(5)\nexcept:\n    print(6)'),
('wide','print(2147483647)\nprint(65536-100000)\nprint(1000*1000)'),
('compare','if 55000>32767:\n    print(123)'),
('strwide','print(str(-100000))'),
('file','f=open("PART.TXT","w")\nf.write("ABCDE")\nf.close()\nf=open("PART.TXT")\nprint(f.read(2))\nprint(f.read())\nf.close()'),
('retain','a="A,B".split(",")\nfor i in range(30):\n    s=str(i)\nprint(a)')]
if __name__=='__main__':
 fails=[]
 for tag,src in cases:
  print(tag,flush=True)
  try:compare(src)
  except Exception as e:
   fails.append(tag)
   print('FAIL',tag,str(e)[:100],screen()[-145:])
 assert not fails,fails
 print('PASS',len(cases),'desktop comparisons')
