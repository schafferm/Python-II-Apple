class A:
    def __init__(self,x):
        self.x=x
class B(A):
    def __init__(self,x):
        self.x=x+1
print(B(4).x)
