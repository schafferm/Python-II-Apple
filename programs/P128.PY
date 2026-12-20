x=6
def setx():
    global x
    x=11
def outer(x):
    setx()
    return x
print(outer(8),x)
