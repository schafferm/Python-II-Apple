from pathlib import Path
from py65.devices.mpu6502 import MPU
from py65.assembler import Assembler
import re
asm=Assembler(MPU())
labels={}
segments={}
def assemble(src):
 lines=src.splitlines()
 for phase in range(2):
    data=bytearray()
    for line in lines:
        if not line.strip() or line.startswith(';'): continue
        if not line.startswith(' '):
            label,line=line.split(None,1)
            if phase: assert labels[label]==pc,label
            labels[label]=pc
            if label=="EXTRA":labels["EXBASE"]=pc-0x9c
            if label=="XPOSINS":labels.update(XPOS=pc+1,XHIGH=pc+2)
        op,arg=(line.strip().split()+[''])[:2]
        if op=='ORG':
            base=int(arg[1:],16);pc=base
            data=bytearray()
            segments[base]=data
            continue
        if op=='DA':data.extend((labels[arg] if phase else 0x800).to_bytes(2,'little'))
        elif op=='DFB': data.extend(int(x[1:],16) for x in arg.split(','))
        else:
            key=arg.split(',')[0]
            if key.isalnum() and key!='A':
                dest=labels[key] if phase else 0x800
                if phase and op.startswith('B') and op!='BIT': assert -128<=dest-pc-2<128,(line,dest-pc-2)
                arg=arg.replace(key,f'${dest:04X}')
            data.extend(asm.assemble((op+' '+arg).strip(),pc))
        pc=base+len(data)
assemble('\n'.join(Path(n+'.S').read_text() for n in ('VM','REPL','LOADER','COMPAT','LANG','EXT','ENGINE','DRIVE','SEQ','IMPORT','BUILTINS')))
data=segments[0x7400]
for k,d in segments.items():print(hex(k),len(d))
