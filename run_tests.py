import subprocess,sys
for name in 'import481 guard_test ui48 edit48 hgr48 sound48 wide_test large check modules floppy compatibility hardware discovery benchmark rtests score validation aux_test extended_test manor_test paste_test ports_test drives_test expandtest speed apps_test'.split():
 print('Testing',name,flush=True)
 subprocess.run([sys.executable,'-u',name+'.py'],check=True)
