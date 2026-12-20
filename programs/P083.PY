class Pair:
    def __init__(self,x,y):
        self.x=x
        self.y=y
a=Pair(3,5)
b=Pair(7,9)
a.x=11
print(a.x,b.x)
