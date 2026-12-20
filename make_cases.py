from pathlib import Path
for i,line in enumerate(Path("cases.txt").read_text().splitlines(),1):
 parts=line.split('|')
 root=Path('programs')
 root.mkdir(exist_ok=True)
 (root/f'P{i:03}.PY').write_text('\n'.join(parts[1:]).replace('~OR~','|')+'\n')
