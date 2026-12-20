class A:
    def __init__(self,x):
        self.x=x
    def read(self):
        return self.x
class B(A):
    pass
b=B(9)
print(b.read())
