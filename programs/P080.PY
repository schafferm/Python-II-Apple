x=5
def readx():
    return x
def caller(x):
    return readx()
print(caller(42))
