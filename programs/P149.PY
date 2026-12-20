import os
os.mkdir("DATA")
with open("DATA/LOG.TXT","w") as f:
    f.write("HELLO")
with open("DATA/LOG.TXT") as f:
    print(f.read())
