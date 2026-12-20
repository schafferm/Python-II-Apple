import hgr
hgr.clear()
hgr.rect(0,0,279,191)
hgr.rect(3,3,276,188)
for i in range(19):
    hgr.draw(10,5+i*10,10+i*10,185)
    hgr.draw(269,185-i*10,269-i*10,5)
hgr.show()
print("Back in 80 columns")
