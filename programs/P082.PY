class Box:
    def __init__(self,x):
        self.x=x
    def double(self):
        return self.x*2
b=Box(4)
print(b.double())
